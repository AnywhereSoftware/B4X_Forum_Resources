B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Class - MediaSender.bas (B4A)
'Cattura audio (AudioStreamer) e video (CameraExClass) e li invia via UDP
'a AppSetup.TargetIP sulla porta Protocol.UDP_PORT.
'
'Le impostazioni (modalita', qualita', fps, risoluzione, tessere...) vengono da AppSetup.bas
'e si cambiano dal pannello SetupPanel; ApplySetup le rende operative.
'Modalita' video: 0 = TESSERE (invia solo le parti cambiate), 1 = FRAME INTERO (JPEG).
'
'Video: ogni fotogramma NV21 della preview viene ruotato nel verso giusto
'(il sensore scrive sempre in orizzontale) e compresso in JPEG a colori,
'poi spezzato in frammenti da Protocol.VIDEO_FRAG_SIZE byte.
'Audio: invariato, IMA-ADPCM 4:1 (ADPCMCodec.bas).
'
'Richiede nel progetto: Protocol.bas, AppSetup.bas, ADPCMCodec.bas, CameraExClass.bas
'(con Camera_Preview attivo). VideoCodec.bas NON serve piu'.
'Librerie: Audio, Camera, Reflection, JavaObject, Network, RuntimePermissions

Sub Class_Globals
	Private audioStream As AudioStreamer
	Private cam As CameraExClass
	Private udp As UDPSocket
	Private nativeMe As JavaObject
	
	Private sending As Boolean = False
	Private previewW As Int
	Private previewH As Int
	Private camOrientation As Int        'orientamento del sensore (0/90/180/270)
	Private frameId As Int = 0
	Private lastFrameMs As Long = 0
	
	'--- anti-raffica e statistiche ---
	Private frameBusy As Boolean = False   'True finche' i frammenti del frame precedente stanno partendo
	Private fragGapMs As Int = 1           'pausa tra un frammento e il successivo
	Private statStartMs As Long = 0
	Private statBytes As Int = 0
	Private statFrames As Int = 0
	Private statSkipped As Int = 0
	Private statDgrams As Int = 0
	Private reqW As Int = 0                'ultima risoluzione richiesta alla camera
	Private reqH As Int = 0
End Sub

'CameraPanel: un Panel vuoto nel layout, usato dalla libreria Camera per il preview.
Public Sub Initialize(CameraPanel As Panel)
	'ATTENZIONE: chiamare Initialize UNA SOLA volta per istanza (vedi Main).
	nativeMe = Me
	
	'Bind su una porta locale libera (serve solo per l'invio).
	Dim bound As Boolean = False
	For i = 0 To 30
		Try
			udp.Initialize("udp", 45000 + i, 8192)
			bound = True
			Exit
		Catch
			Log("Porta UDP " & (45000 + i) & " occupata: " & LastException.Message)
		End Try
	Next
	If bound = False Then
		Log("Impossibile aprire il socket UDP")
		Return
	End If
	audioStream.Initialize("audioStream", Protocol.AUDIO_SAMPLE_RATE, False, Protocol.AUDIO_BITS, audioStream.VOLUME_SYSTEM)
	'False = mono (deve combaciare con PlayDataAudio in B4J)
	
	cam.Initialize(CameraPanel, False, Me, "cam")
End Sub

Sub cam_ready(Success As Boolean)
	If Success = False Then
		Log("Fotocamera non disponibile")
		Return
	End If
	
	ApplyPreviewSize
	camOrientation = nativeMe.RunMethod("getCameraOrientation", Array(cam.Front))
	Log($"Preview camera: ${previewW}x${previewH}, orientamento sensore: ${camOrientation}"$)
	
	cam.StartPreview
End Sub

'Sceglie, tra le risoluzioni di preview supportate, quella piu' vicina a quella del Setup.
Private Sub ApplyPreviewSize
	reqW = AppSetup.CamWidth
	reqH = AppSetup.CamHeight
	Dim sizes() As CameraSize
	sizes = cam.GetSupportedPreviewSizes
	Dim best As Int = 0
	Dim bestDiff As Int = 2147483647
	Dim d As Int
	For i = 0 To sizes.Length - 1
		d = Abs(sizes(i).Width - reqW) + Abs(sizes(i).Height - reqH)
		If d < bestDiff Then
			bestDiff = d
			best = i
		End If
	Next
	cam.SetPreviewSize(sizes(best).Width, sizes(best).Height)
	cam.CommitParameters
	
	Dim actual As CameraSize
	actual = cam.GetPreviewSize
	previewW = actual.Width
	previewH = actual.Height
End Sub

'Chiamata dopo che l'utente ha premuto "Applica" nel Setup.
'Qualita', fps, modalita', tessere, IP e audio valgono subito (letti da AppSetup a ogni frame);
'solo il cambio di risoluzione richiede di riavviare la preview della fotocamera.
Public Sub ApplySetup
	lastFrameMs = 0
	If previewW = 0 Then Return   'camera non ancora pronta: cam_ready usera' gia' i nuovi valori
	If AppSetup.CamWidth = reqW And AppSetup.CamHeight = reqH Then Return
	Try
		cam.StopPreview
		ApplyPreviewSize
		cam.StartPreview
		Log($"Nuova preview camera: ${previewW}x${previewH}"$)
	Catch
		Log("Cambio risoluzione non riuscito: " & LastException)
	End Try
End Sub

'Riceve i fotogrammi grezzi dalla fotocamera (formato NV21).
Sub cam_preview(Data() As Byte)
	If sending = False Then Return
	
	'se i frammenti del frame precedente non sono ancora partiti, salta questo fotogramma
	If frameBusy Then
		statSkipped = statSkipped + 1
		Return
	End If
	
	'limita i frame al secondo: oltre non serve e intaserebbe la rete
	Dim now As Long = DateTime.Now
	If now - lastFrameMs < 1000 / AppSetup.MaxFps Then Return
	lastFrameMs = now
	
	If Data.Length < previewW * previewH * 3 / 2 Then Return
	
	frameBusy = True
	Try
		If AppSetup.Mode = 0 Then
			'TESSERE: Java confronta ogni tessera con l'ultima inviata e restituisce
			'i datagram gia' pronti solo per quelle cambiate (+ una "di ripristino" ogni tanto)
			frameId = Bit.And(frameId + 1, 0xFFFF)
			Dim dg As List = nativeMe.RunMethod("encodeTiles", _
				Array(Data, previewW, previewH, camOrientation, cam.Front, AppSetup.Quality, _
				AppSetup.TileSize, AppSetup.Threshold, AppSetup.RefreshEvery, frameId, Protocol.VIDEO_FRAG_SIZE))
			SendTiles(dg)    'sub "resumable": ritorna subito, i datagram partono distanziati
		Else
			'FRAME INTERO
			Dim jpeg() As Byte = nativeMe.RunMethod("encodeFrame", _
				Array(Data, previewW, previewH, camOrientation, cam.Front, AppSetup.Quality))
			SendJpeg(jpeg)
		End If
	Catch
		Log("Errore codifica video: " & LastException)
		frameBusy = False
	End Try
End Sub

'Invia i datagram delle tessere cambiate, distanziandoli di fragGapMs.
Private Sub SendTiles(dg As List)
	Dim bytes As Int = 0
	For i = 0 To dg.Size - 1
		Dim d() As Byte = dg.Get(i)
		SendRaw(d)
		bytes = bytes + d.Length
		If i < dg.Size - 1 And fragGapMs > 0 Then Sleep(fragGapMs)
	Next
	statBytes = statBytes + bytes
	statDgrams = statDgrams + dg.Size
	statFrames = statFrames + 1
	LogStats
	frameBusy = False
End Sub

'Spezza il JPEG in frammenti numerati e li invia, distanziandoli di fragGapMs:
'una raffica di 10-15 datagram consecutivi, specie in Wi-Fi/broadcast, ne fa perdere
'molti, e basta perderne uno per scartare l'intero frame.
Private Sub SendJpeg(jpeg() As Byte)
	Dim chunk As Int = Protocol.VIDEO_FRAG_SIZE
	Dim fragCount As Int = Ceil(jpeg.Length / chunk)
	If fragCount > 255 Then
		Log("Frame troppo grande, scartato: " & jpeg.Length & " byte")
		frameBusy = False
		Return
	End If
	frameId = Bit.And(frameId + 1, 0xFFFF)
	
	For f = 0 To fragCount - 1
		Dim offset As Int = f * chunk
		Dim n As Int = Min(chunk, jpeg.Length - offset)
		Dim pkt(Protocol.VIDEO_HEADER_SIZE + n) As Byte
		pkt(0) = Protocol.PKT_VIDEO_JPEG
		pkt(1) = Bit.And(frameId, 0xFF)
		pkt(2) = Bit.And(Bit.ShiftRight(frameId, 8), 0xFF)
		pkt(3) = f
		pkt(4) = fragCount
		Bit.ArrayCopy(jpeg, offset, pkt, Protocol.VIDEO_HEADER_SIZE, n)
		SendRaw(pkt)
		If f < fragCount - 1 And fragGapMs > 0 Then Sleep(fragGapMs)
	Next
	
	statBytes = statBytes + jpeg.Length
	statDgrams = statDgrams + fragCount
	statFrames = statFrames + 1
	LogStats
	frameBusy = False
End Sub

'Ogni 2 secondi scrive nel Log quanto video sta davvero uscendo dal telefono.
Private Sub LogStats
	Dim now As Long = DateTime.Now
	If statStartMs = 0 Then statStartMs = now
	If now - statStartMs >= 2000 Then
		Dim secs As Double = (now - statStartMs) / 1000
		Log($"TX video: ${NumberFormat(statFrames / secs, 1, 1)} fps, ${NumberFormat(statBytes / statFrames / 1024, 1, 1)} KB/frame, ${NumberFormat(statDgrams / statFrames, 1, 1)} datagram/frame, ${NumberFormat(statBytes * 8 / secs / 1000, 0, 0)} kbit/s, fotogrammi saltati: ${statSkipped}"$)
		statStartMs = now
		statBytes = 0
		statFrames = 0
		statSkipped = 0
		statDgrams = 0
	End If
End Sub

'Riceve i campioni PCM catturati dal microfono.
Sub audioStream_RecordBuffer(Data() As Byte)
	If sending = False Or AppSetup.SendAudio = False Then Return
	Dim payload() As Byte = ADPCMCodec.Encode(Data)
	Dim pkt(1 + payload.Length) As Byte
	pkt(0) = Protocol.PKT_AUDIO
	Bit.ArrayCopy(payload, 0, pkt, 1, payload.Length)
	SendRaw(pkt)
End Sub

Private Sub SendRaw(pkt() As Byte)
	Try
		'UDPPacket LOCALE e nuovo a ogni invio: udp.Send e' asincrono (thread interno),
		'riusare lo stesso oggetto globale mentre i frammenti partono a raffica
		'fa arrivare al socket pacchetti senza buffer/indirizzo
		'("NullPointerException: null buffer || null address").
		Dim packet As UDPPacket
		packet.Initialize(pkt, AppSetup.TargetIP, Protocol.UDP_PORT)
		udp.Send(packet)
	Catch
		Log("Errore invio UDP: " & LastException)
	End Try
End Sub

Public Sub StartStreaming
	lastFrameMs = 0
	frameBusy = False
	statStartMs = 0
	statBytes = 0
	statFrames = 0
	statSkipped = 0
	statDgrams = 0
	sending = True
	audioStream.StartRecording
	audioStream.StartPlaying  'richiesto dal funzionamento interno della libreria
End Sub

Public Sub StopStreaming
	sending = False
	audioStream.StopRecording
	audioStream.StopPlaying
End Sub

Public Sub Release
	StopStreaming
	cam.StopPreview
	cam.Release
	udp.Close
End Sub

#If JAVA
import android.graphics.ImageFormat;
import android.graphics.Rect;
import android.graphics.YuvImage;
import android.view.WindowManager;
import android.content.Context;
import java.io.ByteArrayOutputStream;

/** Orientamento del sensore (0/90/180/270) della camera frontale o posteriore. */
public int getCameraOrientation(boolean front) {
	int facing = front ? android.hardware.Camera.CameraInfo.CAMERA_FACING_FRONT
	                   : android.hardware.Camera.CameraInfo.CAMERA_FACING_BACK;
	android.hardware.Camera.CameraInfo info = new android.hardware.Camera.CameraInfo();
	int n = android.hardware.Camera.getNumberOfCameras();
	for (int i = 0; i < n; i++) {
		android.hardware.Camera.getCameraInfo(i, info);
		if (info.facing == facing) return info.orientation;
	}
	return 0;
}

/** Ruota il frame NV21 nel verso dello schermo e lo comprime in JPEG. */
public byte[] encodeFrame(byte[] nv21, int w, int h, int camOrientation, boolean front, int quality) {
	WindowManager wm = (WindowManager) anywheresoftware.b4a.BA.applicationContext.getSystemService(Context.WINDOW_SERVICE);
	int degrees = wm.getDefaultDisplay().getRotation() * 90;
	int rot = front ? (camOrientation + degrees) % 360
	                : (camOrientation - degrees + 360) % 360;
	byte[] src = rotateNV21(nv21, w, h, rot);
	int ow = (rot % 180 == 0) ? w : h;
	int oh = (rot % 180 == 0) ? h : w;
	YuvImage yuv = new YuvImage(src, ImageFormat.NV21, ow, oh, null);
	ByteArrayOutputStream out = new ByteArrayOutputStream(16384);
	yuv.compressToJpeg(new Rect(0, 0, ow, oh), quality, out);
	return out.toByteArray();
}

/** Rotazione oraria di un frame NV21 di 0/90/180/270 gradi. */
private static byte[] rotateNV21(byte[] in, int w, int h, int rot) {
	if (rot == 0) return in;
	int frame = w * h;
	byte[] out = new byte[frame * 3 / 2];
	boolean swap = rot % 180 != 0;
	boolean xflip = rot % 270 != 0;
	boolean yflip = rot >= 180;
	int wOut = swap ? h : w;
	int hOut = swap ? w : h;
	for (int j = 0; j < h; j++) {
		for (int i = 0; i < w; i++) {
			int yIn = j * w + i;
			int uIn = frame + (j >> 1) * w + (i & ~1);
			int iS = swap ? j : i;
			int jS = swap ? i : j;
			int iOut = xflip ? wOut - iS - 1 : iS;
			int jOut = yflip ? hOut - jS - 1 : jS;
			int yOut = jOut * wOut + iOut;
			int uOut = frame + (jOut >> 1) * wOut + (iOut & ~1);
			out[yOut] = in[yIn];
			out[uOut] = in[uIn];
			out[uOut + 1] = in[uIn + 1];
		}
	}
	return out;
}
// ============================ INVIO A TESSERE ============================
// Stato: per ogni tessera, la "firma" (luminanza sottocampionata) dell'ultimo invio.
private byte[][] _ref;
private long[] _lastSent;
private int _refW = -1, _refH = -1, _refTile = -1;
private int _tileFrameCount = 0;

/**
 * Ruota il frame, lo divide in tessere tileSize x tileSize e comprime in JPEG SOLO
 * quelle cambiate rispetto all'ultimo invio (variazione media di grigio >= threshold),
 * piu' (ogni refreshEvery frame) la tessera inviata da piu' tempo, per riparare le perdite.
 * Restituisce i datagram gia' pronti. Formato: vedi Protocol.bas (PKT_VIDEO_TILE = 5,
 * intestazione 15 byte: i numeri 5 e 15 sono ripetuti qui perche' questo blocco Java
 * non vede le costanti B4X).
 */
public java.util.List<byte[]> encodeTiles(byte[] nv21, int w, int h, int camOrientation, boolean front,
		int quality, int tileSize, int threshold, int refreshEvery, int frameId, int fragSize) {
	WindowManager wm = (WindowManager) anywheresoftware.b4a.BA.applicationContext.getSystemService(Context.WINDOW_SERVICE);
	int degrees = wm.getDefaultDisplay().getRotation() * 90;
	int rot = front ? (camOrientation + degrees) % 360
	                : (camOrientation - degrees + 360) % 360;
	byte[] src = rotateNV21(nv21, w, h, rot);
	int ow = (rot % 180 == 0) ? w : h;
	int oh = (rot % 180 == 0) ? h : w;
	
	int cols = (ow + tileSize - 1) / tileSize;
	int rows = (oh + tileSize - 1) / tileSize;
	int n = cols * rows;
	if (_ref == null || ow != _refW || oh != _refH || tileSize != _refTile || _ref.length != n) {
		_ref = new byte[n][];
		_lastSent = new long[n];
		_refW = ow; _refH = oh; _refTile = tileSize;
		_tileFrameCount = 0;
	}
	
	boolean[] send = new boolean[n];
	byte[][] sig = new byte[n][];
	for (int t = 0; t < n; t++) {
		int x = (t % cols) * tileSize, y = (t / cols) * tileSize;
		int tw = Math.min(tileSize, ow - x), th = Math.min(tileSize, oh - y);
		sig[t] = signature(src, ow, x, y, tw, th);
		if (_ref[t] == null || changed(sig[t], _ref[t], threshold)) send[t] = true;
	}
	
	_tileFrameCount++;
	if (refreshEvery > 0 && _tileFrameCount % refreshEvery == 0) {
		int oldest = -1;
		long oldestTime = Long.MAX_VALUE;
		for (int t = 0; t < n; t++) {
			if (!send[t] && _lastSent[t] < oldestTime) { oldestTime = _lastSent[t]; oldest = t; }
		}
		if (oldest >= 0) send[oldest] = true;
	}
	
	YuvImage yuv = new YuvImage(src, ImageFormat.NV21, ow, oh, null);
	java.util.ArrayList<byte[]> out = new java.util.ArrayList<byte[]>();
	ByteArrayOutputStream bos = new ByteArrayOutputStream(8192);
	long now = System.currentTimeMillis();
	for (int t = 0; t < n; t++) {
		if (!send[t]) continue;
		int x = (t % cols) * tileSize, y = (t / cols) * tileSize;
		int tw = Math.min(tileSize, ow - x), th = Math.min(tileSize, oh - y);
		bos.reset();
		yuv.compressToJpeg(new Rect(x, y, x + tw, y + th), quality, bos);
		byte[] jpeg = bos.toByteArray();
		int fragCount = (jpeg.length + fragSize - 1) / fragSize;
		if (fragCount < 1 || fragCount > 255) continue;
		for (int f = 0; f < fragCount; f++) {
			int off = f * fragSize;
			int len = Math.min(fragSize, jpeg.length - off);
			byte[] d = new byte[15 + len];
			d[0] = 5;
			put16(d, 1, frameId);
			put16(d, 3, t);
			d[5] = (byte) f;
			d[6] = (byte) fragCount;
			put16(d, 7, ow);
			put16(d, 9, oh);
			put16(d, 11, tileSize);
			put16(d, 13, tileSize);
			System.arraycopy(jpeg, off, d, 15, len);
			out.add(d);
		}
		_ref[t] = sig[t];
		_lastSent[t] = now;
	}
	return out;
}

/** Campioni di luminanza ogni 4 pixel in orizzontale e verticale (basta per rilevare i cambiamenti). */
private static byte[] signature(byte[] y, int stride, int x0, int y0, int tw, int th) {
	byte[] s = new byte[((tw + 3) / 4) * ((th + 3) / 4)];
	int k = 0;
	for (int j = 0; j < th; j += 4) {
		int row = (y0 + j) * stride + x0;
		for (int i = 0; i < tw; i += 4) s[k++] = y[row + i];
	}
	return s;
}

/** True se la differenza media assoluta tra le due firme raggiunge la soglia. */
private static boolean changed(byte[] a, byte[] b, int threshold) {
	if (a.length != b.length) return true;
	long sum = 0;
	for (int i = 0; i < a.length; i++) sum += Math.abs((a[i] & 0xFF) - (b[i] & 0xFF));
	return sum >= (long) threshold * a.length;
}

private static void put16(byte[] d, int pos, int v) {
	d[pos] = (byte) (v & 0xFF);
	d[pos + 1] = (byte) ((v >> 8) & 0xFF);
}
#End If