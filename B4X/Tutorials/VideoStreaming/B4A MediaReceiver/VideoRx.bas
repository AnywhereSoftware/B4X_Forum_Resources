B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Class - VideoRx.bas (B4A, progetto RICEVITORE)
'Gestisce TUTTO il video in ingresso, per entrambe le modalita' scelte dal Setup del trasmettitore:
'  - PKT_VIDEO_JPEG (4): frame intero, spezzato in frammenti -> riassemblato e mostrato.
'  - PKT_VIDEO_TILE (5): tessere -> ognuna riassemblata, decodificata e disegnata nella
'    posizione giusta di una Bitmap "persistente"; le tessere non ricevute restano com'erano.
'Il ricevitore non ha impostazioni: dimensioni e tessere arrivano nell'intestazione dei pacchetti.
'
'Il lavoro e' in Java (BitmapFactory/Canvas di Android, nessuna libreria esterna) perche'
'riassemblare e decodificare in B4X sarebbe molto piu' lento e lungo.

Sub Class_Globals
	Private nativeMe As JavaObject
End Sub

'Si puo' richiamare piu' volte (es. quando l'Activity viene ricreata): cambia solo la ImageView.
Public Sub Initialize(TargetImageView As ImageView)
	nativeMe = Me
	Dim ivNative As JavaObject = TargetImageView
	nativeMe.RunMethod("initVideo", Array(ivNative))
End Sub

'Da chiamare con ogni datagram video. off/length: parte valida del buffer (Packet.Offset / Packet.Length).
Public Sub OnDatagram(data() As Byte, off As Int, length As Int)
	nativeMe.RunMethod("onDatagram", Array(data, off, length))
End Sub

'Statistiche dall'ultima chiamata (poi si azzerano). Stringa vuota se non e' arrivato nulla.
Public Sub Stats As String
	Dim s As String = nativeMe.RunMethod("stats", Null)
	Return s
End Sub

#If JAVA
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;

	android.widget.ImageView _iv;

	// --- stato TESSERE ---
	Bitmap _canvasBmp;
	android.graphics.Canvas _cv;
	boolean _canvasOnScreen = false;
	int _imgW = 0, _imgH = 0, _tileW = 0, _tileH = 0, _cols = 0;
	int[] _tFrame = new int[0];
	int[] _tCount = new int[0];
	int[] _tRecv = new int[0];
	boolean[] _tDone = new boolean[0];
	byte[][][] _tFrags = new byte[0][][];

	// --- stato FRAME INTERO ---
	int _curFrame = -1, _fCount = 0, _fRecv = 0;
	byte[][] _fFrags = new byte[256][];
	boolean[] _fGot = new boolean[256];

	// --- statistiche ---
	int _shown = 0, _lost = 0, _bad = 0;
	long _bytes = 0;

	public void initVideo(Object iv) {
		_iv = (android.widget.ImageView) iv;
		_iv.setScaleType(android.widget.ImageView.ScaleType.FIT_CENTER);   // mantiene le proporzioni
		_canvasOnScreen = false;                                            // la nuova view e' vuota
	}

	private static int u16(byte[] d, int p) {
		return (d[p] & 0xFF) | ((d[p + 1] & 0xFF) << 8);
	}

	public void onDatagram(byte[] d, int off, int len) {
		if (len < 1 || _iv == null) return;
		int type = d[off] & 0xFF;
		if (type == 4) onJpegFragment(d, off, len);        // PKT_VIDEO_JPEG
		else if (type == 5) onTileFragment(d, off, len);   // PKT_VIDEO_TILE
	}

	// ====================== FRAME INTERO ======================
	// Intestazione 5 byte: tipo, frameId(2), indice frammento, numero frammenti.
	private void onJpegFragment(byte[] d, int off, int len) {
		if (len <= 5) return;
		int fid = u16(d, off + 1);
		int idx = d[off + 3] & 0xFF;
		int cnt = d[off + 4] & 0xFF;
		if (cnt == 0 || idx >= cnt) return;

		if (fid != _curFrame) {
			if (_curFrame >= 0) {
				int diff = (fid - _curFrame) & 0xFFFF;
				if (diff >= 32768) return;               // frammento in ritardo di un frame piu' vecchio
				if (_fRecv < _fCount) _lost++;           // il frame precedente non e' stato completato
			}
			_curFrame = fid;
			_fCount = cnt;
			_fRecv = 0;
			java.util.Arrays.fill(_fGot, false);
		}
		if (cnt != _fCount || _fGot[idx]) return;

		_fFrags[idx] = java.util.Arrays.copyOfRange(d, off + 5, off + len);
		_fGot[idx] = true;
		_fRecv++;
		if (_fRecv == _fCount) showFrame();
	}

	private void showFrame() {
		int total = 0;
		for (int i = 0; i < _fCount; i++) total += _fFrags[i].length;
		byte[] jpeg = new byte[total];
		int p = 0;
		for (int i = 0; i < _fCount; i++) {
			System.arraycopy(_fFrags[i], 0, jpeg, p, _fFrags[i].length);
			p += _fFrags[i].length;
		}
		Bitmap b = BitmapFactory.decodeByteArray(jpeg, 0, total);
		if (b == null) { _bad++; return; }
		_iv.setImageBitmap(b);
		_canvasOnScreen = false;                         // ora la ImageView mostra un frame intero
		_shown++;
		_bytes += total;
	}

	// ====================== TESSERE ======================
	// Intestazione 15 byte: tipo, frameId(2), tessera(2), frammento, n.frammenti,
	// larghezza img(2), altezza img(2), larghezza tessera(2), altezza tessera(2).
	private void relayout(int iw, int ih, int tw, int th) {
		_imgW = iw; _imgH = ih; _tileW = tw; _tileH = th;
		_cols = (iw + tw - 1) / tw;
		int rows = (ih + th - 1) / th;
		int n = _cols * rows;
		_tFrame = new int[n];
		java.util.Arrays.fill(_tFrame, -1);
		_tCount = new int[n];
		_tRecv = new int[n];
		_tDone = new boolean[n];
		_tFrags = new byte[n][][];
		_canvasBmp = Bitmap.createBitmap(iw, ih, Bitmap.Config.ARGB_8888);
		_cv = new android.graphics.Canvas(_canvasBmp);
		_cv.drawColor(0xFF000000);
		_canvasOnScreen = false;
	}

	private void onTileFragment(byte[] d, int off, int len) {
		if (len < 16) return;                            // intestazione 15 byte + almeno 1 di dati
		int frameId = u16(d, off + 1);
		int tile = u16(d, off + 3);
		int fi = d[off + 5] & 0xFF;
		int fc = d[off + 6] & 0xFF;
		int iw = u16(d, off + 7), ih = u16(d, off + 9);
		int tw = u16(d, off + 11), th = u16(d, off + 13);
		if (fc == 0 || fi >= fc || iw <= 0 || ih <= 0 || tw <= 0 || th <= 0) return;
		if (iw != _imgW || ih != _imgH || tw != _tileW || th != _tileH) relayout(iw, ih, tw, th);
		if (tile >= _tFrame.length) return;

		if (_tFrame[tile] != frameId) {
			if (_tFrame[tile] >= 0) {
				int diff = (frameId - _tFrame[tile]) & 0xFFFF;
				if (diff >= 32768) return;
				if (!_tDone[tile]) _lost++;
			}
			_tFrame[tile] = frameId;
			_tCount[tile] = fc;
			_tRecv[tile] = 0;
			_tDone[tile] = false;
			_tFrags[tile] = new byte[fc][];
		}
		if (_tDone[tile] || fc != _tCount[tile] || _tFrags[tile][fi] != null) return;

		_tFrags[tile][fi] = java.util.Arrays.copyOfRange(d, off + 15, off + len);
		_tRecv[tile]++;
		if (_tRecv[tile] == _tCount[tile]) {
			_tDone[tile] = true;
			drawTile(tile);
			_tFrags[tile] = null;
		}
	}

	private void drawTile(int tile) {
		try {
			int total = 0;
			for (byte[] b : _tFrags[tile]) total += b.length;
			byte[] jpeg = new byte[total];
			int p = 0;
			for (byte[] b : _tFrags[tile]) {
				System.arraycopy(b, 0, jpeg, p, b.length);
				p += b.length;
			}
			Bitmap tb = BitmapFactory.decodeByteArray(jpeg, 0, total);
			if (tb == null) { _bad++; return; }
			int x = (tile % _cols) * _tileW;
			int y = (tile / _cols) * _tileH;
			_cv.drawBitmap(tb, x, y, null);
			tb.recycle();
			if (!_canvasOnScreen) {
				_iv.setImageBitmap(_canvasBmp);          // prima tessera, o si arriva da un frame intero
				_canvasOnScreen = true;
			} else {
				_iv.invalidate();                        // stessa Bitmap modificata: basta ridisegnare
			}
			_shown++;
			_bytes += total;
		} catch (Exception e) {
			_bad++;
		}
	}

	public String stats() {
		if (_shown == 0 && _lost == 0 && _bad == 0) return "";
		String s = "RX video (ultimi 2 s): mostrati " + _shown + ", persi " + _lost
				+ ", non validi " + _bad + ", " + (_bytes / 1024) + " KB";
		_shown = 0; _lost = 0; _bad = 0; _bytes = 0;
		return s;
	}
#End If