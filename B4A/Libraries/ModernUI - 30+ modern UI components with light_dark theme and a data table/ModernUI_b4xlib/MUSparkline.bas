B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Kind, DisplayName: Kind, FieldType: String, DefaultValue: area, List: area|line|bar
#DesignerProperty: Key: Tone, DisplayName: Tone, FieldType: String, DefaultValue: default, List: default|auto|success|destructive|info|warning|muted
#DesignerProperty: Key: Smooth, DisplayName: Smooth curve, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: ShowEndDot, DisplayName: Dot on the last value, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Animated, DisplayName: Animated, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Description, DisplayName: Description (for screen readers), FieldType: String, DefaultValue: Trend

'ModernUI sparkline: a tiny chart with no axes, for a card or a list row. It draws itself in when it scrolls into
'view, moves to new values smoothly, and describes the trend to a screen reader (first, last, highest, lowest and
'the change). Tone auto is green when the last value is at least the first and red when it is lower.
'  spark.SetValues(Array As Double(12, 18, 14, 22, 30, 27, 35))
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEvent As String
	Private picture As B4XView
	Private pictureJo As JavaObject
	Private cv As MUCanvas
	Private enterClock, morphClock As MUTween
	Private visibility As MUVisibility
	Private source(), target() As Double
	Private mKind As String = "area"
	Private mTone As String = "default"
	Private mSmooth, mShowEnd, mAnimated As Boolean
	Private mDescription As String = "Trend"
	Private mEnter As Float = 1
	Private mMorph As Float = 1
	Private mDisposed, mRefreshQueued, mDecorative As Boolean
	Private mPlayToken As Int
	Private surfaceW, surfaceH As Int
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
	Dim empty(0) As Double
	source = empty
	target = empty
	enterClock.Initialize(Me, "enter")
	visibility.Initialize(Me, "visible")
	morphClock.Initialize(Me, "morph")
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
	mKind = NormalizeKind(Props.GetDefault("Kind", mKind))
	mTone = NormalizeTone(Props.GetDefault("Tone", mTone))
	mSmooth = Props.GetDefault("Smooth", True)
	mShowEnd = Props.GetDefault("ShowEndDot", True)
	mAnimated = Props.GetDefault("Animated", True)
	mDescription = Props.GetDefault("Description", mDescription)
	mBase.Color = xui.Color_Transparent
	Dim iv As ImageView
	iv.Initialize("")
	picture = iv
	pictureJo = iv
	mBase.AddView(picture, 0, 0, 1dip, 1dip)
	If mBase.Width > 0 Then RequestRefresh
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	RequestRefresh
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Render
End Sub

Private Sub NormalizeKind (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "area", "line", "bar"
			Return v
	End Select
	Log("MUSparkline: unknown kind '" & Value & "', using area.")
	Return "area"
End Sub

Private Sub NormalizeTone (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "default", "auto", "success", "destructive", "info", "warning", "muted"
			Return v
	End Select
	Log("MUSparkline: unknown tone '" & Value & "', using default.")
	Return "default"
End Sub

'-------------------------------------------------------------------------------------------------
' Data
'-------------------------------------------------------------------------------------------------

'The numbers to draw, left to right. If there were values already, the drawing moves to the new ones.
Public Sub SetValues (Values() As Double)
	Dim copy(Values.Length) As Double
	For i = 0 To Values.Length - 1
		copy(i) = Values(i)
	Next
	If cv.IsInitialized And target.Length > 0 Then
		source = Displayed
		target = copy
		If source.Length <> target.Length Then source = copy
		mMorph = 0
		morphClock.Start(IIf(mAnimated, MUNative.Duration(600), 0), 0)
	Else
		source = copy
		target = copy
	End If
	RequestRefresh
End Sub

Public Sub getCount As Int
	Return target.Length
End Sub

Private Sub Displayed As Double()
	Dim v(target.Length) As Double
	For i = 0 To target.Length - 1
		Dim a As Double = target(i)
		If i < source.Length Then a = source(i)
		v(i) = a + (target(i) - a) * mMorph
	Next
	Return v
End Sub

Public Sub setKind (Value As String)
	mKind = NormalizeKind(Value)
	RequestRefresh
End Sub

Public Sub getKind As String
	Return mKind
End Sub

Public Sub setTone (Value As String)
	mTone = NormalizeTone(Value)
	RequestRefresh
End Sub

Public Sub getTone As String
	Return mTone
End Sub

Public Sub setSmooth (Value As Boolean)
	mSmooth = Value
	RequestRefresh
End Sub

Public Sub getSmooth As Boolean
	Return mSmooth
End Sub

Public Sub setShowEndDot (Value As Boolean)
	mShowEnd = Value
	RequestRefresh
End Sub

Public Sub getShowEndDot As Boolean
	Return mShowEnd
End Sub

Public Sub setAnimated (Value As Boolean)
	mAnimated = Value
End Sub

Public Sub getAnimated As Boolean
	Return mAnimated
End Sub

'What a screen reader announces before the figures. Default: Trend.
Public Sub setDescription (Value As String)
	mDescription = Value
	RequestRefresh
End Sub

Public Sub getDescription As String
	Return mDescription
End Sub

'True when the sparkline sits inside something that already says it all (a table row reads its trend itself): it
'is then hidden from screen readers. Default False.
Public Sub setDecorative (Value As Boolean)
	mDecorative = Value
	If picture.IsInitialized Then DescribePicture
End Sub

Public Sub getDecorative As Boolean
	Return mDecorative
End Sub

Private Sub DescribePicture
	If mDecorative Then
		MUNative.SetDecorative(picture)
	Else
		MUNative.SetContentDescription(picture, Summary)
	End If
End Sub

'Plays the entrance animation again.
Public Sub Replay
	PlayEntrance
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	mPlayToken = mPlayToken + 1
	visibility.StopWatching
	enterClock.Cancel
	morphClock.Cancel
	If cv.IsInitialized Then cv.Release
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub

'-------------------------------------------------------------------------------------------------
' Layout and animation
'-------------------------------------------------------------------------------------------------

Private Sub RequestRefresh
	If mRefreshQueued Or mDisposed Then Return
	mRefreshQueued = True
	Sleep(1)
	mRefreshQueued = False
	If mDisposed Or mBase.IsInitialized = False Then Return
	Dim w As Int = mBase.Width
	Dim h As Int = mBase.Height
	If w < 8 Or h < 8 Then Return
	Dim first As Boolean = (cv.IsInitialized = False)
	If first Or w <> surfaceW Or h <> surfaceH Then
		If first = False Then cv.Release
		cv.Initialize(w, h)
		surfaceW = w
		surfaceH = h
		picture.SetLayoutAnimated(0, 0, 0, w, h)
		picture.SetBitmap(cv.Bitmap)
	End If
	DescribePicture
	Render
	If first And target.Length > 0 Then PlayEntrance
End Sub

Private Sub PlayEntrance
	If mDisposed Or target.Length = 0 Then Return
	mPlayToken = mPlayToken + 1
	visibility.StopWatching
	If mAnimated = False Or MUNative.IsReducedMotion Then
		mEnter = 1
		Render
		Return
	End If
	enterClock.Cancel
	mEnter = 0
	Render
	visibility.Watch(mBase)
End Sub

'The sparkline is on screen: play the entrance.
Private Sub visible_Seen
	If mDisposed Then Return
	enterClock.Start(MUNative.Duration(900), 0)
End Sub

Private Sub enter_Frame (Fraction As Float)
	mEnter = Fraction
	Render
End Sub

Private Sub morph_Frame (Fraction As Float)
	mMorph = MUChartKit.Ease(Fraction)
	If Fraction >= 1 Then
		mMorph = 1
		source = target
		DescribePicture
	End If
	Render
End Sub

'-------------------------------------------------------------------------------------------------
' Drawing
'-------------------------------------------------------------------------------------------------

Private Sub ToneColor As Int
	Dim tone As String = mTone
	If tone = "auto" Then
		tone = "success"
		If target.Length > 1 And target(target.Length - 1) < target(0) Then tone = "destructive"
	End If
	Select tone
		Case "success"
			Return MUTheme.GetColor(MUTheme.SUCCESS_TEXT)
		Case "destructive"
			Return MUTheme.GetColor(MUTheme.DESTRUCTIVE_TEXT)
		Case "info"
			Return MUTheme.GetColor(MUTheme.INFO_TEXT)
		Case "warning"
			Return MUTheme.GetColor(MUTheme.WARNING_TEXT)
		Case "muted"
			Return MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	End Select
	Return MUTheme.ChartColor(0, 1)
End Sub

Private Sub Render
	If mDisposed Or cv.IsInitialized = False Or cv.IsReady = False Then Return
	cv.Clear
	Dim n As Int = target.Length
	If n = 0 Then
		Push
		Return
	End If
	Dim v() As Double = Displayed
	Dim color As Int = ToneColor
	Dim pad As Float = MUChartKit.Dp(4)
	Dim left As Float = pad
	Dim right As Float = surfaceW - pad
	Dim top As Float = pad + MUChartKit.Dp(2)
	Dim bottom As Float = surfaceH - pad
	Dim lo As Double = v(0)
	Dim hi As Double = v(0)
	For i = 1 To n - 1
		lo = Min(lo, v(i))
		hi = Max(hi, v(i))
	Next
	If mKind = "bar" Then lo = Min(lo, 0)
	If hi - lo < 0.0000001 Then
		hi = hi + 1
		lo = lo - 1
	End If
	Dim e As Float = MUChartKit.Ease(mEnter)
	If mKind = "bar" Then
		DrawBars(v, lo, hi, left, right, top, bottom, color, e)
	Else
		DrawCurve(v, lo, hi, left, right, top, bottom, color, e)
	End If
	Push
End Sub

Private Sub YOf (Value As Double, Lo As Double, Hi As Double, Top As Float, Bottom As Float) As Float
	Return Bottom - (Value - Lo) / (Hi - Lo) * (Bottom - Top)
End Sub

Private Sub DrawBars (V() As Double, Lo As Double, Hi As Double, Left As Float, Right As Float, Top As Float, Bottom As Float, Color As Int, E As Float)
	Dim n As Int = V.Length
	Dim slot As Float = (Right - Left) / n
	Dim barW As Float = Max(MUChartKit.Dp(2), slot * 0.62)
	Dim y0 As Float = YOf(Max(0, Lo), Lo, Hi, Top, Bottom)
	For i = 0 To n - 1
		Dim g As Float = 1
		If mEnter < 1 Then
			Dim start As Float = 0
			If n > 1 Then start = 0.45 * i / (n - 1)
			g = MUChartKit.Ease(MUChartKit.Slice(mEnter, start, 0.55))
		End If
		Dim y As Float = y0 + (YOf(V(i), Lo, Hi, Top, Bottom) - y0) * g
		Dim x As Float = Left + slot * i + (slot - barW) / 2
		Dim c As Int = Color
		If i < n - 1 Then c = MUTheme.WithAlpha(Color, 0.55)
		cv.RoundRect(x, Min(y, y0), x + barW, Max(y, y0), MUChartKit.Dp(2), MUChartKit.Dp(2), 0, 0, c)
	Next
End Sub

Private Sub DrawCurve (V() As Double, Lo As Double, Hi As Double, Left As Float, Right As Float, Top As Float, Bottom As Float, Color As Int, E As Float)
	Dim n As Int = V.Length
	Dim xs(n), ys(n) As Double
	Dim dot As Float = MUChartKit.Dp(3)
	For i = 0 To n - 1
		If n = 1 Then xs(i) = (Left + Right) / 2 Else xs(i) = Left + (Right - Left - dot) * i / (n - 1)
		ys(i) = YOf(V(i), Lo, Hi, Top, Bottom)
	Next
	If n = 1 Then
		If mShowEnd Then cv.Circle(xs(0), ys(0), dot, Color)
		Return
	End If
	Dim ts() As Double = MUChartKit.Tangents(xs, ys)
	Dim reveal As Float = Left - MUChartKit.Dp(4) + (Right - Left + MUChartKit.Dp(8)) * E
	cv.Save
	cv.ClipRect(0, 0, reveal, surfaceH)
	If mKind = "area" Then
		cv.PathReset
		cv.PathMove(xs(0), ys(0))
		AppendCurve(xs, ys, ts)
		cv.PathLine(xs(n - 1), Bottom)
		cv.PathLine(xs(0), Bottom)
		cv.PathClose
		Dim topAlpha As Float = IIf(MUTheme.IsDark, 0.42, 0.34)
		Dim yTop As Float = Bottom
		For i = 0 To n - 1
			yTop = Min(yTop, ys(i))
		Next
		If Bottom - yTop < 4 Then yTop = Bottom - 4
		cv.PathFillGradient(yTop, Bottom, MUTheme.WithAlpha(Color, topAlpha), MUTheme.WithAlpha(Color, 0.02), E)
	End If
	cv.PathReset
	cv.PathMove(xs(0), ys(0))
	AppendCurve(xs, ys, ts)
	cv.PathStroke(Color, MUChartKit.Dp(2))
	cv.Restore
	If mShowEnd And E >= 0.98 Then
		cv.Circle(xs(n - 1), ys(n - 1), dot + MUChartKit.Dp(2), MUTheme.GetColor(MUTheme.CARD))
		cv.Circle(xs(n - 1), ys(n - 1), dot, Color)
	End If
End Sub

Private Sub AppendCurve (Xs() As Double, Ys() As Double, Ts() As Double)
	For i = 0 To Xs.Length - 2
		If mSmooth Then
			Dim dx As Double = (Xs(i + 1) - Xs(i)) / 3
			cv.PathCubic(Xs(i) + dx, Ys(i) + dx * Ts(i), Xs(i + 1) - dx, Ys(i + 1) - dx * Ts(i + 1), Xs(i + 1), Ys(i + 1))
		Else
			cv.PathLine(Xs(i + 1), Ys(i + 1))
		End If
	Next
End Sub

Private Sub Push
	cv.Present(picture)
End Sub

'-------------------------------------------------------------------------------------------------
' Accessibility
'-------------------------------------------------------------------------------------------------

Private Sub Summary As String
	Dim n As Int = target.Length
	If n = 0 Then Return mDescription & ". No data."
	Dim lo As Double = target(0)
	Dim hi As Double = target(0)
	For i = 1 To n - 1
		lo = Min(lo, target(i))
		hi = Max(hi, target(i))
	Next
	Dim text As String = mDescription & ". From " & Fmt(target(0)) & " to " & Fmt(target(n - 1))
	If target(0) <> 0 Then
		Dim change As Double = (target(n - 1) - target(0)) / Abs(target(0)) * 100
		Dim sign As String = ""
		If change > 0 Then sign = "+"
		text = text & ", " & sign & MUChartKit.FormatValue(change, "0.#", False) & " percent"
	End If
	Return text & ". Lowest " & Fmt(lo) & ", highest " & Fmt(hi) & "."
End Sub

Private Sub Fmt (Value As Double) As String
	Return MUChartKit.FormatValue(Value, "#,##0.##", False)
End Sub
