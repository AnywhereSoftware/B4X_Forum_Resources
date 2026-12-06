B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Class - PlayDataAudio.bas (B4A, progetto RICEVITORE)
'Riproduce PCM 16 bit con android.media.AudioTrack (framework Android, nessuna libreria esterna).
'
'Equivalente Android di PlayDataAudio (B4J): SendDataPlayer mette i dati in una coda e un
'thread separato li scrive sull'AudioTrack. AudioTrack.write() in modalita' stream si
'blocca quando il buffer e' pieno: fatto direttamente dall'evento UDP fermerebbe anche
'la ricezione del video. Se in coda si accumulano piu' di ~300 ms di audio, i piu'
'vecchi vengono scartati (la latenza non cresce nel tempo).
'
'Parametri audio presi da Protocol.bas: devono combaciare con il trasmettitore.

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

#If JAVA
import android.media.AudioFormat;
import android.media.AudioManager;
import android.media.AudioTrack;

	AudioTrack _track;
	java.util.concurrent.LinkedBlockingQueue<byte[]> _queue = new java.util.concurrent.LinkedBlockingQueue<byte[]>();
	java.util.concurrent.atomic.AtomicInteger _queuedBytes = new java.util.concurrent.atomic.AtomicInteger(0);
	volatile boolean _running = false;
	Thread _worker;
	int _maxQueuedBytes;

	public void initialaudio(int sampleRate, int channels) {
		int chCfg = (channels == 1) ? AudioFormat.CHANNEL_OUT_MONO : AudioFormat.CHANNEL_OUT_STEREO;
		int min = AudioTrack.getMinBufferSize(sampleRate, chCfg, AudioFormat.ENCODING_PCM_16BIT);
		int bytesPerSec = sampleRate * channels * 2;
		_track = new AudioTrack(AudioManager.STREAM_MUSIC, sampleRate, chCfg,
				AudioFormat.ENCODING_PCM_16BIT, Math.max(min, bytesPerSec / 5), AudioTrack.MODE_STREAM);
		_maxQueuedBytes = (int) (bytesPerSec * 0.3);   // ~300 ms
	}

	public void startaudio() {
		try {
			_track.play();
			_running = true;
			_worker = new Thread(new Runnable() {
				public void run() {
					try {
						while (_running) {
							byte[] b = _queue.poll(100, java.util.concurrent.TimeUnit.MILLISECONDS);
							if (b != null) {
								_queuedBytes.addAndGet(-b.length);
								_track.write(b, 0, b.length);   // si puo' bloccare: non e' il thread UI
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
		while (_queuedBytes.get() > _maxQueuedBytes) {       // latenza massima
			byte[] old = _queue.poll();
			if (old == null) break;
			_queuedBytes.addAndGet(-old.length);
		}
	}

	public void stopaudio() {
		try {
			_running = false;
			if (_worker != null) _worker.join(500);
			_track.stop();
			_track.release();
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
#End If