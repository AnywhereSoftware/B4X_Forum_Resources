B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: ColorChanged (Color As Int)

'ModernUI color picker (ReUI look): a square for saturation and brightness, a bar for the hue, a hex field
'with a preview and a row of swatches. ColorChanged is raised while the finger moves and when a hex code or a
'swatch is chosen; it is never raised by setting Color in code. Dragging on the square and the bar needs a
'finger; for a screen reader the hex field and the swatches do the same job. The base view should be
'PreferredHeight high.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private svImage, svThumb, svTouch, hueImage, hueThumb, hueTouch, preview, svFrame, hueFrame As B4XView
	Private hexInput As MUInput
	Private swatchViews As List
	Private swatches As List
	Private mHue As Float
	Private mSat As Float = 0.8
	Private mVal As Float = 0.9
	Private mEnabled As Boolean = True
	Private mDescription As String = "Color"
	Private mSwatchText As String = "Color"
	Private mSilent As Boolean
	Private mDisposed As Boolean
	Private Const SV_H As Int = 176dip
	Private Const BAR_H As Int = 24dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	InitLists
End Sub

Private Sub InitLists
	swatchViews.Initialize
	swatches.Initialize
	swatches.AddAll(Array As Int(0xFFDC2626, 0xFFEA580C, 0xFFCA8A04, 0xFF16A34A, 0xFF0D9488, 0xFF2563EB, 0xFF7C3AED, 0xFFDB2777))
End Sub

Public Sub AddToParent (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim b As B4XView = xui.CreatePanel("")
	Parent.AddView(b, Left, Top, Width, Height)
	Dim props As Map
	props.Initialize
	DesignerCreateView(b, Null, props)
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	If swatches.IsInitialized = False Then InitLists
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	Dim iv1, iv2 As ImageView
	iv1.Initialize("")
	iv2.Initialize("")
	svImage = iv1
	hueImage = iv2
	svFrame = xui.CreatePanel("")
	hueFrame = xui.CreatePanel("")
	MUNative.SetStretch(svImage)
	MUNative.SetStretch(hueImage)
	svThumb = xui.CreatePanel("")
	hueThumb = xui.CreatePanel("")
	preview = xui.CreatePanel("")
	svTouch = xui.CreatePanel("sv")
	svTouch.Color = xui.Color_Transparent
	hueTouch = xui.CreatePanel("hue")
	hueTouch.Color = xui.Color_Transparent
	mBase.AddView(svFrame, 0, 0, 1dip, 1dip)
	svFrame.AddView(svImage, 0, 0, 1dip, 1dip)
	mBase.AddView(svThumb, 0, 0, 1dip, 1dip)
	mBase.AddView(hueFrame, 0, 0, 1dip, 1dip)
	hueFrame.AddView(hueImage, 0, 0, 1dip, 1dip)
	mBase.AddView(hueThumb, 0, 0, 1dip, 1dip)
	svFrame.SetColorAndBorder(xui.Color_White, 0, 0, 10dip)
	hueFrame.SetColorAndBorder(xui.Color_White, 0, 0, BAR_H / 2)
	MUNative.SetClipToOutline(svFrame)
	MUNative.SetClipToOutline(hueFrame)
	mBase.AddView(preview, 0, 0, 1dip, 1dip)
	mBase.AddView(svTouch, 0, 0, 1dip, 1dip)
	mBase.AddView(hueTouch, 0, 0, 1dip, 1dip)
	hexInput.Initialize(Me, "hex")
	hexInput.AddToParent(mBase, 0, 0, 120dip, 48dip)
	hexInput.ContentDescription = "Hex code"
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

'Height in pixels that fits the square, the bar, the hex field and the swatches.
Public Sub PreferredHeight As Int
	Return SV_H + 14dip + BAR_H + 14dip + 48dip + 10dip + 44dip
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim w As Int = mBase.Width
	svFrame.SetLayoutAnimated(0, 0, 0, w, SV_H)
	svImage.SetLayoutAnimated(0, 0, 0, w, SV_H)
	svTouch.SetLayoutAnimated(0, 0, 0, w, SV_H)
	Dim barTop As Int = SV_H + 14dip
	hueFrame.SetLayoutAnimated(0, 0, barTop, w, BAR_H)
	hueImage.SetLayoutAnimated(0, 0, 0, w, BAR_H)
	hueTouch.SetLayoutAnimated(0, 0, barTop - 8dip, w, BAR_H + 16dip)
	Dim rowTop As Int = barTop + BAR_H + 14dip
	preview.SetLayoutAnimated(0, 0, rowTop + 6dip, 36dip, 36dip)
	hexInput.mBase.SetLayoutAnimated(0, 48dip, rowTop, Min(160dip, w - 48dip), 48dip)
	hexInput.Base_Resize(Min(160dip, w - 48dip), 48dip)
	BuildHueBar
	BuildSwatches(rowTop + 48dip + 10dip)
	ApplyTheme
End Sub

Private Sub BuildSwatches (Top As Int)
	For Each v As B4XView In swatchViews
		v.RemoveViewFromParent
	Next
	swatchViews.Clear
	Dim n As Int = swatches.Size
	If n = 0 Then Return
	Dim w As Int = mBase.Width
	Dim slot As Int = Min(44dip, w / n)
	Dim current As Int = getColor
	For i = 0 To n - 1
		Dim c As Int = swatches.Get(i)
		Dim chip As B4XView = xui.CreatePanel("swatch")
		chip.Tag = c
		mBase.AddView(chip, i * slot, Top, slot, 44dip)
		chip.Color = xui.Color_Transparent
		Dim dot As B4XView = xui.CreatePanel("")
		chip.AddView(dot, (slot - 28dip) / 2, 8dip, 28dip, 28dip)
		Dim same As Boolean = (Bit.And(c, 0xFFFFFF) = Bit.And(current, 0xFFFFFF))
		Dim ringColor As Int = 0
		If same Then ringColor = MUTheme.GetColor(MUTheme.FOREGROUND)
		dot.SetColorAndBorder(c, IIfInt(same, 2dip, 0), ringColor, 14dip)
		MUNative.SetDecorative(dot)
		MUNative.SetRipple2(chip, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.1), 14dip, (slot - 28dip) / 2, 8dip)
		MUNative.SetContentDescription(chip, mSwatchText & " " & HexOf(c))
		MUNative.SetSelected(chip, same)
		chip.Enabled = mEnabled
		swatchViews.Add(chip)
	Next
End Sub

Private Sub IIfInt (Condition As Boolean, Yes As Int, No As Int) As Int
	If Condition Then Return Yes
	Return No
End Sub

'---------------------------------------------------------------------- colors

Private Sub HsvToColor (H As Float, S As Float, V As Float) As Int
	Dim c As Float = V * S
	Dim hp As Float = H / 60
	Dim x As Float = c * (1 - Abs((hp Mod 2) - 1))
	Dim r, g, b As Float
	Select Floor(hp)
		Case 0
			r = c
			g = x
		Case 1
			r = x
			g = c
		Case 2
			g = c
			b = x
		Case 3
			g = x
			b = c
		Case 4
			r = x
			b = c
		Case Else
			r = c
			b = x
	End Select
	Dim m As Float = V - c
	Return xui.Color_RGB(Round(255 * (r + m)), Round(255 * (g + m)), Round(255 * (b + m)))
End Sub

Private Sub SetFromColor (Value As Int)
	Dim r As Float = Bit.And(Bit.ShiftRight(Value, 16), 255) / 255
	Dim g As Float = Bit.And(Bit.ShiftRight(Value, 8), 255) / 255
	Dim b As Float = Bit.And(Value, 255) / 255
	Dim mx As Float = Max(r, Max(g, b))
	Dim mn As Float = Min(r, Min(g, b))
	Dim d As Float = mx - mn
	Dim h As Float = 0
	If d > 0 Then
		If mx = r Then
			h = 60 * (((g - b) / d) Mod 6)
		Else If mx = g Then
			h = 60 * (((b - r) / d) + 2)
		Else
			h = 60 * (((r - g) / d) + 4)
		End If
	End If
	If h < 0 Then h = h + 360
	mHue = h
	If mx > 0 Then mSat = d / mx Else mSat = 0
	mVal = mx
End Sub

Private Sub HexOf (Value As Int) As String
	Dim rgb As Int = Bit.And(Value, 0xFFFFFF)
	Return "#" & Bit.ToHexString(rgb + 0x1000000).SubString(1).ToUpperCase
End Sub

'Reads "#RRGGBB" or "RRGGBB". Returns -1 when the text is not a color.
Private Sub ParseHex (Text As String) As Int
	Dim t As String = Text.Trim
	If t.StartsWith("#") Then t = t.SubString(1)
	If t.Length <> 6 Then Return -1
	For i = 0 To 5
		Dim ch As String = t.SubString2(i, i + 1).ToLowerCase
		If "0123456789abcdef".Contains(ch) = False Then Return -1
	Next
	Return Bit.Or(0xFF000000, Bit.ParseInt(t, 16))
End Sub

'---------------------------------------------------------------------- drawing

'The surface to draw on: an Android Bitmap or a JavaFX Canvas.
Private Sub NewBitmap (W As Int, H As Int) As JavaObject
#if B4A
	Dim bc As JavaObject
	bc.InitializeStatic("android.graphics.Bitmap")
	Dim cfg As JavaObject
	cfg.InitializeStatic("android.graphics.Bitmap$Config")
	Dim jb As JavaObject = bc.RunMethodJO("createBitmap", Array(W, H, cfg.GetField("ARGB_8888")))
	Return jb
#else if B4J
	Dim jb As JavaObject
	Dim cw As Double = W
	Dim ch As Double = H
	jb.InitializeNewInstance("javafx.scene.canvas.Canvas", Array(cw, ch))
	Return jb
#end if
End Sub

'What FillGradient draws on: an Android Canvas or a JavaFX GraphicsContext.
Private Sub OpenCanvas (Surface As JavaObject) As JavaObject
#if B4A
	Dim cvs As JavaObject
	cvs.InitializeNewInstance("android.graphics.Canvas", Array(Surface))
	Return cvs
#else if B4J
	Dim gc As JavaObject = Surface.RunMethod("getGraphicsContext2D", Null)
	Return gc
#end if
End Sub

'The finished surface as a picture for an ImageView.
Private Sub SurfaceBitmap (Surface As JavaObject) As B4XBitmap
#if B4A
	Dim bmp As Bitmap = Surface
	Return bmp
#else if B4J
	Dim params As JavaObject
	params.InitializeNewInstance("javafx.scene.SnapshotParameters", Null)
	Dim colors As JavaObject
	colors.InitializeStatic("javafx.scene.paint.Color")
	params.RunMethod("setFill", Array(colors.GetField("TRANSPARENT")))
	Dim snap As JavaObject = Surface.RunMethod("snapshot", Array(params, Null))
	Dim img As Image = snap
	Return img
#end if
End Sub

#if B4J
Private Sub CssColor (Value As Int) As String
	Dim r As Int = Bit.And(Bit.ShiftRight(Value, 16), 255)
	Dim g As Int = Bit.And(Bit.ShiftRight(Value, 8), 255)
	Dim b As Int = Bit.And(Value, 255)
	Dim a As Double = Bit.And(Bit.ShiftRight(Value, 24), 255) / 255
	Return "rgba(" & r & "," & g & "," & b & "," & a & ")"
End Sub
#end if

'Fills a rectangle with a straight gradient from Color0 to Color1 along the line X0,Y0 to X1,Y1.
Private Sub FillGradient (Target As JavaObject, L As Float, T As Float, R As Float, B As Float, X0 As Float, Y0 As Float, X1 As Float, Y1 As Float, Color0 As Int, Color1 As Int)
#if B4J
	Dim css As String = "linear-gradient(from " & X0 & "px " & Y0 & "px to " & X1 & "px " & Y1 & "px, " & CssColor(Color0) & ", " & CssColor(Color1) & ")"
	Dim gradients As JavaObject
	gradients.InitializeStatic("javafx.scene.paint.LinearGradient")
	Dim gx As Double = L
	Dim gy As Double = T
	Dim gw As Double = R - L
	Dim gh As Double = B - T
	Target.RunMethod("setFill", Array(gradients.RunMethod("valueOf", Array(css))))
	Target.RunMethod("fillRect", Array(gx, gy, gw, gh))
	Return
#end if
#if B4A
	Dim tiles As JavaObject
	tiles.InitializeStatic("android.graphics.Shader$TileMode")
	Dim shader As JavaObject
	shader.InitializeNewInstance("android.graphics.LinearGradient", Array(X0, Y0, X1, Y1, Color0, Color1, tiles.GetField("CLAMP")))
	Dim paint As JavaObject
	paint.InitializeNewInstance("android.graphics.Paint", Array(1))
	paint.RunMethod("setShader", Array(shader))
	Target.RunMethod("drawRect", Array(L, T, R, B, paint))
#end if
End Sub

'The bitmaps are drawn at the size they are shown: an ImageView does not stretch a small bitmap here.
Private Sub BuildHueBar
	Dim w As Int = Max(1, mBase.Width)
	Dim h As Int = BAR_H
	Dim jb As JavaObject = NewBitmap(w, h)
	Dim cvs As JavaObject = OpenCanvas(jb)
	Dim seg As Float = w / 6
	Dim fh As Float = h
	For i = 0 To 5
		Dim x0 As Float = i * seg
		Dim x1 As Float = (i + 1) * seg
		If i = 5 Then x1 = w
		FillGradient(cvs, x0, 0, x1, fh, x0, 0, x1, 0, HsvToColor(i * 60, 1, 1), HsvToColor((i + 1) * 60 Mod 360, 1, 1))
	Next
	hueImage.SetBitmap(SurfaceBitmap(jb))
	MUNative.SetDecorative(hueImage)
End Sub

'The square for the current hue: white to the hue from left to right, then to black from top to bottom.
Private Sub BuildSquare
	Dim w As Int = Max(1, mBase.Width)
	Dim h As Int = SV_H
	Dim jb As JavaObject = NewBitmap(w, h)
	Dim cvs As JavaObject = OpenCanvas(jb)
	Dim fw As Float = w
	Dim fh As Float = h
	FillGradient(cvs, 0, 0, fw, fh, 0, 0, fw, 0, xui.Color_White, HsvToColor(mHue, 1, 1))
	FillGradient(cvs, 0, 0, fw, fh, 0, 0, 0, fh, 0x00000000, 0xFF000000)
	svImage.SetBitmap(SurfaceBitmap(jb))
	MUNative.SetDecorative(svImage)
End Sub

Private Sub PlaceThumbs
	Dim w As Int = mBase.Width
	Dim sz As Int = 22dip
	svThumb.SetLayoutAnimated(0, mSat * w - sz / 2, (1 - mVal) * SV_H - sz / 2, sz, sz)
	svThumb.SetColorAndBorder(HsvToColor(mHue, mSat, mVal), 3dip, xui.Color_White, sz / 2)
	MUNative.SetDecorative(svThumb)
	Dim hz As Int = BAR_H + 6dip
	hueThumb.SetLayoutAnimated(0, (mHue / 360) * w - hz / 2, SV_H + 14dip - 3dip, hz, hz)
	hueThumb.SetColorAndBorder(HsvToColor(mHue, 1, 1), 3dip, xui.Color_White, hz / 2)
	MUNative.SetDecorative(hueThumb)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	BuildSquare
	PlaceThumbs
	Dim c As Int = getColor
	preview.SetColorAndBorder(c, 1dip, MUTheme.GetColor(MUTheme.BORDER), 18dip)
	MUNative.SetDecorative(preview)
	mSilent = True
	hexInput.Text = HexOf(c)
	mSilent = False
	MUNative.SetContentDescription(svTouch, mDescription & ", " & HexOf(c))
	MUNative.SetContentDescription(hueTouch, mDescription & ", hue")
	svTouch.Enabled = mEnabled
	hueTouch.Enabled = mEnabled
	hexInput.Enabled = mEnabled
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	BuildSwatches(hexInput.mBase.Top + 48dip + 10dip)
End Sub

'Updates what changed while the finger moves, without rebuilding everything.
Private Sub Update (RedrawSquare As Boolean)
	If RedrawSquare Then BuildSquare
	PlaceThumbs
	Dim c As Int = getColor
	preview.SetColorAndBorder(c, 1dip, MUTheme.GetColor(MUTheme.BORDER), 18dip)
	mSilent = True
	hexInput.Text = HexOf(c)
	mSilent = False
	MUKit.Raise1(mCallback, mEventName, "_ColorChanged", c)
End Sub

Private Sub sv_Touch (Action As Int, X As Float, Y As Float)
	If mDisposed Or mEnabled = False Then Return
	If Action = 0 Then MUNative.SetDisallowIntercept(mBase, True)
	If Action = 3 Then Return
	mSat = Max(0, Min(1, X / svTouch.Width))
	mVal = 1 - Max(0, Min(1, Y / svTouch.Height))
	Update(False)
End Sub

Private Sub hue_Touch (Action As Int, X As Float, Y As Float)
	If mDisposed Or mEnabled = False Then Return
	If Action = 0 Then MUNative.SetDisallowIntercept(mBase, True)
	If Action = 3 Then Return
	mHue = Max(0, Min(359.9, X / hueTouch.Width * 360))
	Update(True)
End Sub

Private Sub swatch_Click
	If mDisposed Or mEnabled = False Then Return
	Dim v As B4XView = Sender
	Dim c As Int = v.Tag
	SetFromColor(c)
	ApplyTheme
	MUKit.Raise1(mCallback, mEventName, "_ColorChanged", getColor)
End Sub
#if B4J
Private Sub swatch_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then swatch_Click
End Sub
#end if

Private Sub hex_TextChanged (Old As String, New As String)
	If mSilent Or mDisposed Then Return
	Dim c As Int = ParseHex(New)
	If c = -1 Then Return
	SetFromColor(c)
	BuildSquare
	PlaceThumbs
	preview.SetColorAndBorder(getColor, 1dip, MUTheme.GetColor(MUTheme.BORDER), 18dip)
	BuildSwatches(hexInput.mBase.Top + 48dip + 10dip)
	MUKit.Raise1(mCallback, mEventName, "_ColorChanged", getColor)
End Sub

Private Sub hex_FocusChanged (HasFocus As Boolean)
	If HasFocus = False Then
		mSilent = True
		hexInput.Text = HexOf(getColor)
		mSilent = False
	End If
End Sub

'The color as an opaque ARGB number. Setting it does not raise ColorChanged.
Public Sub setColor (Value As Int)
	SetFromColor(Value)
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getColor As Int
	Return HsvToColor(mHue, mSat, mVal)
End Sub

'The color as "#RRGGBB".
Public Sub getHex As String
	Return HexOf(getColor)
End Sub

Public Sub setHex (Value As String)
	Dim c As Int = ParseHex(Value)
	If c <> -1 Then setColor(c)
End Sub

'Replaces the swatches with your own list of colors (ARGB numbers).
Public Sub SetSwatches (Values As List)
	swatches.Clear
	For Each c As Int In Values
		swatches.Add(c)
	Next
	If mBase.IsInitialized Then BuildSwatches(hexInput.mBase.Top + 48dip + 10dip)
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

'The word a screen reader says before the code of a swatch ("Color #DC2626"), to translate the control.
Public Sub SetSwatchText (Value As String)
	mSwatchText = Value
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If hexInput.IsInitialized Then hexInput.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
