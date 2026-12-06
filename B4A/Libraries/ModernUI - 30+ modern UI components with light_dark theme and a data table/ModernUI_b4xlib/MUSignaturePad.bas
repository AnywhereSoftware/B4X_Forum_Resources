B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Placeholder, DisplayName: Placeholder, FieldType: String, DefaultValue: Sign here
#DesignerProperty: Key: PenWidth, DisplayName: Pen width (dip), FieldType: Float, DefaultValue: 2.5
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: Changed (IsEmpty As Boolean)

'ModernUI signature pad (ReUI look): a bordered area where the user signs with a finger or a stylus. The ink gets
'thinner when the finger moves fast, like a pen. Undo takes away the last stroke, Clear everything. Read the
'result with ToBitmap (the ink on a transparent background) or SavePng. Drawing needs a finger, so a screen
'reader user needs another way to sign: offer a typed name next to it. The page does not scroll while signing.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private frame, picture, hintLabel, baseline As B4XView
	Private pictureJo As JavaObject
	Private cv As MUCanvas
	Private strokes As List
	Private current As List
	Private mPlaceholder As String = "Sign here"
	Private mPenDip As Float = 2.5
	Private mEnabled As Boolean = True
	Private mDescription As String = "Signature"
	Private mEmptyText As String = "empty"
	Private mSignedText As String = "signed"
	Private mDisposed As Boolean
	Private lastX, lastY, lastW As Float
	Private surfaceW, surfaceH As Int
	Private touch As B4XView
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	strokes.Initialize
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
	If strokes.IsInitialized = False Then strokes.Initialize
	mPlaceholder = Props.GetDefault("Placeholder", mPlaceholder)
	mPenDip = Props.GetDefault("PenWidth", mPenDip)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	frame = xui.CreatePanel("")
	baseline = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	hintLabel = l
	hintLabel.SetTextAlignment("CENTER", "CENTER")
	Dim iv As ImageView
	iv.Initialize("")
	picture = iv
	pictureJo = iv
	touch = xui.CreatePanel("pad")
	touch.Color = xui.Color_Transparent
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(baseline, 0, 0, 1dip, 1dip)
	mBase.AddView(hintLabel, 0, 0, 1dip, 1dip)
	mBase.AddView(picture, 0, 0, 1dip, 1dip)
	mBase.AddView(touch, 0, 0, 1dip, 1dip)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If frame.IsInitialized = False Then Return
	frame.SetLayoutAnimated(0, 0, 0, Width, Height)
	baseline.SetLayoutAnimated(0, 24dip, Height - 40dip, Max(1dip, Width - 48dip), 1dip)
	hintLabel.SetLayoutAnimated(0, 0, 0, Width, Height)
	touch.SetLayoutAnimated(0, 0, 0, Width, Height)
	picture.SetLayoutAnimated(0, 0, 0, Width, Height)
	If Width <> surfaceW Or Height <> surfaceH Then
		surfaceW = Width
		surfaceH = Height
		If cv.IsInitialized Then cv.Release
		cv.Initialize(surfaceW, surfaceH)
		picture.SetBitmap(cv.Bitmap)
		Redraw
	End If
End Sub

Private Sub InkColor As Int
	Return MUTheme.GetColor(MUTheme.FOREGROUND)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	frame.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 1dip, MUTheme.GetColor(MUTheme.CONTROL), MUTheme.ControlRadius)
	baseline.Color = MUTheme.GetColor(MUTheme.BORDER)
	hintLabel.Font = MUTheme.Font(14, 400)
	hintLabel.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	hintLabel.Text = mPlaceholder
	hintLabel.Visible = getIsEmpty
	MUNative.SetDecorative(hintLabel)
	MUNative.SetDecorative(picture)
	MUNative.SetDecorative(baseline)
	touch.Enabled = mEnabled
	Dim state As String = mEmptyText
	If getIsEmpty = False Then state = mSignedText
	MUNative.SetContentDescription(touch, mDescription & ", " & state)
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	Redraw
End Sub

'Draws every stroke again (after a resize, a theme change or an undo).
Private Sub Redraw
	If cv.IsInitialized = False Or cv.IsReady = False Then Return
	cv.Clear
	Dim color As Int = InkColor
	For Each stroke As List In strokes
		DrawStroke(stroke, color)
	Next
	cv.Present(picture)
End Sub

Private Sub DrawStroke (Points As List, Color As Int)
	If Points.Size = 0 Then Return
	Dim first() As Float = Points.Get(0)
	If Points.Size = 1 Then
		cv.Circle(first(0), first(1), first(2) / 2, Color)
		Return
	End If
	For i = 1 To Points.Size - 1
		Dim a() As Float = Points.Get(i - 1)
		Dim b() As Float = Points.Get(i)
		cv.Line(a(0), a(1), b(0), b(1), Color, (a(2) + b(2)) / 2)
	Next
End Sub

Private Sub pad_Touch (Action As Int, X As Float, Y As Float)
	If mDisposed Or mEnabled = False Or cv.IsInitialized = False Then Return
	Select Action
		Case 0
			MUNative.SetDisallowIntercept(mBase, True)
			current.Initialize
			Dim w As Float = MUChartKit.Dp(mPenDip) * 1.4
			current.Add(Array As Float(X, Y, w))
			lastX = X
			lastY = Y
			lastW = w
			cv.Circle(X, Y, w / 2, InkColor)
			cv.Present(picture)
			hintLabel.Visible = False
		Case 2
			If current.IsInitialized = False Then Return
			Dim dx As Float = X - lastX
			Dim dy As Float = Y - lastY
			Dim dist As Float = Sqrt(dx * dx + dy * dy)
			If dist < MUChartKit.Dp(1.5) Then Return
			'Faster strokes are thinner, smoothed so the width does not jump.
			Dim pen As Float = MUChartKit.Dp(mPenDip)
			Dim target As Float = Max(pen * 0.45, Min(pen * 1.5, pen * 1.6 - dist * 0.08))
			Dim width As Float = lastW * 0.7 + target * 0.3
			current.Add(Array As Float(X, Y, width))
			cv.Line(lastX, lastY, X, Y, InkColor, (lastW + width) / 2)
			lastX = X
			lastY = Y
			lastW = width
			cv.Present(picture)
		Case 1, 3
			If current.IsInitialized = False Then Return
			strokes.Add(current)
			Dim empty As List
			current = empty
			ApplyTheme
			MUKit.Raise1(mCallback, mEventName, "_Changed", False)
	End Select
End Sub

'Takes away the last stroke.
Public Sub Undo
	If strokes.Size = 0 Then Return
	strokes.RemoveAt(strokes.Size - 1)
	ApplyTheme
	MUKit.Raise1(mCallback, mEventName, "_Changed", getIsEmpty)
End Sub

'Takes away everything.
Public Sub Clear
	If strokes.Size = 0 Then Return
	strokes.Clear
	ApplyTheme
	MUKit.Raise1(mCallback, mEventName, "_Changed", True)
End Sub

Public Sub getIsEmpty As Boolean
	Return strokes.Size = 0
End Sub

Public Sub getStrokeCount As Int
	Return strokes.Size
End Sub

'The ink as a bitmap the size of the pad, on a transparent background.
Public Sub ToBitmap As B4XBitmap
	Return cv.Bitmap
End Sub

'Saves the ink as a PNG file (transparent background). Returns True when it was written.
Public Sub SavePng (Dir As String, FileName As String) As Boolean
	If cv.IsInitialized = False Then Return False
	Try
		Dim out As OutputStream = File.OpenOutput(Dir, FileName, False)
		cv.Bitmap.WriteToStream(out, 100, "PNG")
		out.Close
		Return True
	Catch
		Log("MUSignaturePad.SavePng: " & LastException.Message)
		Return False
	End Try
End Sub

Public Sub setPlaceholder (Value As String)
	mPlaceholder = Value
	ApplyTheme
End Sub

Public Sub getPlaceholder As String
	Return mPlaceholder
End Sub

'Pen width in dip for a slow stroke (the stroke gets between half and one and a half times as wide).
Public Sub setPenWidth (Value As Float)
	mPenDip = Max(1, Value)
End Sub

Public Sub getPenWidth As Float
	Return mPenDip
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

'Words a screen reader adds after the name: "Signature, empty" or "Signature, signed" (translate them).
Public Sub SetTexts (EmptyText As String, SignedText As String)
	mEmptyText = EmptyText
	mSignedText = SignedText
	ApplyTheme
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If cv.IsInitialized Then cv.Release
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
