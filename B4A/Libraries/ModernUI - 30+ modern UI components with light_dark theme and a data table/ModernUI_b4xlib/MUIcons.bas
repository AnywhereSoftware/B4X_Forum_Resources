B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'ModernUI icon set: simple outline icons on a 24 x 24 grid, drawn with round caps and joins in any color
'and size. The set is original (geometric shapes, no third-party artwork) and small on purpose; add your
'own with Register. Icons are rendered to bitmaps by Android's own Canvas and cached.
'
'A path is written with absolute commands separated by spaces:
'  M x y            move to              L x y        line to          H x / V y    horizontal / vertical line
'  C x1 y1 x2 y2 x y   cubic curve       Q x1 y1 x y  quadratic curve  Z            close the shape
'  O cx cy r        circle outline       R x y w h r  rounded rectangle outline
'  D cx cy r        filled dot
'Example: Register("minus", "M 5 12 L 19 12")
Sub Process_Globals
	Private xui As XUI
	Private icons, cache As Map
End Sub

Private Sub Add (Name As String, Data As String)
	icons.Put(Name, Data)
End Sub

Private Sub Ensure
	If icons.IsInitialized Then Return
	icons.Initialize
	cache.Initialize
	'Navigation and actions
	Add("chevron-down", "M 6 9 L 12 15 L 18 9")
	Add("chevron-up", "M 6 15 L 12 9 L 18 15")
	Add("chevron-left", "M 15 6 L 9 12 L 15 18")
	Add("chevron-right", "M 9 6 L 15 12 L 9 18")
	Add("chevrons-up-down", "M 8 9 L 12 5 L 16 9 M 8 15 L 12 19 L 16 15")
	Add("arrow-left", "M 19 12 L 5 12 M 11 6 L 5 12 L 11 18")
	Add("arrow-right", "M 5 12 L 19 12 M 13 6 L 19 12 L 13 18")
	Add("arrow-up", "M 12 19 L 12 5 M 6 11 L 12 5 L 18 11")
	Add("arrow-down", "M 12 5 L 12 19 M 6 13 L 12 19 L 18 13")
	Add("trending-up", "M 3 17 L 9 11 L 13 15 L 21 7 M 15 7 L 21 7 L 21 13")
	Add("trending-down", "M 3 7 L 9 13 L 13 9 L 21 17 M 15 17 L 21 17 L 21 11")
	Add("check", "M 5 12.5 L 10 17.5 L 19 7.5")
	Add("x", "M 6 6 L 18 18 M 18 6 L 6 18")
	Add("plus", "M 12 5 L 12 19 M 5 12 L 19 12")
	Add("minus", "M 5 12 L 19 12")
	Add("menu", "M 4 6 L 20 6 M 4 12 L 20 12 M 4 18 L 20 18")
	Add("more-horizontal", "D 5 12 1.4 D 12 12 1.4 D 19 12 1.4")
	Add("more-vertical", "D 12 5 1.4 D 12 12 1.4 D 12 19 1.4")
	Add("search", "O 11 11 6.5 M 16 16 L 21 21")
	Add("filter", "M 4 5 L 20 5 L 14 12.5 L 14 19 L 10 17 L 10 12.5 Z")
	Add("sliders", "M 4 8 L 6.8 8 M 11.2 8 L 20 8 O 9 8 2.2 M 4 16 L 12.8 16 M 17.2 16 L 20 16 O 15 16 2.2")
	Add("settings", "M 4 8 L 6.8 8 M 11.2 8 L 20 8 O 9 8 2.2 M 4 16 L 12.8 16 M 17.2 16 L 20 16 O 15 16 2.2")
	Add("refresh", "M 20 12 C 20 7.6 16.4 4 12 4 C 9.3 4 6.9 5.3 5.5 7.5 M 5.5 3.5 L 5.5 7.5 L 9.5 7.5 M 4 12 C 4 16.4 7.6 20 12 20 C 14.7 20 17.1 18.7 18.5 16.5 M 18.5 20.5 L 18.5 16.5 L 14.5 16.5")
	Add("download", "M 12 4 L 12 15 M 7 10.5 L 12 15.5 L 17 10.5 M 4 20 L 20 20")
	Add("upload", "M 12 16 L 12 5 M 7 9.5 L 12 4.5 L 17 9.5 M 4 20 L 20 20")
	Add("send", "M 21 3 L 3 10.5 L 10.5 13.5 L 13.5 21 Z M 10.5 13.5 L 21 3")
	Add("copy", "R 9 9 11 11 2 M 15 6 L 15 5 C 15 3.9 14.1 3 13 3 L 5 3 C 3.9 3 3 3.9 3 5 L 3 13 C 3 14.1 3.9 15 5 15 L 6 15")
	Add("trash", "M 4 7 L 20 7 M 9 7 L 9 4 L 15 4 L 15 7 M 6.5 7 L 7.5 20 L 16.5 20 L 17.5 7 M 10 11 L 10 16 M 14 11 L 14 16")
	Add("pencil", "M 4 20 L 5 15.5 L 16 4.5 L 19.5 8 L 8.5 19 Z M 14 6.5 L 17.5 10")
	Add("log-out", "M 9 4 L 5 4 C 4.4 4 4 4.4 4 5 L 4 19 C 4 19.6 4.4 20 5 20 L 9 20 M 15 8 L 20 12 L 15 16 M 20 12 L 9 12")
	Add("external-link", "M 14 4 L 20 4 L 20 10 M 20 4 L 11 13 M 18 14 L 18 19 C 18 19.6 17.6 20 17 20 L 5 20 C 4.4 20 4 19.6 4 19 L 4 7 C 4 6.4 4.4 6 5 6 L 10 6")
	Add("link", "M 10 14 C 11.5 15.6 14 15.6 15.5 14 L 19 10.5 C 20.5 9 20.5 6.5 19 5 C 17.5 3.5 15 3.5 13.5 5 L 12.5 6 M 14 10 C 12.5 8.4 10 8.4 8.5 10 L 5 13.5 C 3.5 15 3.5 17.5 5 19 C 6.5 20.5 9 20.5 10.5 19 L 11.5 18")
	Add("share", "O 6 12 2.5 O 18 6 2.5 O 18 18 2.5 M 8.2 10.8 L 15.8 7.2 M 8.2 13.2 L 15.8 16.8")
	'Status
	Add("info", "O 12 12 9 M 12 11 L 12 16.5 D 12 7.8 1.1")
	Add("alert-circle", "O 12 12 9 M 12 7.5 L 12 12.5 D 12 16.2 1.1")
	Add("alert-triangle", "M 12 3.5 L 22 20.5 L 2 20.5 Z M 12 10 L 12 14.5 D 12 17.5 1.1")
	Add("check-circle", "O 12 12 9 M 8 12.5 L 11 15.5 L 16.5 9")
	Add("x-circle", "O 12 12 9 M 9 9 L 15 15 M 15 9 L 9 15")
	Add("help-circle", "O 12 12 9 M 9.5 9.5 C 9.5 7 14.5 7 14.5 9.5 C 14.5 11.5 12 11.5 12 13.8 D 12 16.8 1.1")
	'Things
	Add("calendar", "R 4 5 16 16 2 M 4 10 L 20 10 M 8 3 L 8 7 M 16 3 L 16 7")
	Add("clock", "O 12 12 9 M 12 7 L 12 12 L 15.5 14")
	Add("user", "O 12 8 4 M 4.5 21 C 4.5 16.5 8 14.5 12 14.5 C 16 14.5 19.5 16.5 19.5 21")
	Add("users", "O 9 8 3.5 M 2.5 20 C 2.5 16.5 5.5 14.5 9 14.5 C 12.5 14.5 15.5 16.5 15.5 20 M 16 4.8 C 18 5.3 19 6.7 19 8.3 C 19 9.9 18 11.3 16 11.8 M 18.5 14.8 C 20.5 15.5 21.5 17.5 21.5 20")
	Add("home", "M 3 11 L 12 3 L 21 11 M 5.5 9.5 L 5.5 20.5 L 18.5 20.5 L 18.5 9.5 M 10 20.5 L 10 14 L 14 14 L 14 20.5")
	Add("bell", "M 6 17 L 6 11 C 6 7.7 8.7 5 12 5 C 15.3 5 18 7.7 18 11 L 18 17 M 4 17 L 20 17 M 12 5 L 12 3 M 10 20 C 10.6 21.2 13.4 21.2 14 20")
	Add("mail", "R 3 5 18 14 2 M 3.5 7 L 12 13.5 L 20.5 7")
	Add("heart", "M 12 20.5 C 6 16 3 12.5 3 9 C 3 6.5 5 4.5 7.5 4.5 C 9.3 4.5 11 5.5 12 7 C 13 5.5 14.7 4.5 16.5 4.5 C 19 4.5 21 6.5 21 9 C 21 12.5 18 16 12 20.5 Z")
	Add("star", "M 12 3.5 L 14.8 9.2 L 21 10.1 L 16.5 14.5 L 17.6 20.7 L 12 17.8 L 6.4 20.7 L 7.5 14.5 L 3 10.1 L 9.2 9.2 Z")
	Add("eye", "M 2.5 12 C 5 7.5 8.5 5.5 12 5.5 C 15.5 5.5 19 7.5 21.5 12 C 19 16.5 15.5 18.5 12 18.5 C 8.5 18.5 5 16.5 2.5 12 Z O 12 12 3")
	Add("eye-off", "M 2.5 12 C 5 7.5 8.5 5.5 12 5.5 C 15.5 5.5 19 7.5 21.5 12 C 19 16.5 15.5 18.5 12 18.5 C 8.5 18.5 5 16.5 2.5 12 Z O 12 12 3 M 4 4 L 20 20")
	Add("lock", "R 5 11 14 10 2 M 8 11 L 8 8 C 8 5.8 9.8 4 12 4 C 14.2 4 16 5.8 16 8 L 16 11")
	Add("map-pin", "M 12 21 C 12 21 5 14.5 5 9.5 C 5 5.6 8.1 3 12 3 C 15.9 3 19 5.6 19 9.5 C 19 14.5 12 21 12 21 Z O 12 9.5 2.5")
	Add("image", "R 3 4 18 16 2 O 8.5 9.5 1.8 M 4 18 L 9 13.5 L 13 17 L 16 14 L 20 18")
	Add("file", "M 14 3 L 6 3 C 5.4 3 5 3.4 5 4 L 5 20 C 5 20.6 5.4 21 6 21 L 18 21 C 18.6 21 19 20.6 19 20 L 19 8 Z M 14 3 L 14 8 L 19 8")
	Add("folder", "M 3 7 C 3 5.9 3.9 5 5 5 L 9 5 L 11 7.5 L 19 7.5 C 20.1 7.5 21 8.4 21 9.5 L 21 18 C 21 19.1 20.1 20 19 20 L 5 20 C 3.9 20 3 19.1 3 18 Z")
	Add("camera", "R 3 7 18 13 2 O 12 13.5 3.5 M 8.5 7 L 9.5 4.5 L 14.5 4.5 L 15.5 7")
	Add("bookmark", "M 6 4 C 6 3.4 6.4 3 7 3 L 17 3 C 17.6 3 18 3.4 18 4 L 18 21 L 12 17 L 6 21 Z")
	Add("bar-chart", "M 5 20 L 5 12 M 12 20 L 12 5 M 19 20 L 19 9")
	Add("list", "M 9 6 L 20 6 M 9 12 L 20 12 M 9 18 L 20 18 D 4.5 6 1.2 D 4.5 12 1.2 D 4.5 18 1.2")
	Add("grid", "R 4 4 6.5 6.5 1.5 R 13.5 4 6.5 6.5 1.5 R 4 13.5 6.5 6.5 1.5 R 13.5 13.5 6.5 6.5 1.5")
	Add("sun", "O 12 12 4 M 12 2.5 L 12 5 M 12 19 L 12 21.5 M 2.5 12 L 5 12 M 19 12 L 21.5 12 M 5.3 5.3 L 7.1 7.1 M 16.9 16.9 L 18.7 18.7 M 5.3 18.7 L 7.1 16.9 M 16.9 7.1 L 18.7 5.3")
	Add("moon", "M 20 14.5 C 19 14.9 17.8 15.2 16.7 15.2 C 12.2 15.2 8.8 11.8 8.8 7.3 C 8.8 6.2 9 5.1 9.5 4 C 6 5.2 3.5 8.5 3.5 12.3 C 3.5 17.2 7.3 21 12.2 21 C 15.9 21 19 18.7 20 14.5 Z")
	Add("shopping-cart", "M 3 4 L 5.5 4 L 7.5 15 L 18 15 L 20 7 L 6 7 O 9 19.5 1.3 O 17 19.5 1.3")
	Add("globe", "O 12 12 9 M 3 12 L 21 12 M 12 3 C 15 6 15 18 12 21 C 9 18 9 6 12 3")
	Add("circle", "O 12 12 9")
End Sub

'Adds an icon or replaces one. See the top of this module for the path format.
Public Sub Register (Name As String, PathData As String)
	Ensure
	icons.Put(Name.ToLowerCase, PathData)
	cache.Clear
End Sub

Public Sub Has (Name As String) As Boolean
	Ensure
	Return icons.ContainsKey(Name.ToLowerCase)
End Sub

'Names of every icon, in the order they were added.
Public Sub Names As List
	Ensure
	Dim result As List
	result.Initialize
	For Each key As String In icons.Keys
		result.Add(key)
	Next
	Return result
End Sub

'Draws the icon into a square bitmap of SizePx pixels. StrokeWidth is in grid units (2 on the 24 grid).
'Unknown names log a warning and draw an alert icon.
Public Sub Render (Name As String, SizePx As Int, Color As Int, StrokeWidth As Float) As B4XBitmap
	Ensure
	Dim px As Int = Max(8, SizePx)
	Dim key As String = Name.ToLowerCase & "|" & px & "|" & Color & "|" & StrokeWidth
	If cache.ContainsKey(key) Then Return cache.Get(key)
	Dim data As String = icons.GetDefault(Name.ToLowerCase, "")
	If data = "" Then
		Log("MUIcons: unknown icon '" & Name & "'.")
		data = icons.Get("alert-circle")
	End If
	Dim result As B4XBitmap
	Try
		result = Draw(data, px, Color, StrokeWidth)
	Catch
		Log("MUIcons.Render: " & LastException.Message)
	End Try
	If result.IsInitialized Then
		If cache.Size > 300 Then cache.Clear
		cache.Put(key, result)
	End If
	Return result
End Sub

Private Sub Draw (Data As String, Px As Int, Color As Int, StrokeWidth As Float) As B4XBitmap
#if B4A
	Dim bitmapClass As JavaObject
	bitmapClass.InitializeStatic("android.graphics.Bitmap")
	Dim config As JavaObject
	config.InitializeStatic("android.graphics.Bitmap$Config")
	Dim jbmp As JavaObject = bitmapClass.RunMethod("createBitmap", Array(Px, Px, config.GetField("ARGB_8888")))
	Dim canvas As JavaObject
	canvas.InitializeNewInstance("android.graphics.Canvas", Array(jbmp))
	Dim scale As Float = Px / 24
	canvas.RunMethod("scale", Array(scale, scale))

	Dim styles, caps, joins, directions As JavaObject
	styles.InitializeStatic("android.graphics.Paint$Style")
	caps.InitializeStatic("android.graphics.Paint$Cap")
	joins.InitializeStatic("android.graphics.Paint$Join")
	directions.InitializeStatic("android.graphics.Path$Direction")
	Dim strokePaint, fillPaint As JavaObject
	strokePaint.InitializeNewInstance("android.graphics.Paint", Array(1))
	strokePaint.RunMethod("setColor", Array(Color))
	strokePaint.RunMethod("setStyle", Array(styles.GetField("STROKE")))
	strokePaint.RunMethod("setStrokeCap", Array(caps.GetField("ROUND")))
	strokePaint.RunMethod("setStrokeJoin", Array(joins.GetField("ROUND")))
	Dim width As Float = StrokeWidth
	strokePaint.RunMethod("setStrokeWidth", Array(width))
	fillPaint.InitializeNewInstance("android.graphics.Paint", Array(1))
	fillPaint.RunMethod("setColor", Array(Color))
	fillPaint.RunMethod("setStyle", Array(styles.GetField("FILL")))

	Dim path As JavaObject
	path.InitializeNewInstance("android.graphics.Path", Null)
	Dim t() As String = Regex.Split("\s+", Data.Trim)
	Dim i As Int = 0
	Dim cx, cy As Float
	Do While i < t.Length
		Select t(i)
			Case "M"
				cx = Num(t(i + 1))
				cy = Num(t(i + 2))
				path.RunMethod("moveTo", Array(cx, cy))
				i = i + 3
			Case "L"
				cx = Num(t(i + 1))
				cy = Num(t(i + 2))
				path.RunMethod("lineTo", Array(cx, cy))
				i = i + 3
			Case "H"
				cx = Num(t(i + 1))
				path.RunMethod("lineTo", Array(cx, cy))
				i = i + 2
			Case "V"
				cy = Num(t(i + 1))
				path.RunMethod("lineTo", Array(cx, cy))
				i = i + 2
			Case "C"
				path.RunMethod("cubicTo", Array(Num(t(i + 1)), Num(t(i + 2)), Num(t(i + 3)), Num(t(i + 4)), Num(t(i + 5)), Num(t(i + 6))))
				cx = Num(t(i + 5))
				cy = Num(t(i + 6))
				i = i + 7
			Case "Q"
				path.RunMethod("quadTo", Array(Num(t(i + 1)), Num(t(i + 2)), Num(t(i + 3)), Num(t(i + 4))))
				cx = Num(t(i + 3))
				cy = Num(t(i + 4))
				i = i + 5
			Case "Z"
				path.RunMethod("close", Null)
				i = i + 1
			Case "O"
				path.RunMethod("addCircle", Array(Num(t(i + 1)), Num(t(i + 2)), Num(t(i + 3)), directions.GetField("CW")))
				i = i + 4
			Case "R"
				Dim x As Float = Num(t(i + 1))
				Dim y As Float = Num(t(i + 2))
				Dim rect As JavaObject
				rect.InitializeNewInstance("android.graphics.RectF", Array(x, y, x + Num(t(i + 3)), y + Num(t(i + 4))))
				path.RunMethod("addRoundRect", Array(rect, Num(t(i + 5)), Num(t(i + 5)), directions.GetField("CW")))
				i = i + 6
			Case "D"
				canvas.RunMethod("drawCircle", Array(Num(t(i + 1)), Num(t(i + 2)), Num(t(i + 3)), fillPaint))
				i = i + 4
			Case Else
				Log("MUIcons: unknown command '" & t(i) & "'.")
				Exit
		End Select
	Loop
	canvas.RunMethod("drawPath", Array(path, strokePaint))
	Dim bmp As Bitmap = jbmp
	Return bmp
#else if B4J
	Dim canvasNode As JavaObject
	Dim size As Double = Px
	canvasNode.InitializeNewInstance("javafx.scene.canvas.Canvas", Array(size, size))
	Dim gc As JavaObject = canvasNode.RunMethod("getGraphicsContext2D", Null)
	Dim scale As Double = Px / 24
	gc.RunMethod("scale", Array(scale, scale))
	Dim colorClass, caps, joins As JavaObject
	colorClass.InitializeStatic("javafx.scene.paint.Color")
	caps.InitializeStatic("javafx.scene.shape.StrokeLineCap")
	joins.InitializeStatic("javafx.scene.shape.StrokeLineJoin")
	Dim r As Int = Bit.And(Bit.ShiftRight(Color, 16), 255)
	Dim g As Int = Bit.And(Bit.ShiftRight(Color, 8), 255)
	Dim b As Int = Bit.And(Color, 255)
	Dim a As Double = Bit.And(Bit.ShiftRight(Color, 24), 255) / 255
	Dim paint As JavaObject = colorClass.RunMethod("rgb", Array(r, g, b, a))
	gc.RunMethod("setStroke", Array(paint))
	gc.RunMethod("setFill", Array(paint))
	gc.RunMethod("setLineCap", Array(caps.GetField("ROUND")))
	gc.RunMethod("setLineJoin", Array(joins.GetField("ROUND")))
	Dim lineWidth As Double = StrokeWidth
	gc.RunMethod("setLineWidth", Array(lineWidth))
	gc.RunMethod("beginPath", Null)
	Dim t() As String = Regex.Split("\s+", Data.Trim)
	Dim i As Int = 0
	Dim cx, cy As Double
	Do While i < t.Length
		Select t(i)
			Case "M"
				cx = Num(t(i + 1))
				cy = Num(t(i + 2))
				gc.RunMethod("moveTo", Array(cx, cy))
				i = i + 3
			Case "L"
				cx = Num(t(i + 1))
				cy = Num(t(i + 2))
				gc.RunMethod("lineTo", Array(cx, cy))
				i = i + 3
			Case "H"
				cx = Num(t(i + 1))
				gc.RunMethod("lineTo", Array(cx, cy))
				i = i + 2
			Case "V"
				cy = Num(t(i + 1))
				gc.RunMethod("lineTo", Array(cx, cy))
				i = i + 2
			Case "C"
				Dim c1x As Double = Num(t(i + 1))
				Dim c1y As Double = Num(t(i + 2))
				Dim c2x As Double = Num(t(i + 3))
				Dim c2y As Double = Num(t(i + 4))
				cx = Num(t(i + 5))
				cy = Num(t(i + 6))
				gc.RunMethod("bezierCurveTo", Array(c1x, c1y, c2x, c2y, cx, cy))
				i = i + 7
			Case "Q"
				Dim qx As Double = Num(t(i + 1))
				Dim qy As Double = Num(t(i + 2))
				cx = Num(t(i + 3))
				cy = Num(t(i + 4))
				gc.RunMethod("quadraticCurveTo", Array(qx, qy, cx, cy))
				i = i + 5
			Case "Z"
				gc.RunMethod("closePath", Null)
				i = i + 1
			Case "O"
				Dim ox As Double = Num(t(i + 1))
				Dim oy As Double = Num(t(i + 2))
				Dim orad As Double = Num(t(i + 3))
				Dim ostart As Double = ox + orad
				Dim full As Double = 360
				gc.RunMethod("moveTo", Array(ostart, oy))
				gc.RunMethod("arc", Array(ox, oy, orad, orad, 0.0, full))
				i = i + 4
			Case "R"
				Dim x As Double = Num(t(i + 1))
				Dim y As Double = Num(t(i + 2))
				Dim w As Double = Num(t(i + 3))
				Dim h As Double = Num(t(i + 4))
				Dim rr As Double = Num(t(i + 5))
				Dim x2 As Double = x + w
				Dim y2 As Double = y + h
				gc.RunMethod("moveTo", Array(x + rr, y))
				gc.RunMethod("lineTo", Array(x2 - rr, y))
				gc.RunMethod("arcTo", Array(x2, y, x2, y + rr, rr))
				gc.RunMethod("lineTo", Array(x2, y2 - rr))
				gc.RunMethod("arcTo", Array(x2, y2, x2 - rr, y2, rr))
				gc.RunMethod("lineTo", Array(x + rr, y2))
				gc.RunMethod("arcTo", Array(x, y2, x, y2 - rr, rr))
				gc.RunMethod("lineTo", Array(x, y + rr))
				gc.RunMethod("arcTo", Array(x, y, x + rr, y, rr))
				gc.RunMethod("closePath", Null)
				i = i + 6
			Case "D"
				Dim dx As Double = Num(t(i + 1))
				Dim dy As Double = Num(t(i + 2))
				Dim dr As Double = Num(t(i + 3))
				Dim diameter As Double = dr * 2
				Dim dLeft As Double = dx - dr
				Dim dTop As Double = dy - dr
				gc.RunMethod("fillOval", Array(dLeft, dTop, diameter, diameter))
				i = i + 4
			Case Else
				Log("MUIcons: unknown command '" & t(i) & "'.")
				Exit
		End Select
	Loop
	gc.RunMethod("stroke", Null)
	Dim params As JavaObject
	params.InitializeNewInstance("javafx.scene.SnapshotParameters", Null)
	params.RunMethod("setFill", Array(colorClass.GetField("TRANSPARENT")))
	Dim snap As JavaObject = canvasNode.RunMethod("snapshot", Array(params, Null))
	Dim img As Image = snap
	Return img
#end if
End Sub

Private Sub Num (Value As String) As Float
	Dim f As Float = Value
	Return f
End Sub
