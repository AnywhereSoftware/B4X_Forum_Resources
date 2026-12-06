B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Internal drawing surface of the ModernUI charts (not a public component): a native Android Bitmap and Canvas
'(a JavaFX Canvas on B4J) driven through JavaObject, so charts get anti-aliased strokes with round caps, dashed lines, vertical gradients,
'clipping and arcs, which B4XCanvas does not offer. Every call takes pixels. One instance per chart; draw a frame,
'then read Bitmap and put it in an ImageView (the same Bitmap object is reused, so a frame costs no allocation).
Sub Class_Globals
#if B4A
	Private nativeCanvas, jbmp, scratchPath, scratchRect As JavaObject
	Private strokePaint, fillPaint, textPaint As JavaObject
	Private styles, caps, joins, aligns, tiles, directions As JavaObject
	Private faceRegular, faceMedium, faceMono As JavaObject
#else if B4J
	Private canvasNode, gc, colorClass, fontClass, capRound, capButt, weightNormal, weightMedium As JavaObject
	Private alignLeft, alignCenter, alignRight, snapParams As JavaObject
	Private colorCache As Map
	Private fontKey As String = ""
	Private fontObj As JavaObject
	Private gradientKey As String = ""
	Private gradientObj As JavaObject
#end if
	Private mWidth, mHeight As Int
	Private mReady As Boolean
	Private mBitmap As B4XBitmap
	Private lastSize As Float = -1
	Private lastWeight As Int = -1
	Private lastAlign As String = ""
	Private strokeColor, fillColor As Int
	Private strokeColorSet, fillColorSet As Boolean
	Private strokeWidth As Float = -1
	Private dashes As Map
	Private lastDash As String = ""
	Private shaderKey As String = ""
	Private shaderObj As JavaObject
End Sub

Public Sub Initialize (WidthPx As Int, HeightPx As Int)
	mWidth = Max(1, WidthPx)
	mHeight = Max(1, HeightPx)
#if B4A
	Try
		Dim bitmapClass, config As JavaObject
		bitmapClass.InitializeStatic("android.graphics.Bitmap")
		config.InitializeStatic("android.graphics.Bitmap$Config")
		jbmp = bitmapClass.RunMethod("createBitmap", Array(mWidth, mHeight, config.GetField("ARGB_8888")))
		nativeCanvas.InitializeNewInstance("android.graphics.Canvas", Array(jbmp))
		styles.InitializeStatic("android.graphics.Paint$Style")
		caps.InitializeStatic("android.graphics.Paint$Cap")
		joins.InitializeStatic("android.graphics.Paint$Join")
		aligns.InitializeStatic("android.graphics.Paint$Align")
		tiles.InitializeStatic("android.graphics.Shader$TileMode")
		directions.InitializeStatic("android.graphics.Path$Direction")
		strokePaint.InitializeNewInstance("android.graphics.Paint", Array(1))
		strokePaint.RunMethod("setStyle", Array(styles.GetField("STROKE")))
		strokePaint.RunMethod("setStrokeCap", Array(caps.GetField("ROUND")))
		strokePaint.RunMethod("setStrokeJoin", Array(joins.GetField("ROUND")))
		fillPaint.InitializeNewInstance("android.graphics.Paint", Array(1))
		fillPaint.RunMethod("setStyle", Array(styles.GetField("FILL")))
		textPaint.InitializeNewInstance("android.graphics.Paint", Array(1))
		textPaint.RunMethod("setStyle", Array(styles.GetField("FILL")))
		scratchPath.InitializeNewInstance("android.graphics.Path", Null)
		Dim zero As Float = 0
		scratchRect.InitializeNewInstance("android.graphics.RectF", Array(zero, zero, zero, zero))
		Dim tf As JavaObject
		tf.InitializeStatic("android.graphics.Typeface")
		faceRegular = tf.RunMethod("create", Array("sans-serif", 0))
		faceMedium = tf.RunMethod("create", Array("sans-serif-medium", 0))
		faceMono = tf.RunMethod("create", Array("monospace", 0))
		dashes.Initialize
		mBitmap = jbmp
		mReady = True
	Catch
		Log("MUCanvas.Initialize: " & LastException.Message)
		mReady = False
	End Try
#else if B4J
	Try
		Dim w As Double = mWidth
		Dim h As Double = mHeight
		canvasNode.InitializeNewInstance("javafx.scene.canvas.Canvas", Array(w, h))
		gc = canvasNode.RunMethod("getGraphicsContext2D", Null)
		colorClass.InitializeStatic("javafx.scene.paint.Color")
		fontClass.InitializeStatic("javafx.scene.text.Font")
		Dim caps, weights, aligns As JavaObject
		caps.InitializeStatic("javafx.scene.shape.StrokeLineCap")
		capRound = caps.GetField("ROUND")
		capButt = caps.GetField("BUTT")
		weights.InitializeStatic("javafx.scene.text.FontWeight")
		weightNormal = weights.GetField("NORMAL")
		weightMedium = weights.GetField("MEDIUM")
		aligns.InitializeStatic("javafx.scene.text.TextAlignment")
		alignLeft = aligns.GetField("LEFT")
		alignCenter = aligns.GetField("CENTER")
		alignRight = aligns.GetField("RIGHT")
		Dim joins, baselines As JavaObject
		joins.InitializeStatic("javafx.scene.shape.StrokeLineJoin")
		gc.RunMethod("setLineCap", Array(capRound))
		gc.RunMethod("setLineJoin", Array(joins.GetField("ROUND")))
		baselines.InitializeStatic("javafx.geometry.VPos")
		gc.RunMethod("setTextBaseline", Array(baselines.GetField("BASELINE")))
		snapParams.InitializeNewInstance("javafx.scene.SnapshotParameters", Null)
		snapParams.RunMethod("setFill", Array(colorClass.GetField("TRANSPARENT")))
		colorCache.Initialize
		dashes.Initialize
		mReady = True
	Catch
		Log("MUCanvas.Initialize: " & LastException.Message)
		mReady = False
	End Try
#end if
End Sub

Public Sub getIsReady As Boolean
	Return mReady
End Sub

Public Sub getWidth As Int
	Return mWidth
End Sub

Public Sub getHeight As Int
	Return mHeight
End Sub

'The bitmap that the drawing calls paint on. It is always the same object.
Public Sub getBitmap As B4XBitmap
#if B4A
	Return mBitmap
#else if B4J
	If mReady = False Then Return Null
	Dim snap As JavaObject = canvasNode.RunMethod("snapshot", Array(snapParams, Null))
	Dim img As Image = snap
	Return img
#end if
End Sub

'Shows what was drawn since the last call in Target (an ImageView). Android paints the same bitmap object in place, so
'it only asks the view to draw again; JavaFX hands out a snapshot, so the view gets the new picture.
Public Sub Present (Target As B4XView)
	If mReady = False Then Return
#if B4A
	Dim jo As JavaObject = Target
	jo.RunMethod("invalidate", Null)
#else if B4J
	Target.SetBitmap(getBitmap)
#end if
End Sub

Public Sub Clear
	If mReady = False Then Return
#if B4A
	jbmp.RunMethod("eraseColor", Array(0))
#else if B4J
	Dim w As Double = mWidth
	Dim h As Double = mHeight
	Dim zero As Double = 0
	gc.RunMethod("clearRect", Array(zero, zero, w, h))
#end if
End Sub

Public Sub Save
#if B4A
	If mReady Then nativeCanvas.RunMethod("save", Null)
#else if B4J
	If mReady Then gc.RunMethod("save", Null)
#end if
End Sub

Public Sub Restore
#if B4A
	If mReady Then nativeCanvas.RunMethod("restore", Null)
#else if B4J
	If mReady = False Then Return
	gc.RunMethod("restore", Null)
	'In JavaFX the saved state holds the paint, line width, dashes, font and alignment too: forget what was cached.
	strokeColorSet = False
	fillColorSet = False
	strokeWidth = -1
	lastDash = ""
	fontKey = ""
	lastAlign = ""
#end if
End Sub

Public Sub ClipRect (L As Float, T As Float, R As Float, B As Float)
	If mReady = False Then Return
#if B4A
	nativeCanvas.RunMethod("clipRect", Array(L, T, R, B))
#else if B4J
	'It replaces the current path, so call it before building a path.
	Dim x As Double = L
	Dim y As Double = T
	Dim w As Double = R - L
	Dim h As Double = B - T
	gc.RunMethod("beginPath", Null)
	gc.RunMethod("rect", Array(x, y, w, h))
	gc.RunMethod("clip", Null)
	gc.RunMethod("beginPath", Null)
#end if
End Sub

'-------------------------------------------------------------------------------------------------
' Paint state
'-------------------------------------------------------------------------------------------------

'Every call into the platform goes through reflection and costs real time, so the paints only get what changed.
Private Sub ApplyStroke (Value As Int, WidthPx As Float)
#if B4A
	If strokeColorSet = False Or Value <> strokeColor Then
		strokePaint.RunMethod("setColor", Array(Value))
		strokeColor = Value
		strokeColorSet = True
	End If
	If WidthPx <> strokeWidth Then
		strokePaint.RunMethod("setStrokeWidth", Array(WidthPx))
		strokeWidth = WidthPx
	End If
#else if B4J
	If strokeColorSet = False Or Value <> strokeColor Then
		gc.RunMethod("setStroke", Array(ColorObj(Value)))
		strokeColor = Value
		strokeColorSet = True
	End If
	If WidthPx <> strokeWidth Then
		Dim w As Double = WidthPx
		gc.RunMethod("setLineWidth", Array(w))
		strokeWidth = WidthPx
	End If
#end if
End Sub

Private Sub ApplyFill (Value As Int)
#if B4A
	If fillColorSet = False Or Value <> fillColor Then
		fillPaint.RunMethod("setColor", Array(Value))
		fillColor = Value
		fillColorSet = True
	End If
#else if B4J
	If fillColorSet = False Or Value <> fillColor Then
		gc.RunMethod("setFill", Array(ColorObj(Value)))
		fillColor = Value
		fillColorSet = True
	End If
#end if
End Sub

'Dashes for the next strokes. On and Off in pixels; 0 clears them.
Public Sub SetDash (OnPx As Float, OffPx As Float)
#if B4A
	If mReady = False Then Return
	Dim key As String = ""
	If OnPx > 0 Then key = OnPx & "|" & OffPx
	If key = lastDash Then Return
	lastDash = key
	If OnPx <= 0 Then
		strokePaint.RunMethod("setPathEffect", Array(Null))
		Return
	End If
	If dashes.ContainsKey(key) = False Then
		Dim effect As JavaObject
		Dim intervals() As Float = Array As Float(OnPx, OffPx)
		Dim phase As Float = 0
		effect.InitializeNewInstance("android.graphics.DashPathEffect", Array(intervals, phase))
		dashes.Put(key, effect)
	End If
	strokePaint.RunMethod("setPathEffect", Array(dashes.Get(key)))
#else if B4J
	If mReady = False Then Return
	Dim key As String = ""
	If OnPx > 0 Then key = OnPx & "|" & OffPx
	If key = lastDash Then Return
	lastDash = key
	If OnPx <= 0 Then
		Dim none(0) As Double
		gc.RunMethod("setLineDashes", Array(none))
		Return
	End If
	Dim pattern() As Double = Array As Double(OnPx, OffPx)
	gc.RunMethod("setLineDashes", Array(pattern))
#end if
End Sub

'-------------------------------------------------------------------------------------------------
' Shapes
'-------------------------------------------------------------------------------------------------

Public Sub Line (X1 As Float, Y1 As Float, X2 As Float, Y2 As Float, Value As Int, WidthPx As Float)
#if B4A
	If mReady = False Then Return
	ApplyStroke(Value, WidthPx)
	nativeCanvas.RunMethod("drawLine", Array(X1, Y1, X2, Y2, strokePaint))
#else if B4J
	If mReady = False Then Return
	ApplyStroke(Value, WidthPx)
	gc.RunMethod("strokeLine", Array(D(X1), D(Y1), D(X2), D(Y2)))
#end if
End Sub

Public Sub Circle (Cx As Float, Cy As Float, Radius As Float, Value As Int)
#if B4A
	If mReady = False Then Return
	ApplyFill(Value)
	nativeCanvas.RunMethod("drawCircle", Array(Cx, Cy, Radius, fillPaint))
#else if B4J
	If mReady = False Then Return
	ApplyFill(Value)
	gc.RunMethod("fillOval", Array(D(Cx - Radius), D(Cy - Radius), D(Radius * 2), D(Radius * 2)))
#end if
End Sub

Public Sub CircleStroke (Cx As Float, Cy As Float, Radius As Float, Value As Int, WidthPx As Float)
#if B4A
	If mReady = False Then Return
	ApplyStroke(Value, WidthPx)
	nativeCanvas.RunMethod("drawCircle", Array(Cx, Cy, Radius, strokePaint))
#else if B4J
	If mReady = False Then Return
	ApplyStroke(Value, WidthPx)
	gc.RunMethod("strokeOval", Array(D(Cx - Radius), D(Cy - Radius), D(Radius * 2), D(Radius * 2)))
#end if
End Sub

'A rectangle with its own radius on every corner (top left, top right, bottom right, bottom left).
Public Sub RoundRect (L As Float, T As Float, R As Float, B As Float, Tl As Float, Tr As Float, Br As Float, Bl As Float, Value As Int)
#if B4A
	If mReady = False Then Return
	If R <= L Or B <= T Then Return
	ApplyFill(Value)
	Dim half As Float = Min(R - L, B - T) / 2
	Dim a As Float = Min(Tl, half)
	Dim b2 As Float = Min(Tr, half)
	Dim c As Float = Min(Br, half)
	Dim d As Float = Min(Bl, half)
	Dim radii() As Float = Array As Float(a, a, b2, b2, c, c, d, d)
	scratchRect.RunMethod("set", Array(L, T, R, B))
	scratchPath.RunMethod("reset", Null)
	scratchPath.RunMethod("addRoundRect", Array(scratchRect, radii, directions.GetField("CW")))
	nativeCanvas.RunMethod("drawPath", Array(scratchPath, fillPaint))
#else if B4J
	If mReady = False Then Return
	If R <= L Or B <= T Then Return
	ApplyFill(Value)
	RoundRectPath(L, T, R, B, Tl, Tr, Br, Bl)
	gc.RunMethod("fill", Null)
#end if
End Sub

'A rounded rectangle filled with a vertical gradient (ColorTop at T, ColorBottom at B).
Public Sub RoundRectGradient (L As Float, T As Float, R As Float, B As Float, Tl As Float, Tr As Float, Br As Float, Bl As Float, ColorTop As Int, ColorBottom As Int)
#if B4A
	If mReady = False Then Return
	If R <= L Or B <= T Then Return
	Dim half As Float = Min(R - L, B - T) / 2
	Dim a As Float = Min(Tl, half)
	Dim b2 As Float = Min(Tr, half)
	Dim c As Float = Min(Br, half)
	Dim d As Float = Min(Bl, half)
	Dim radii() As Float = Array As Float(a, a, b2, b2, c, c, d, d)
	scratchRect.RunMethod("set", Array(L, T, R, B))
	scratchPath.RunMethod("reset", Null)
	scratchPath.RunMethod("addRoundRect", Array(scratchRect, radii, directions.GetField("CW")))
	PathFillGradient(T, B, ColorTop, ColorBottom, 1)
#else if B4J
	If mReady = False Then Return
	If R <= L Or B <= T Then Return
	RoundRectPath(L, T, R, B, Tl, Tr, Br, Bl)
	PathFillGradient(T, B, ColorTop, ColorBottom, 1)
#end if
End Sub

'-------------------------------------------------------------------------------------------------
' Paths (one current path)
'-------------------------------------------------------------------------------------------------

Public Sub PathReset
#if B4A
	If mReady Then scratchPath.RunMethod("reset", Null)
#else if B4J
	If mReady Then gc.RunMethod("beginPath", Null)
#end if
End Sub

Public Sub PathMove (X As Float, Y As Float)
#if B4A
	If mReady Then scratchPath.RunMethod("moveTo", Array(X, Y))
#else if B4J
	If mReady Then gc.RunMethod("moveTo", Array(D(X), D(Y)))
#end if
End Sub

Public Sub PathLine (X As Float, Y As Float)
#if B4A
	If mReady Then scratchPath.RunMethod("lineTo", Array(X, Y))
#else if B4J
	If mReady Then gc.RunMethod("lineTo", Array(D(X), D(Y)))
#end if
End Sub

Public Sub PathCubic (X1 As Float, Y1 As Float, X2 As Float, Y2 As Float, X3 As Float, Y3 As Float)
#if B4A
	If mReady Then scratchPath.RunMethod("cubicTo", Array(X1, Y1, X2, Y2, X3, Y3))
#else if B4J
	If mReady Then gc.RunMethod("bezierCurveTo", Array(D(X1), D(Y1), D(X2), D(Y2), D(X3), D(Y3)))
#end if
End Sub

Public Sub PathClose
#if B4A
	If mReady Then scratchPath.RunMethod("close", Null)
#else if B4J
	If mReady Then gc.RunMethod("closePath", Null)
#end if
End Sub

Public Sub PathStroke (Value As Int, WidthPx As Float)
#if B4A
	If mReady = False Then Return
	ApplyStroke(Value, WidthPx)
	nativeCanvas.RunMethod("drawPath", Array(scratchPath, strokePaint))
#else if B4J
	If mReady = False Then Return
	ApplyStroke(Value, WidthPx)
	gc.RunMethod("stroke", Null)
#end if
End Sub

Public Sub PathFill (Value As Int)
#if B4A
	If mReady = False Then Return
	ApplyFill(Value)
	nativeCanvas.RunMethod("drawPath", Array(scratchPath, fillPaint))
#else if B4J
	If mReady = False Then Return
	ApplyFill(Value)
	gc.RunMethod("fill", Null)
#end if
End Sub

'Fills the current path with a vertical gradient from ColorTop at Top to ColorBottom at Bottom.
'Alpha (0 to 1) fades the whole fill without building the gradient again: the gradient is kept while its
'numbers stay the same, so an animation that only changes Alpha costs two calls.
Public Sub PathFillGradient (Top As Float, Bottom As Float, ColorTop As Int, ColorBottom As Int, Alpha As Float)
#if B4A
	If mReady = False Then Return
	Dim key As String = Quant(Top) & "|" & Quant(Bottom) & "|" & ColorTop & "|" & ColorBottom
	If key <> shaderKey Then
		Dim zero As Float = 0
		shaderObj.InitializeNewInstance("android.graphics.LinearGradient", Array(zero, Top, zero, Bottom, ColorTop, ColorBottom, tiles.GetField("CLAMP")))
		shaderKey = key
	End If
	Dim a As Int = Max(0, Min(255, Round(Alpha * 255)))
	fillPaint.RunMethod("setShader", Array(shaderObj))
	fillPaint.RunMethod("setAlpha", Array(a))
	nativeCanvas.RunMethod("drawPath", Array(scratchPath, fillPaint))
	fillPaint.RunMethod("setShader", Array(Null))
	fillColorSet = False
#else if B4J
	If mReady = False Then Return
	Dim key As String = Quant(Top) & "|" & Quant(Bottom) & "|" & ColorTop & "|" & ColorBottom
	If key <> gradientKey Then
		Dim css As String = "linear-gradient(from 0px " & Top & "px to 0px " & Bottom & "px, " & CssColor(ColorTop) & ", " & CssColor(ColorBottom) & ")"
		Dim gradientClass As JavaObject
		gradientClass.InitializeStatic("javafx.scene.paint.LinearGradient")
		gradientObj = gradientClass.RunMethod("valueOf", Array(css))
		gradientKey = key
	End If
	Dim alphaD As Double = Max(0, Min(1, Alpha))
	gc.RunMethod("setFill", Array(gradientObj))
	gc.RunMethod("setGlobalAlpha", Array(alphaD))
	gc.RunMethod("fill", Null)
	gc.RunMethod("setGlobalAlpha", Array(1.0))
	fillColorSet = False
#end if
End Sub

'A ring segment (a pie slice when InnerRadius is 0). Angles are in degrees, 0 at 3 o'clock, growing clockwise.
Public Sub RingSegment (Cx As Float, Cy As Float, OuterRadius As Float, InnerRadius As Float, StartDeg As Float, SweepDeg As Float, Value As Int)
#if B4A
	If mReady = False Then Return
	If SweepDeg = 0 Then Return
	ApplyFill(Value)
	Dim outer As JavaObject
	outer.InitializeNewInstance("android.graphics.RectF", Array(Cx - OuterRadius, Cy - OuterRadius, Cx + OuterRadius, Cy + OuterRadius))
	scratchPath.RunMethod("reset", Null)
	If InnerRadius <= 0 Then
		scratchPath.RunMethod("moveTo", Array(Cx, Cy))
		scratchPath.RunMethod("arcTo", Array(outer, StartDeg, SweepDeg))
		scratchPath.RunMethod("close", Null)
	Else
		Dim inner As JavaObject
		inner.InitializeNewInstance("android.graphics.RectF", Array(Cx - InnerRadius, Cy - InnerRadius, Cx + InnerRadius, Cy + InnerRadius))
		Dim endDeg As Float = StartDeg + SweepDeg
		Dim back As Float = -SweepDeg
		scratchPath.RunMethod("arcTo", Array(outer, StartDeg, SweepDeg))
		scratchPath.RunMethod("arcTo", Array(inner, endDeg, back))
		scratchPath.RunMethod("close", Null)
	End If
	nativeCanvas.RunMethod("drawPath", Array(scratchPath, fillPaint))
#else if B4J
	If mReady = False Then Return
	If SweepDeg = 0 Then Return
	ApplyFill(Value)
	'JavaFX angles grow counter clockwise, so the signs are flipped.
	gc.RunMethod("beginPath", Null)
	If InnerRadius <= 0 Then
		gc.RunMethod("moveTo", Array(D(Cx), D(Cy)))
		gc.RunMethod("arc", Array(D(Cx), D(Cy), D(OuterRadius), D(OuterRadius), D(-StartDeg), D(-SweepDeg)))
	Else
		gc.RunMethod("arc", Array(D(Cx), D(Cy), D(OuterRadius), D(OuterRadius), D(-StartDeg), D(-SweepDeg)))
		gc.RunMethod("arc", Array(D(Cx), D(Cy), D(InnerRadius), D(InnerRadius), D(-(StartDeg + SweepDeg)), D(SweepDeg)))
	End If
	gc.RunMethod("closePath", Null)
	gc.RunMethod("fill", Null)
#end if
End Sub

'An arc drawn as a thick stroke, optionally with round ends (gauges and radial bars).
Public Sub ArcStroke (Cx As Float, Cy As Float, Radius As Float, StartDeg As Float, SweepDeg As Float, Value As Int, WidthPx As Float, RoundEnds As Boolean)
#if B4A
	If mReady = False Then Return
	If SweepDeg = 0 Then Return
	ApplyStroke(Value, WidthPx)
	If RoundEnds = False Then strokePaint.RunMethod("setStrokeCap", Array(caps.GetField("BUTT")))
	Dim oval As JavaObject
	oval.InitializeNewInstance("android.graphics.RectF", Array(Cx - Radius, Cy - Radius, Cx + Radius, Cy + Radius))
	Dim useCenter As Boolean = False
	nativeCanvas.RunMethod("drawArc", Array(oval, StartDeg, SweepDeg, useCenter, strokePaint))
	If RoundEnds = False Then strokePaint.RunMethod("setStrokeCap", Array(caps.GetField("ROUND")))
#else if B4J
	If mReady = False Then Return
	If SweepDeg = 0 Then Return
	ApplyStroke(Value, WidthPx)
	If RoundEnds = False Then gc.RunMethod("setLineCap", Array(capButt))
	Dim types As JavaObject
	types.InitializeStatic("javafx.scene.shape.ArcType")
	gc.RunMethod("strokeArc", Array(D(Cx - Radius), D(Cy - Radius), D(Radius * 2), D(Radius * 2), D(-StartDeg), D(-SweepDeg), types.GetField("OPEN")))
	If RoundEnds = False Then gc.RunMethod("setLineCap", Array(capRound))
#end if
End Sub

'-------------------------------------------------------------------------------------------------
' Text
'-------------------------------------------------------------------------------------------------

Private Sub ConfigureText (SizePx As Float, Weight As Int, Align As String)
#if B4A
	If SizePx <> lastSize Then
		textPaint.RunMethod("setTextSize", Array(SizePx))
		lastSize = SizePx
	End If
	If Weight <> lastWeight Then
		If Weight = 1 Then
			textPaint.RunMethod("setTypeface", Array(faceMono))
		Else If Weight >= 500 Then
			textPaint.RunMethod("setTypeface", Array(faceMedium))
		Else
			textPaint.RunMethod("setTypeface", Array(faceRegular))
		End If
		lastWeight = Weight
	End If
	If Align <> lastAlign Then
		Select Align
			Case "center"
				textPaint.RunMethod("setTextAlign", Array(aligns.GetField("CENTER")))
			Case "right"
				textPaint.RunMethod("setTextAlign", Array(aligns.GetField("RIGHT")))
			Case Else
				textPaint.RunMethod("setTextAlign", Array(aligns.GetField("LEFT")))
		End Select
		lastAlign = Align
	End If
#else if B4J
	Dim key As String = SizePx & "|" & Weight
	If key <> fontKey Then
		Dim family As String = "System"
		Dim weightEnum As JavaObject = weightNormal
		If Weight = 1 Then family = "Monospaced"
		If Weight >= 500 Then weightEnum = weightMedium
		Dim size As Double = SizePx
		fontObj = fontClass.RunMethod("font", Array(family, weightEnum, size))
		gc.RunMethod("setFont", Array(fontObj))
		fontKey = key
	End If
	If Align <> lastAlign Then
		Select Align
			Case "center"
				gc.RunMethod("setTextAlign", Array(alignCenter))
			Case "right"
				gc.RunMethod("setTextAlign", Array(alignRight))
			Case Else
				gc.RunMethod("setTextAlign", Array(alignLeft))
		End Select
		lastAlign = Align
	End If
#end if
End Sub

'Draws Value with its baseline at Y. Align is left, center or right (relative to X). Weight 400, 500 or 1 (monospace).
Public Sub DrawText (Value As String, X As Float, Y As Float, SizePx As Float, Weight As Int, Align As String, Tint As Int)
#if B4A
	If mReady = False Or Value.Length = 0 Then Return
	ConfigureText(SizePx, Weight, Align)
	textPaint.RunMethod("setColor", Array(Tint))
	nativeCanvas.RunMethod("drawText", Array(Value, X, Y, textPaint))
#else if B4J
	If mReady = False Or Value.Length = 0 Then Return
	ConfigureText(SizePx, Weight, Align)
	gc.RunMethod("setFill", Array(ColorObj(Tint)))
	fillColorSet = False
	gc.RunMethod("fillText", Array(Value, D(X), D(Y)))
#end if
End Sub

'Width of Value in pixels.
Public Sub TextWidth (Value As String, SizePx As Float, Weight As Int) As Float
#if B4A
	If mReady = False Or Value.Length = 0 Then Return 0
	ConfigureText(SizePx, Weight, "left")
	Dim w As Float = textPaint.RunMethod("measureText", Array(Value))
	Return w
#else if B4J
	If mReady = False Or Value.Length = 0 Then Return 0
	ConfigureText(SizePx, Weight, "left")
	Dim node As JavaObject
	node.InitializeNewInstance("javafx.scene.text.Text", Array(Value))
	node.RunMethod("setFont", Array(fontObj))
	Dim bounds As JavaObject = node.RunMethod("getLayoutBounds", Null)
	Dim w As Double = bounds.RunMethod("getWidth", Null)
	Return w
#end if
End Sub

Public Sub Release
#if B4A
	If mReady = False Then Return
	mReady = False
	Try
		jbmp.RunMethod("recycle", Null)
	Catch
		Log("MUCanvas.Release: " & LastException.Message)
	End Try
#else if B4J
	mReady = False
#end if
End Sub

Private Sub Quant (Value As Float) As Float
	Return Round(Value * 100) / 100
End Sub

#if B4J
'A number as a Double, which is what the JavaFX methods take.
Private Sub D (Value As Float) As Double
	Return Value
End Sub

'A JavaFX Color for an ARGB integer (cached: the same few colors repeat on every frame).
Private Sub ColorObj (Value As Int) As JavaObject
	If colorCache.ContainsKey(Value) Then Return colorCache.Get(Value)
	Dim r As Int = Bit.And(Bit.ShiftRight(Value, 16), 255)
	Dim g As Int = Bit.And(Bit.ShiftRight(Value, 8), 255)
	Dim b As Int = Bit.And(Value, 255)
	Dim a As Double = Bit.And(Bit.ShiftRight(Value, 24), 255) / 255
	Dim c As JavaObject = colorClass.RunMethod("rgb", Array(r, g, b, a))
	If colorCache.Size > 200 Then colorCache.Clear
	colorCache.Put(Value, c)
	Return c
End Sub

'Color as the CSS rgba(...) notation.
Private Sub CssColor (Value As Int) As String
	Dim r As Int = Bit.And(Bit.ShiftRight(Value, 16), 255)
	Dim g As Int = Bit.And(Bit.ShiftRight(Value, 8), 255)
	Dim b As Int = Bit.And(Value, 255)
	Dim a As Double = Bit.And(Bit.ShiftRight(Value, 24), 255) / 255
	Return "rgba(" & r & "," & g & "," & b & "," & a & ")"
End Sub

'Rounded rectangle with its own radius per corner as the current path (cubic curves, 0.5523 is the circle constant).
Private Sub RoundRectPath (L As Float, T As Float, R As Float, B As Float, Tl As Float, Tr As Float, Br As Float, Bl As Float)
	Dim half As Float = Min(R - L, B - T) / 2
	Dim a As Float = Min(Tl, half)
	Dim b2 As Float = Min(Tr, half)
	Dim c As Float = Min(Br, half)
	Dim d2 As Float = Min(Bl, half)
	Dim k As Float = 0.5523
	gc.RunMethod("beginPath", Null)
	gc.RunMethod("moveTo", Array(D(L + a), D(T)))
	gc.RunMethod("lineTo", Array(D(R - b2), D(T)))
	gc.RunMethod("bezierCurveTo", Array(D(R - b2 + b2 * k), D(T), D(R), D(T + b2 - b2 * k), D(R), D(T + b2)))
	gc.RunMethod("lineTo", Array(D(R), D(B - c)))
	gc.RunMethod("bezierCurveTo", Array(D(R), D(B - c + c * k), D(R - c + c * k), D(B), D(R - c), D(B)))
	gc.RunMethod("lineTo", Array(D(L + d2), D(B)))
	gc.RunMethod("bezierCurveTo", Array(D(L + d2 - d2 * k), D(B), D(L), D(B - d2 + d2 * k), D(L), D(B - d2)))
	gc.RunMethod("lineTo", Array(D(L), D(T + a)))
	gc.RunMethod("bezierCurveTo", Array(D(L), D(T + a - a * k), D(L + a - a * k), D(T), D(L + a), D(T)))
	gc.RunMethod("closePath", Null)
End Sub
#end if
