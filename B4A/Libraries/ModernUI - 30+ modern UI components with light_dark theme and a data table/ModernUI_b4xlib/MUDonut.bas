B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Kind, DisplayName: Kind, FieldType: String, DefaultValue: donut, List: donut|pie|gauge
#DesignerProperty: Key: ShowLegend, DisplayName: Show legend, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Animated, DisplayName: Animated, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: ShowLabels, DisplayName: Percent on the slices, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Title, DisplayName: Title (for screen readers), FieldType: String, DefaultValue: Chart
#DesignerProperty: Key: CenterLabel, DisplayName: Center label, FieldType: String, DefaultValue:
#DesignerProperty: Key: InnerRatio, DisplayName: Hole size (0 to 0.9), FieldType: Float, DefaultValue: 0.62, MinRange: 0, MaxRange: 0.9
#DesignerProperty: Key: PaddingAngle, DisplayName: Gap between slices (degrees), FieldType: Float, DefaultValue: 2
#Event: SliceSelected (Index As Int, Name As String)

'ModernUI pie, donut and gauge in the style of the ReUI (shadcn) charts. A donut or pie shows parts of a whole
'(up to six slices read well): the slices sweep in, a tap lifts one and the center shows its value, and the
'legend shows and hides slices. A gauge is one value on a 270 degree arc that counts up. Colors follow the theme
'and keep 3:1 contrast (see MUTheme.ChartColor). A screen reader gets one stop per slice.
'  donut.AddSlice("Chrome", 275)
'  donut.AddSlice("Safari", 200)
'  gauge.Kind = "gauge"
'  gauge.Value = 72
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEvent As String
	Private picture, proxies, hit, centerValue, centerCaption, tip As B4XView
	Private pictureJo As JavaObject
	Private cv As MUCanvas
	Private enterClock, morphClock As MUTween
	Private visibility As MUVisibility
	Private legendKit As MULegend
	Private slices As List
	Private mKind As String = "donut"
	Private mShowLegend, mAnimated, mShowLabels As Boolean
	Private mTitle As String = "Chart"
	Private mCenterLabel, mCenterValue, mFormat As String
	Private mCompact As Boolean
	Private mInner As Float = 0.62
	Private mPadding As Float = 2
	Private mGaugeFrom, mGaugeTo, mMax As Double
	Private mSelected As Int = -1
	Private mEnter As Float = 1
	Private mMorph As Float = 1
	Private mDisposed, mRefreshQueued As Boolean
	Private mPlayToken As Int
	Private surfaceW, surfaceH, legendHeight As Int
	Private cx, cy, outerR, innerR, ringW As Float
	Private colText, colMuted, colCard, colTrack, colBorder As Int
	Private mFrames As Int
	Private mRenderMs As Long
	Private touchDownX, touchDownY As Float
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
	slices.Initialize
	legendKit.Initialize(Me, "legend")
	enterClock.Initialize(Me, "enter")
	visibility.Initialize(Me, "visible")
	morphClock.Initialize(Me, "morph")
	mMax = 100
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
	mShowLegend = Props.GetDefault("ShowLegend", True)
	mAnimated = Props.GetDefault("Animated", True)
	mShowLabels = Props.GetDefault("ShowLabels", True)
	mTitle = Props.GetDefault("Title", mTitle)
	mCenterLabel = Props.GetDefault("CenterLabel", "")
	mInner = Props.GetDefault("InnerRatio", mInner)
	mPadding = Props.GetDefault("PaddingAngle", mPadding)
	mBase.Color = xui.Color_Transparent
	Dim iv As ImageView
	iv.Initialize("")
	picture = iv
	pictureJo = iv
	mBase.AddView(picture, 0, 0, 1dip, 1dip)
	proxies = xui.CreatePanel("")
	proxies.Color = xui.Color_Transparent
	mBase.AddView(proxies, 0, 0, 1dip, 1dip)
	hit = xui.CreatePanel("hit")
	hit.Color = xui.Color_Transparent
	mBase.AddView(hit, 0, 0, 1dip, 1dip)
	MUNative.SetDecorative(hit)
	centerValue = MakeLabel(600, 24, "CENTER")
	centerCaption = MakeLabel(400, 12, "CENTER")
	mBase.AddView(centerValue, 0, 0, 1dip, 1dip)
	mBase.AddView(centerCaption, 0, 0, 1dip, 1dip)
	MUNative.SetDecorative(centerValue)
	MUNative.SetDecorative(centerCaption)
	MUNative.SetClipChildren(mBase, False)
	RefreshColors
	If mBase.Width > 0 Then RequestRefresh
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	RequestRefresh
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	RefreshColors
	Rebuild
End Sub

Private Sub RefreshColors
	colText = MUTheme.GetColor(MUTheme.FOREGROUND)
	colMuted = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	colCard = MUTheme.GetColor(MUTheme.CARD)
	colBorder = MUTheme.GetColor(MUTheme.BORDER)
	colTrack = MUTheme.Blend(MUTheme.GetColor(MUTheme.MUTED), colCard, 1)
	If MUTheme.IsDark Then colTrack = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.14)
	If centerValue.IsInitialized Then
		centerValue.TextColor = colText
		centerCaption.TextColor = colMuted
	End If
End Sub

Private Sub NormalizeKind (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "donut", "pie", "gauge"
			Return v
	End Select
	Log("MUDonut: unknown kind '" & Value & "', using donut.")
	Return "donut"
End Sub

Private Sub MakeLabel (Weight As Int, Size As Float, Align As String) As B4XView
	Dim l As Label
	l.Initialize("")
	Dim b As B4XView = l
	b.Font = MUTheme.Font(Size, Weight)
	b.SetTextAlignment("CENTER", Align)
	Return b
End Sub

'-------------------------------------------------------------------------------------------------
' Data
'-------------------------------------------------------------------------------------------------

'Adds a slice with the next palette color. Returns its index.
Public Sub AddSlice (Name As String, Value As Double) As Int
	Return AddSlice2(Name, Value, 0)
End Sub

'Adds a slice with your own color (0 for the palette). Returns its index.
Public Sub AddSlice2 (Name As String, Value As Double, Color As Int) As Int
	Dim s As Map
	s.Initialize
	s.Put("name", Name)
	s.Put("source", Value)
	s.Put("target", Value)
	s.Put("color", Color)
	s.Put("visFrom", 1.0)
	s.Put("visTo", 1.0)
	slices.Add(s)
	RequestRefresh
	Return slices.Size - 1
End Sub

'Changes the value of a slice: the slices swing to their new sizes.
Public Sub SetSliceValue (Index As Int, Value As Double)
	If Index < 0 Or Index >= slices.Size Then
		Log("MUDonut.SetSliceValue: no slice " & Index)
		Return
	End If
	Snapshot
	Dim s As Map = slices.Get(Index)
	s.Put("target", Value)
	BeginMorph
End Sub

Public Sub SliceValue (Index As Int) As Double
	If Index < 0 Or Index >= slices.Size Then Return 0
	Dim s As Map = slices.Get(Index)
	Dim v As Double = s.Get("target")
	Return v
End Sub

Public Sub getSliceCount As Int
	Return slices.Size
End Sub

Public Sub SetSliceVisible (Index As Int, Visible As Boolean)
	If Index < 0 Or Index >= slices.Size Then Return
	Dim s As Map = slices.Get(Index)
	Dim wanted As Float = IIf(Visible, 1, 0)
	Dim current As Float = s.Get("visTo")
	If current = wanted Then Return
	Snapshot
	s.Put("visTo", wanted)
	BeginMorph
End Sub

Public Sub ToggleSlice (Index As Int)
	If Index < 0 Or Index >= slices.Size Then Return
	SetSliceVisible(Index, IsSliceVisible(Index) = False)
End Sub

Public Sub IsSliceVisible (Index As Int) As Boolean
	If Index < 0 Or Index >= slices.Size Then Return False
	Dim s As Map = slices.Get(Index)
	Dim current As Float = s.Get("visTo")
	Return current >= 0.5
End Sub

Public Sub Clear
	slices.Clear
	mSelected = -1
	RequestRefresh
End Sub

'Keeps what is on screen as the start of the next morph.
Private Sub Snapshot
	For Each s As Map In slices
		s.Put("source", DisplayedValue(s))
		s.Put("visFrom", DisplayedVisibility(s))
	Next
	mGaugeFrom = DisplayedGauge
End Sub

Private Sub BeginMorph
	If cv.IsInitialized = False Then
		'Not on screen yet: there is nothing to morph from, the entrance animation is the only one.
		mMorph = 1
		For Each s As Map In slices
			s.Put("source", s.Get("target"))
			s.Put("visFrom", s.Get("visTo"))
		Next
		mGaugeFrom = mGaugeTo
		RequestRefresh
		Return
	End If
	mMorph = 0
	Dim duration As Int = IIf(mAnimated, MUNative.Duration(700), 0)
	morphClock.Start(duration, 0)
	RequestRefresh
End Sub

Private Sub DisplayedValue (S As Map) As Double
	Dim a As Double = S.Get("source")
	Dim b As Double = S.Get("target")
	Return a + (b - a) * mMorph
End Sub

Private Sub DisplayedVisibility (S As Map) As Float
	Dim a As Float = S.Get("visFrom")
	Dim b As Float = S.Get("visTo")
	Return a + (b - a) * mMorph
End Sub

Private Sub DisplayedGauge As Double
	Return mGaugeFrom + (mGaugeTo - mGaugeFrom) * mMorph
End Sub

'The value shown by a gauge (0 to MaxValue). Setting it moves the arc and counts the number.
Public Sub setValue (Value As Double)
	Snapshot
	mGaugeTo = Max(0, Min(mMax, Value))
	If mBase.IsInitialized Then BeginMorph Else mGaugeFrom = mGaugeTo
End Sub

Public Sub getValue As Double
	Return mGaugeTo
End Sub

'The top of the scale of a gauge. Default 100.
Public Sub setMaxValue (Value As Double)
	mMax = Max(0.0001, Value)
	RequestRefresh
End Sub

Public Sub getMaxValue As Double
	Return mMax
End Sub

Public Sub setKind (Value As String)
	mKind = NormalizeKind(Value)
	RequestRefresh
End Sub

Public Sub getKind As String
	Return mKind
End Sub

Public Sub setShowLegend (Value As Boolean)
	mShowLegend = Value
	RequestRefresh
End Sub

Public Sub getShowLegend As Boolean
	Return mShowLegend
End Sub

'Writes the percent on each slice that is wide enough (default True). The text is black or white, whichever reads better.
Public Sub setShowLabels (Value As Boolean)
	mShowLabels = Value
	Render
End Sub

Public Sub getShowLabels As Boolean
	Return mShowLabels
End Sub

Public Sub setAnimated (Value As Boolean)
	mAnimated = Value
End Sub

Public Sub getAnimated As Boolean
	Return mAnimated
End Sub

Public Sub setTitle (Value As String)
	mTitle = Value
	RequestRefresh
End Sub

Public Sub getTitle As String
	Return mTitle
End Sub

'Small text under the number in the center (for example Visitors).
Public Sub setCenterLabel (Value As String)
	mCenterLabel = Value
	RequestRefresh
End Sub

Public Sub getCenterLabel As String
	Return mCenterLabel
End Sub

'Text in the center instead of the total (for example 1.2K). Empty goes back to the total.
Public Sub setCenterValue (Value As String)
	mCenterValue = Value
	RequestRefresh
End Sub

Public Sub getCenterValue As String
	Return mCenterValue
End Sub

'Size of the hole as a fraction of the radius (0 is a pie). Default 0.62.
Public Sub setInnerRatio (Value As Float)
	mInner = Max(0, Min(0.9, Value))
	RequestRefresh
End Sub

Public Sub getInnerRatio As Float
	Return mInner
End Sub

'Gap between slices in degrees. Default 2.
Public Sub setPaddingAngle (Value As Float)
	mPadding = Max(0, Min(20, Value))
	RequestRefresh
End Sub

Public Sub getPaddingAngle As Float
	Return mPadding
End Sub

'Number format of the values, for example "#,##0" or "$#,##0.00" (see MUChart.YFormat).
Public Sub setValueFormat (Value As String)
	mFormat = Value
	RequestRefresh
End Sub

Public Sub getValueFormat As String
	Return mFormat
End Sub

Public Sub setCompact (Value As Boolean)
	mCompact = Value
	RequestRefresh
End Sub

Public Sub getCompact As Boolean
	Return mCompact
End Sub

'-------------------------------------------------------------------------------------------------
' Selection
'-------------------------------------------------------------------------------------------------

'Lifts one slice and shows its value in the center. SliceSelected is raised.
Public Sub SelectIndex (Index As Int)
	SelectInternal(Index, True)
End Sub

Public Sub ClearSelection
	SelectInternal(-1, False)
End Sub

Public Sub getSelectedIndex As Int
	Return mSelected
End Sub

Private Sub SelectInternal (Index As Int, Raise As Boolean)
	If mKind = "gauge" Then Return
	If Index >= slices.Size Then Index = slices.Size - 1
	If Index < -1 Then Index = -1
	If Index >= 0 And IsSliceVisible(Index) = False Then Index = -1
	mSelected = Index
	UpdateCenter
	UpdateTip
	Render
	If Index >= 0 And Raise Then
		Dim text As String = SliceDescription(Index)
		MUNative.Announce(mBase, text)
		Dim s As Map = slices.Get(Index)
		If MUNative.HasSub(mCallback, mEvent & "_SliceSelected", 2) Then CallSub3(mCallback, mEvent & "_SliceSelected", Index, s.Get("name"))
	End If
End Sub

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
' Layout
'-------------------------------------------------------------------------------------------------

Private Sub RequestRefresh
	If mRefreshQueued Or mDisposed Then Return
	mRefreshQueued = True
	Sleep(1)
	mRefreshQueued = False
	If mDisposed Or mBase.IsInitialized = False Then Return
	Dim first As Boolean = (cv.IsInitialized = False)
	Rebuild
	If first And (slices.Size > 0 Or mKind = "gauge") Then PlayEntrance
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim w As Int = mBase.Width
	Dim h As Int = mBase.Height
	If w < 40 Or h < 40 Then Return
	If cv.IsInitialized = False Or w <> surfaceW Or h <> surfaceH Then
		If cv.IsInitialized Then cv.Release
		cv.Initialize(w, h)
		surfaceW = w
		surfaceH = h
		picture.SetLayoutAnimated(0, 0, 0, w, h)
		picture.SetBitmap(cv.Bitmap)
	End If
	Dim names As List
	names.Initialize
	If mShowLegend And mKind <> "gauge" Then
		For Each s As Map In slices
			names.Add(s.Get("name"))
		Next
	End If
	legendHeight = legendKit.Build(mBase, surfaceW, surfaceH, names, cv)
	StyleLegend
	Dim areaH As Float = surfaceH - legendHeight
	Dim box As Float = Min(surfaceW, areaH)
	cx = surfaceW / 2
	cy = areaH / 2
	Dim pop As Float = MUChartKit.Dp(6)
	outerR = box / 2 - pop - MUChartKit.Dp(2)
	If mKind = "pie" Then
		innerR = 0
	Else If mKind = "gauge" Then
		ringW = Max(MUChartKit.Dp(10), outerR * 0.2)
		innerR = outerR - ringW
	Else
		innerR = outerR * mInner
	End If
	hit.SetLayoutAnimated(0, 0, 0, surfaceW, areaH)
	BuildProxies
	MUNative.SetContentDescription(picture, Summary)
	UpdateCenter
	UpdateTip
	Render
End Sub

Private Sub StyleLegend
	Dim tints, shown As List
	tints.Initialize
	shown.Initialize
	For i = 0 To slices.Size - 1
		tints.Add(SliceColor(i))
		shown.Add(IsSliceVisible(i))
	Next
	legendKit.Restyle(tints, shown)
End Sub

Private Sub legend_Toggle (Index As Int)
	ToggleSlice(Index)
End Sub

Private Sub SliceColor (Index As Int) As Int
	If mKind = "gauge" Then Return MUTheme.ChartColor(0, 1)
	Dim s As Map = slices.Get(Index)
	Dim c As Int = s.Get("color")
	If c <> 0 Then Return c
	Return MUTheme.ChartColor(Index, slices.Size)
End Sub

Private Sub Fmt (Value As Double) As String
	Return MUChartKit.FormatValue(Value, mFormat, mCompact)
End Sub

Private Sub PercentText (Fraction As Double) As String
	Return MUChartKit.FormatValue(Fraction * 100, "0.#", False) & "%"
End Sub

'Total of the visible slices at their final values.
Private Sub TotalTarget As Double
	Dim t As Double = 0
	For Each s As Map In slices
		Dim v As Double = s.Get("target")
		Dim vis As Float = s.Get("visTo")
		t = t + v * vis
	Next
	Return t
End Sub

'-------------------------------------------------------------------------------------------------
' Accessibility
'-------------------------------------------------------------------------------------------------

Private Sub SliceDescription (Index As Int) As String
	Dim s As Map = slices.Get(Index)
	Dim total As Double = TotalTarget
	Dim part As String = ""
	If total > 0 Then part = ", " & PercentText(SliceValue(Index) / total)
	Return s.Get("name") & ", " & Fmt(SliceValue(Index)) & part
End Sub

Private Sub Summary As String
	Dim sb As StringBuilder
	sb.Initialize
	sb.Append(mTitle).Append(". ")
	If mKind = "gauge" Then
		sb.Append(Fmt(mGaugeTo)).Append(" of ").Append(Fmt(mMax)).Append(".")
		Return sb.ToString
	End If
	If slices.Size = 0 Then Return sb.Append("No data.").ToString
	sb.Append(slices.Size).Append(" slices. ")
	For i = 0 To Min(slices.Size, 8) - 1
		If IsSliceVisible(i) Then sb.Append(SliceDescription(i)).Append(". ")
	Next
	sb.Append("Touch a slice to read it.")
	Return sb.ToString
End Sub

Private Sub BuildProxies
	proxies.RemoveAllViews
	proxies.SetLayoutAnimated(0, 0, 0, surfaceW, surfaceH)
	If mKind = "gauge" Or slices.Size = 0 Or slices.Size > 12 Then Return
	Dim angles As List = ComputeAngles(True)
	For i = 0 To slices.Size - 1
		If IsSliceVisible(i) = False Then Continue
		Dim a As List = angles.Get(i)
		Dim mid As Float = a.Get(0) + a.Get(1) / 2
		Dim rr As Float = (outerR + innerR) / 2
		Dim px As Float = cx + CosD(mid) * rr
		Dim py As Float = cy + SinD(mid) * rr
		Dim p As B4XView = xui.CreatePanel("proxy")
		p.Color = xui.Color_Transparent
		p.Tag = i
		Dim half As Int = 24dip
		proxies.AddView(p, px - half, py - half, half * 2, half * 2)
		MUNative.SetContentDescription(p, SliceDescription(i))
		MUNative.SetClickable(p, True)
	Next
End Sub

Private Sub proxy_Click
	Dim p As B4XView = Sender
	Dim idx As Int = p.Tag
	SelectInternal(idx, True)
End Sub
#if B4J
Private Sub proxy_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then proxy_Click
End Sub
#end if

'-------------------------------------------------------------------------------------------------
' Geometry
'-------------------------------------------------------------------------------------------------

'Start and sweep in degrees of every slice, from the final values (Final = 1) or the values on screen (0).
'Returns a list with a list (start, sweep) for each slice. Hidden or empty slices get a sweep of 0.
Private Sub ComputeAngles (Final As Boolean) As List
	Dim values(slices.Size) As Double
	Dim total As Double = 0
	Dim shownCount As Int = 0
	For i = 0 To slices.Size - 1
		Dim s As Map = slices.Get(i)
		If Final Then
			Dim vt As Double = s.Get("target")
			Dim vv As Float = s.Get("visTo")
			values(i) = vt * vv
		Else
			values(i) = DisplayedValue(s) * DisplayedVisibility(s)
		End If
		If values(i) > 0.000001 Then
			total = total + values(i)
			shownCount = shownCount + 1
		End If
	Next
	Dim result As List
	result.Initialize
	Dim gap As Float = IIf(shownCount > 1, mPadding, 0)
	Dim available As Float = 360 - gap * shownCount
	Dim offset As Float = gap / 2
	For i = 0 To slices.Size - 1
		Dim entry As List
		entry.Initialize
		Dim sweep As Float = 0
		If total > 0 And values(i) > 0.000001 Then sweep = values(i) / total * available
		entry.Add(-90 + offset)
		entry.Add(sweep)
		entry.Add(offset)
		result.Add(entry)
		If sweep > 0 Then offset = offset + sweep + gap
	Next
	Return result
End Sub

Private Sub SliceAt (X As Float, Y As Float) As Int
	If slices.Size = 0 Then Return -1
	Dim dx As Float = X - cx
	Dim dy As Float = Y - cy
	Dim dist As Float = Sqrt(dx * dx + dy * dy)
	If dist > outerR + MUChartKit.Dp(16) Or dist < innerR - MUChartKit.Dp(8) Then Return -1
	Dim angle As Float = ATan2D(dy, dx)
	Dim angles As List = ComputeAngles(True)
	'Offset from the first slice's start (12 o'clock), growing clockwise, between 0 and 360.
	Dim rel As Float = angle + 90
	Do While rel < 0
		rel = rel + 360
	Loop
	Do While rel >= 360
		rel = rel - 360
	Loop
	Dim best As Int = -1
	Dim bestD As Float = 1000
	For i = 0 To slices.Size - 1
		Dim a As List = angles.Get(i)
		Dim sweep As Float = a.Get(1)
		If sweep <= 0 Then Continue
		Dim start As Float = a.Get(0) + 90
		Dim mid As Float = start + sweep / 2
		Dim d As Float = Abs(rel - mid)
		If d > 180 Then d = 360 - d
		If d <= sweep / 2 + mPadding / 2 And d < bestD Then
			bestD = d
			best = i
		End If
	Next
	Return best
End Sub

'-------------------------------------------------------------------------------------------------
' Animation
'-------------------------------------------------------------------------------------------------

Private Sub PlayEntrance
	If mDisposed Then Return
	mPlayToken = mPlayToken + 1
	visibility.StopWatching
	If mAnimated = False Or MUNative.IsReducedMotion Then
		mEnter = 1
		UpdateCenter
		Render
		Return
	End If
	enterClock.Cancel
	mEnter = 0
	UpdateCenter
	Render
	visibility.Watch(mBase)
End Sub

'The chart is on screen: play the entrance.
Private Sub visible_Seen
	If mDisposed Then Return
	enterClock.Start(MUNative.Duration(1100), 0)
End Sub

Private Sub enter_Frame (Fraction As Float)
	Dim t0 As Long = DateTime.Now
	If mFrames = 0 Then mRenderMs = 0
	mEnter = Fraction
	UpdateCenter
	Render
	mFrames = mFrames + 1
	mRenderMs = mRenderMs + (DateTime.Now - t0)
	If Fraction >= 1 Then
		Log("MUCHART donut entrance frames=" & mFrames & " render=" & NumberFormat2(mRenderMs / mFrames, 1, 1, 1, False) & "ms/frame")
		mFrames = 0
	End If
End Sub

Private Sub morph_Frame (Fraction As Float)
	mMorph = MUChartKit.Ease(Fraction)
	If Fraction >= 1 Then
		mMorph = 1
		For Each s As Map In slices
			s.Put("source", s.Get("target"))
			s.Put("visFrom", s.Get("visTo"))
		Next
		mGaugeFrom = mGaugeTo
		StyleLegend
		BuildProxies
		MUNative.SetContentDescription(picture, Summary)
	End If
	UpdateCenter
	Render
End Sub

'-------------------------------------------------------------------------------------------------
' Drawing
'-------------------------------------------------------------------------------------------------

Private Sub Push
	cv.Present(picture)
End Sub

Private Sub Render
	If mDisposed Or cv.IsInitialized = False Or cv.IsReady = False Then Return
	cv.Clear
	If mKind = "gauge" Then
		RenderGauge
	Else
		RenderSlices
	End If
	Push
End Sub

Private Sub RenderGauge
	Dim e As Float = MUChartKit.Ease(mEnter)
	Dim r As Float = outerR - ringW / 2
	Dim startDeg As Float = 135
	Dim span As Float = 270
	cv.ArcStroke(cx, cy, r, startDeg, span, colTrack, ringW, True)
	Dim fraction As Double = DisplayedGauge / mMax
	Dim sweep As Float = span * Max(0, Min(1, fraction)) * e
	If sweep > 0.5 Then cv.ArcStroke(cx, cy, r, startDeg, sweep, SliceColor(0), ringW, True)
End Sub

Private Sub RenderSlices
	Dim n As Int = slices.Size
	If n = 0 Then
		If innerR > 0 Then
			cv.ArcStroke(cx, cy, (outerR + innerR) / 2, 0, 359.9, colTrack, outerR - innerR, False)
		Else
			cv.RingSegment(cx, cy, outerR, 0, 0, 359.9, colTrack)
		End If
		Return
	End If
	Dim angles As List = ComputeAngles(False)
	Dim e As Float = MUChartKit.Ease(mEnter)
	Dim limit As Float = 360 * e
	Dim settled As Boolean = mEnter >= 1
	Dim pop As Float = MUChartKit.Dp(6)
	For i = 0 To n - 1
		Dim a As List = angles.Get(i)
		Dim start As Float = a.Get(0)
		Dim sweep As Float = a.Get(1)
		Dim offset As Float = a.Get(2)
		If sweep <= 0 Then Continue
		Dim shown As Float = sweep
		If settled = False Then shown = Min(sweep, limit - offset)
		If shown <= 0.05 Then Continue
		Dim c As Int = SliceColor(i)
		If mSelected >= 0 And mSelected <> i Then c = MUTheme.WithAlpha(c, 0.45)
		Dim ox As Float = 0
		Dim oy As Float = 0
		If i = mSelected And settled Then
			Dim mid As Float = start + sweep / 2
			ox = CosD(mid) * pop
			oy = SinD(mid) * pop
		End If
		cv.RingSegment(cx + ox, cy + oy, outerR, innerR, start, shown, c)
		If mShowLabels And settled And sweep >= 22 Then
			'The text is chosen against the color the slice really has (a dimmed slice is paler).
			Dim base As Int = SliceColor(i)
			If mSelected >= 0 And mSelected <> i Then base = MUTheme.Blend(base, colCard, 0.45)
			Dim ink As Int = 0xFFFFFFFF
			If MUTheme.Contrast(0xFF0A0A0A, base) > MUTheme.Contrast(0xFFFFFFFF, base) Then ink = 0xFF0A0A0A
			Dim midAngle As Float = start + sweep / 2
			Dim rr As Float = (outerR + innerR) / 2
			If innerR = 0 Then rr = outerR * 0.62
			Dim fraction As Double = sweepShare(i)
			Dim fontPx As Float = MUChartKit.Sp(12)
			cv.DrawText(MUChartKit.FormatValue(fraction * 100, "0", False) & "%", cx + ox + CosD(midAngle) * rr, cy + oy + SinD(midAngle) * rr + fontPx * 0.36, fontPx, 500, "center", ink)
		End If
	Next
End Sub

'Share of the whole (0 to 1) of a slice at the values on screen.
Private Sub sweepShare (Index As Int) As Double
	Dim total As Double = 0
	Dim mine As Double = 0
	For i = 0 To slices.Size - 1
		Dim s As Map = slices.Get(i)
		Dim v As Double = DisplayedValue(s) * DisplayedVisibility(s)
		total = total + v
		If i = Index Then mine = v
	Next
	If total <= 0 Then Return 0
	Return mine / total
End Sub

'-------------------------------------------------------------------------------------------------
' Center text and callout
'-------------------------------------------------------------------------------------------------

Private Sub UpdateCenter
	If centerValue.IsInitialized = False Then Return
	If mKind = "pie" Then
		centerValue.Visible = False
		centerCaption.Visible = False
		Return
	End If
	centerValue.Visible = True
	Dim caption As String = mCenterLabel
	Dim bigText As String
	If mKind = "gauge" Then
		Dim shownValue As Double = DisplayedGauge
		If mEnter < 1 Then shownValue = shownValue * MUChartKit.Ease(mEnter)
		bigText = Fmt(shownValue)
		If mFormat = "" Then bigText = MUChartKit.FormatValue(shownValue, "0", False)
	Else
		If mSelected >= 0 And mSelected < slices.Size Then
			Dim s As Map = slices.Get(mSelected)
			bigText = Fmt(SliceValue(mSelected))
			Dim total As Double = TotalTarget
			caption = s.Get("name")
			If total > 0 Then caption = caption & " - " & PercentText(SliceValue(mSelected) / total)
		Else
			Dim shownTotal As Double = TotalTarget
			If mEnter < 1 Then shownTotal = shownTotal * MUChartKit.Ease(mEnter)
			bigText = Fmt(shownTotal)
			If mFormat = "" Then bigText = MUChartKit.FormatValue(shownTotal, "#,##0.##", mCompact)
			If mCenterValue <> "" Then bigText = mCenterValue
		End If
	End If
	centerValue.Text = bigText
	centerCaption.Text = caption
	centerCaption.Visible = caption <> ""
	Dim inner As Float = innerR
	If inner < MUChartKit.Dp(28) Then
		centerValue.Visible = False
		centerCaption.Visible = False
		Return
	End If
	Dim sizeSp As Float = Min(28, Max(14, inner * 0.55 / MUChartKit.Sp(1)))
	centerValue.Font = MUTheme.Font(sizeSp, 600)
	centerValue.TextColor = colText
	centerCaption.TextColor = colMuted
	Dim width As Float = inner * 1.7
	Dim areaH As Float = surfaceH - legendHeight
	Dim vh As Float = MUChartKit.Sp(sizeSp) * 1.25
	Dim ch As Float = IIf(caption <> "", MUChartKit.Dp(18), 0)
	Dim top As Float = cy - (vh + ch) / 2
	centerValue.SetLayoutAnimated(0, cx - width / 2, top, width, vh)
	centerCaption.SetLayoutAnimated(0, cx - width / 2, top + vh - MUChartKit.Dp(2), width, MUChartKit.Dp(20))
End Sub

'A pie has no center, so the selected slice is described in a small card beside it.
Private Sub UpdateTip
	If tip.IsInitialized Then tip.RemoveViewFromParent
	If mKind <> "pie" Or mSelected < 0 Or mSelected >= slices.Size Or cv.IsInitialized = False Then Return
	Dim s As Map = slices.Get(mSelected)
	Dim total As Double = TotalTarget
	Dim padding As Int = 10dip
	tip = xui.CreatePanel("")
	tip.SetColorAndBorder(colCard, 1dip, colBorder, MUTheme.ControlRadius + 2dip)
	Dim nameLbl As B4XView = MakeLabel(500, 12, "LEFT")
	nameLbl.Text = s.Get("name")
	nameLbl.TextColor = colText
	Dim valueText As String = Fmt(SliceValue(mSelected))
	If total > 0 Then valueText = valueText & "  " & PercentText(SliceValue(mSelected) / total)
	Dim valueLbl As B4XView = MakeLabel(400, 12, "LEFT")
	valueLbl.Text = valueText
	valueLbl.TextColor = colMuted
	Dim sp12 As Float = MUChartKit.Sp(12)
	Dim w As Float = Max(cv.TextWidth(s.Get("name"), sp12, 500), cv.TextWidth(valueText, sp12, 400)) + padding * 2
	Dim h As Int = padding * 2 + 36dip
	mBase.AddView(tip, 0, 0, w, h)
	tip.AddView(nameLbl, padding, padding - 2dip, w - padding * 2, 20dip)
	tip.AddView(valueLbl, padding, padding + 16dip, w - padding * 2, 20dip)
	MUNative.SetDecorative(tip)
	MUNative.SetDecorative(nameLbl)
	MUNative.SetDecorative(valueLbl)
	Dim angles As List = ComputeAngles(True)
	Dim a As List = angles.Get(mSelected)
	Dim mid As Float = a.Get(0) + a.Get(1) / 2
	Dim px As Float = cx + CosD(mid) * (outerR + MUChartKit.Dp(10))
	Dim py As Float = cy + SinD(mid) * (outerR + MUChartKit.Dp(10))
	Dim left As Float = px
	If CosD(mid) < 0 Then left = px - w
	Dim top As Float = py - h / 2
	left = Max(0, Min(surfaceW - w, left))
	top = Max(0, Min(surfaceH - legendHeight - h, top))
	tip.SetLayoutAnimated(0, left, top, w, h)
	tip.Alpha = 0
	tip.SetAlphaAnimated(MUNative.Duration(120), 1)
End Sub

'-------------------------------------------------------------------------------------------------
' Touch
'-------------------------------------------------------------------------------------------------

Private Sub hit_Touch (Action As Int, X As Float, Y As Float)
	Select Action
		Case 0
			touchDownX = X
			touchDownY = Y
		Case 1
			If Abs(X - touchDownX) < MUChartKit.Dp(10) And Abs(Y - touchDownY) < MUChartKit.Dp(10) And mKind <> "gauge" Then
				Dim idx As Int = SliceAt(X, Y)
				If idx = mSelected Then SelectInternal(-1, False) Else SelectInternal(idx, True)
			End If
	End Select
End Sub
