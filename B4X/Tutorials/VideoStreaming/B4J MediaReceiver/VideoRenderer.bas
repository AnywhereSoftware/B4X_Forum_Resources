B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=10.7
@EndOfDesignText@
'Class - VideoRenderer.bas (B4J)
'Disegna il "canvas" video (Protocol.NUM_BLOCKS medie di luminanza, una per
'macroblocco) su una ImageView, espandendo ogni valore in un quadrato
'BLOCK_SIZE x BLOCK_SIZE pixel (effetto "mosaico" in scala di grigi).
'
'Nota: i valori 160/120/4/40/30 sono ripetuti qui in Java perche' il blocco
'#IF JAVA viene compilato a parte e non vede le costanti B4X di Protocol.bas.
'Se cambi quei valori in Protocol.bas, aggiornali anche qui sotto.

Sub Class_Globals
	Private nativeMe As JavaObject
End Sub

Public Sub Initialize(TargetImageView As ImageView)
	nativeMe = Me
	Dim ivNative As JavaObject = TargetImageView
	nativeMe.RunMethod("initRenderer", Array(ivNative))
End Sub

Public Sub RenderCanvas(canvas() As Byte)
	nativeMe.RunMethod("render", Array(canvas))
End Sub

#IF JAVA
import javafx.scene.image.*;
import javafx.scene.paint.Color;

	javafx.scene.image.ImageView _iv;
	static final int VW = 160, VH = 120, BS = 4, BX = 40, BY = 30;

	public void initRenderer(Object iv) {
		_iv = (javafx.scene.image.ImageView) iv;
	}

	public void render(byte[] canvas) {
		WritableImage img = new WritableImage(VW, VH);
		PixelWriter pw = img.getPixelWriter();
		for (int by = 0; by < BY; by++) {
			for (int bx = 0; bx < BX; bx++) {
				int v = canvas[by * BX + bx] & 0xFF;
				double g = v / 255.0;
				Color c = new Color(g, g, g, 1.0);
				for (int yy = 0; yy < BS; yy++) {
					for (int xx = 0; xx < BS; xx++) {
						pw.setColor(bx * BS + xx, by * BS + yy, c);
					}
				}
			}
		}
		_iv.setImage(img);
	}
#End If
