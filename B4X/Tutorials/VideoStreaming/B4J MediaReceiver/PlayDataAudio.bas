B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=10.7
@EndOfDesignText@
'Class - PlayDataAudio.bas (B4J)
'Riproduce PCM 16 bit tramite javax.sound.sampled (JDK, nessuna libreria esterna).
'
'VERSIONE NON BLOCCANTE: SourceDataLine.write() si blocca quando il buffer della
'scheda audio e' pieno. Prima veniva chiamata direttamente dall'evento udp_PacketArrived,
'quindi ogni attesa dell'audio fermava anche la ricezione/visualizzazione del video.
'Ora SendDataPlayer mette i dati in una coda e un thread separato li scrive sulla
'scheda audio; se si accumulano piu' di ~300 ms di audio, i piu' vecchi vengono
'scartati (cosi' la latenza non cresce nel tempo).

Sub Class_Globals
	Private nativeMe As JavaObject
End Sub

Public Sub Initialize
	nativeMe = Me
	nativeMe.RunMethod("initialaudio", Array(Protocol.AUDIO_SAMPLE_RATE, Protocol.AUDIO_CHANNELS))
End Sub

Public Sub StartAudioPlayer
	nativeMe.RunMethod("startaudio", Null)
End Sub

Public Sub StopAudioPlayer
	nativeMe.RunMethod("stopaudio", Null)
End Sub

Public Sub SendDataPlayer (data() As Byte)
	nativeMe.RunMethod("playaudio", Array(data, data.Length))
End Sub

#IF JAVA
import javax.sound.sampled.*;

	SourceDataLine _speaker;
	java.util.concurrent.LinkedBlockingQueue<byte[]> _queue = new java.util.concurrent.LinkedBlockingQueue<byte[]>();
	java.util.concurrent.atomic.AtomicInteger _queuedBytes = new java.util.concurrent.atomic.AtomicInteger(0);
	volatile boolean _running = false;
	Thread _worker;
	int _maxQueuedBytes;

	public void initialaudio(int sampleRate, int channels) throws LineUnavailableException {
		AudioFormat _format = new AudioFormat((float) sampleRate, 16, channels, true, false);
		DataLine.Info speakerInfo = new DataLine.Info(SourceDataLine.class, _format);
		_speaker = (SourceDataLine) AudioSystem.getLine(speakerInfo);
		_speaker.open(_format);
		_maxQueuedBytes = (int) (sampleRate * channels * 2 * 0.3);   // ~300 ms
	}

	public void startaudio() {
		try {
			_speaker.start();
			_running = true;
			_worker = new Thread(new Runnable() {
				public void run() {
					try {
						while (_running) {
							byte[] b = _queue.poll(100, java.util.concurrent.TimeUnit.MILLISECONDS);
							if (b != null) {
								_queuedBytes.addAndGet(-b.length);
								_speaker.write(b, 0, b.length);   // qui si puo' bloccare: non e' piu' il thread UI
							}
						}
					} catch (Exception e) {
						e.printStackTrace();
					}
				}
			});
			_worker.setDaemon(true);
			_worker.start();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}

	public void playaudio(byte[] data, int readCount) {
		if (readCount <= 0) return;
		_queue.offer(java.util.Arrays.copyOf(data, readCount));
		_queuedBytes.addAndGet(readCount);
		// latenza massima: scarta l'audio piu' vecchio se la coda e' troppo lunga
		while (_queuedBytes.get() > _maxQueuedBytes) {
			byte[] old = _queue.poll();
			if (old == null) break;
			_queuedBytes.addAndGet(-old.length);
		}
	}

	public void stopaudio() {
		try {
			_running = false;
			if (_worker != null) _worker.join(500);
			_speaker.stop();
			_speaker.flush();
			_speaker.close();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
#End If