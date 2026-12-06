B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=10.7
@EndOfDesignText@
'Class - TileCanvas.bas (B4J)
'Riceve i datagram video a tessere (PKT_VIDEO_TILE), riassembla i frammenti di ogni
'tessera, decodifica il piccolo JPEG e lo disegna nella posizione giusta di un'immagine
'"persistente" mostrata nella ImageView: le tessere non ricevute restano come erano.
'
'Il ricevitore NON ha impostazioni: dimensioni immagine e tessere arrivano nell'intestazione
'di ogni pacchetto (vedi Protocol.bas), quindi segue da solo il Setup del telefono.
'
'Tutto il lavoro pesante e' nel blocco Java qui sotto (JavaFX, nessuna libreria esterna).

Sub Class_Globals
	Private nativeMe As JavaObject
End Sub

Public Sub Initialize(TargetImageView As ImageView)
	nativeMe = Me
	Dim ivNative As JavaObject = TargetImageView
	nativeMe.RunMethod("initTiles", Array(ivNative))
End Sub

'Da chiamare con ogni datagram il cui primo byte e' Protocol.PKT_VIDEO_TILE.
'off/length: parte valida del buffer (Packet.Offset / Packet.Length).
Public Sub OnDatagram(data() As Byte, off As Int, length As Int)
	nativeMe.RunMethod("onDatagram", Array(data, off, length))
End Sub

'Statistiche dall'ultima chiamata (poi si azzerano). Stringa vuota se non e' arrivato nulla.
Public Sub Stats As String
	Dim s As String = nativeMe.RunMethod("stats", Null)
	Return s
End Sub

#IF JAVA
import java.io.ByteArrayInputStream;

	javafx.scene.image.ImageView _iv;
	javafx.scene.image.WritableImage _canvas;
	int _imgW = 0, _imgH = 0, _tileW = 0, _tileH = 0, _cols = 0;
	int[] _tFrame = new int[0];        // ultimo frameId visto per tessera
	int[] _tCount = new int[0];        // frammenti attesi
	int[] _tRecv = new int[0];         // frammenti ricevuti
	boolean[] _tDone = new boolean[0]; // tessera gia' disegnata per quel frameId
	byte[][][] _tFrags = new byte[0][][];
	int _shown = 0, _lost = 0, _bad = 0;
	long _bytes = 0;

	public void initTiles(Object iv) {
		_iv = (javafx.scene.image.ImageView) iv;
	}

	private static int u16(byte[] d, int p) {
		return (d[p] & 0xFF) | ((d[p + 1] & 0xFF) << 8);
	}

	// Nuove dimensioni (o primo pacchetto): prepara le strutture e un'immagine nera.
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
		_canvas = new javafx.scene.image.WritableImage(iw, ih);
		int[] black = new int[iw * ih];
		java.util.Arrays.fill(black, 0xFF000000);
		_canvas.getPixelWriter().setPixels(0, 0, iw, ih,
				javafx.scene.image.PixelFormat.getIntArgbInstance(), black, 0, iw);
		_iv.setImage(_canvas);
	}

	public void onDatagram(byte[] d, int off, int len) {
		if (len < 16) return;                         // intestazione 15 byte + almeno 1 di dati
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
				if (diff >= 32768) return;            // frammento in ritardo di un frame piu' vecchio
				if (!_tDone[tile]) _lost++;           // la tessera precedente non si e' mai completata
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
			javafx.scene.image.Image img = new javafx.scene.image.Image(new ByteArrayInputStream(jpeg));
			if (img.isError() || img.getWidth() <= 0) { _bad++; return; }
			int x = (tile % _cols) * _tileW;
			int y = (tile / _cols) * _tileH;
			int w = Math.min((int) img.getWidth(), _imgW - x);
			int h = Math.min((int) img.getHeight(), _imgH - y);
			if (w <= 0 || h <= 0) return;
			_canvas.getPixelWriter().setPixels(x, y, w, h, img.getPixelReader(), 0, 0);
			// se prima era mostrato un frame intero (altra modalita'), rimetti la tela a tessere
			if (_iv.getImage() != _canvas) _iv.setImage(_canvas);
			_shown++;
			_bytes += total;
		} catch (Exception e) {
			_bad++;
		}
	}

	public String stats() {
		if (_shown == 0 && _lost == 0 && _bad == 0) return "";
		String s = "RX tessere (ultimi 2 s): disegnate " + _shown + ", perse " + _lost
				+ ", non valide " + _bad + ", " + (_bytes / 1024) + " KB";
		_shown = 0; _lost = 0; _bad = 0; _bytes = 0;
		return s;
	}
#End If