B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Kind, DisplayName: Default kind, FieldType: String, DefaultValue: area, List: area|line|bar
#DesignerProperty: Key: Stacked, DisplayName: Stacked, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Smooth, DisplayName: Smooth curves, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: ShowDots, DisplayName: Show dots, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: ShowGrid, DisplayName: Show grid, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: ShowAxes, DisplayName: Show axes, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: ShowLegend, DisplayName: Show legend, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Animated, DisplayName: Animated, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Title, DisplayName: Title (for screen readers), FieldType: String, DefaultValue: Chart
#Event: PointSelected (Index As Int, Category As String)

'ModernUI chart for categories over a scale: bars, lines and areas, alone or mixed, stacked or side by side, in
'the style of the ReUI (shadcn) charts: dashed grid, soft gradient under the lines, rounded bars, a tooltip card
'and a legend that shows and hides series. It animates in when it scrolls into view and morphs when the values
'change. Touch or drag to read values (a screen reader gets one stop per category). Colors follow the theme and
'always keep 3:1 contrast, see MUTheme.ChartColor.
'  chart.SetCategories(Array As String("Jan", "Feb", "Mar"))
'  chart.AddSeries("Desktop", Array As Double(186, 305, 237))
'  chart.AddSeries2("Mobile", Array As Double(80, 200, 120), "line", 0)
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEvent As String
	Private picture, gridPicture, proxies, hit, tip As B4XView
	Private pictureJo, gridJo As JavaObject
	Private cv, cvGrid As MUCanvas
	Private enterClock, morphClock As MUTween
	Private visibility As MUVisibility
	Private cats As List
	Private series As List
	Private legendKit As MULegend
	Private tipDots, tipNames, tipValues As List
	Private mKind As String = "area"
	Private mStacked, mSmooth, mShowDots, mShowGrid, mShowAxes, mShowLegend, mAnimated As Boolean
	Private mTitle As String = "Chart"
	Private mYFormat As String
	Private mCompact As Boolean
	Private mHasFixed As Boolean
	Private mFixedMin, mFixedMax As Double
	Private mSelected As Int = -1
	Private mEnter As Float = 1
	Private mMorph As Float = 1
	Private mDisposed, mRefreshQueued As Boolean
	Private mPlayToken As Int
	Private plotL, plotT, plotR, plotB, legendHeight As Float
	Private labelWidth, xInset As Float
	Private srcMin, srcMax, tgtMin, tgtMax, tgtStep As Double
	Private hasBars As Boolean
	Private touchX, touchY As Float
	Private scrubbing As Boolean
	Private colBorder, colMuted, colCard, colText, colStrip As Int
	Private surfaceW, surfaceH As Int
	Private mShowX, mShowY, mVGrid, mValueLabels, mBarGradient, mSignColors, mHasRef, mMono, mAreaOpacitySet As Boolean
	Private mBarStyle As String = "rounded"
	Private mYSide As String = "left"
	Private mTipStyle As String = "card"
	Private mGradTop, mGradBottom, mPosColor, mNegColor As Int
	Private mRef As Double
	Private mLineWidth As Float = 2
	Private mAreaOpacity As Float = 1
	Private mXEvery As Int
	Private mFit, mLog, mLog2, mHasRight, mGlowSet As Boolean
	Private mGlow As Float
	Private mY2Format As String
	Private src2Min, src2Max, tgt2Min, tgt2Max, tgt2Step, cur2Min, cur2Max As Double
	Private groupNames, groupSizes As List
	Private label2Width As Float
	Private mFrames As Int
	Private gridKey As String
	Private gridVersion As Int
	Private widestX As Float
	Private mFrameStart, mRenderMs As Long
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
	cats.Initialize
	series.Initialize
	legendKit.Initialize(Me, "legend")
	groupNames.Initialize
	groupSizes.Initialize
	tipDots.Initialize
	tipNames.Initialize
	tipValues.Initialize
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
	mStacked = Props.GetDefault("Stacked", mStacked)
	mSmooth = Props.GetDefault("Smooth", True)
	mShowDots = Props.GetDefault("ShowDots", mShowDots)
	mShowGrid = Props.GetDefault("ShowGrid", True)
	mShowAxes = Props.GetDefault("ShowAxes", True)
	mShowX = mShowAxes
	mShowY = mShowAxes
	mShowLegend = Props.GetDefault("ShowLegend", True)
	mAnimated = Props.GetDefault("Animated", True)
	mTitle = Props.GetDefault("Title", mTitle)
	mBase.Color = xui.Color_Transparent
	'Two layers: the axes and the grid (drawn again only when the scale or the selection changes) under the data
	'(drawn on every animation frame), so a frame only pays for what moves.
	Dim gv As ImageView
	gv.Initialize("")
	gridPicture = gv
	gridJo = gv
	mBase.AddView(gridPicture, 0, 0, 1dip, 1dip)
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
	colBorder = MUTheme.GetColor(MUTheme.BORDER)
	colMuted = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	colCard = MUTheme.GetColor(MUTheme.CARD)
	colText = MUTheme.GetColor(MUTheme.FOREGROUND)
	colStrip = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.MUTED), IIf(MUTheme.IsDark, 0.9, 0.7))
End Sub

Private Sub NormalizeKind (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "bar", "line", "area"
			Return v
	End Select
	Log("MUChart: unknown kind '" & Value & "', using area.")
	Return "area"
End Sub

'-------------------------------------------------------------------------------------------------
' Data
'-------------------------------------------------------------------------------------------------

'The labels of the horizontal axis, one per point.
Public Sub SetCategories (Categories() As String)
	cats.Clear
	For Each c As String In Categories
		cats.Add(c)
	Next
	mSelected = -1
	RequestRefresh
End Sub

'Adds a series of the default Kind. Values has one number per category. Returns its index.
Public Sub AddSeries (Name As String, Values() As Double) As Int
	Return AddSeries2(Name, Values, mKind, 0)
End Sub

'Adds a series: Kind is bar, line or area; Color 0 uses the palette (MUTheme.ChartColor). Returns its index.
Public Sub AddSeries2 (Name As String, Values() As Double, Kind As String, Color As Int) As Int
	Dim s As Map
	s.Initialize
	s.Put("name", Name)
	s.Put("target", CopyValues(Values))
	s.Put("source", CopyValues(Values))
	s.Put("kind", NormalizeKind(Kind))
	s.Put("color", Color)
	s.Put("visFrom", 1.0)
	s.Put("visTo", 1.0)
	s.Put("axis", 0)
	series.Add(s)
	RequestRefresh
	Return series.Size - 1
End Sub

Private Sub CopyValues (Values() As Double) As Double()
	Dim copy(Values.Length) As Double
	For i = 0 To Values.Length - 1
		copy(i) = Values(i)
	Next
	Return copy
End Sub

'Replaces the values of a series. The bars grow or shrink and the lines move to the new values, and the axis
'scales with them.
Public Sub SetValues (SeriesIndex As Int, Values() As Double)
	If SeriesIndex < 0 Or SeriesIndex >= series.Size Then
		Log("MUChart.SetValues: no series " & SeriesIndex)
		Return
	End If
	StartMorph(SeriesIndex, Values)
End Sub

'Replaces the values of every series at once (one array per series) and morphs them together.
Public Sub SetAllValues (Values As List)
	For i = 0 To Min(Values.Size, series.Size) - 1
		Dim v() As Double = Values.Get(i)
		SnapshotSource(i)
		Dim s As Map = series.Get(i)
		s.Put("target", CopyValues(v))
	Next
	BeginMorph
End Sub

Private Sub StartMorph (SeriesIndex As Int, Values() As Double)
	SnapshotSource(SeriesIndex)
	Dim s As Map = series.Get(SeriesIndex)
	s.Put("target", CopyValues(Values))
	BeginMorph
End Sub

'Keeps what is on screen as the starting point of the next morph.
Private Sub SnapshotSource (SeriesIndex As Int)
	Dim s As Map = series.Get(SeriesIndex)
	Dim v() As Double = DisplayedValues(s)
	s.Put("source", v)
	s.Put("visFrom", DisplayedVisibility(s))
End Sub

Private Sub BeginMorph
	If cv.IsInitialized = False Then
		'Not on screen yet: nothing to morph from, the entrance animation is the only one.
		For Each s As Map In series
			s.Put("source", CopyValues(s.Get("target")))
			s.Put("visFrom", s.Get("visTo"))
		Next
		mMorph = 1
		RecomputeScales
		RequestRefresh
		Return
	End If
	For Each s As Map In series
		Dim src() As Double = s.Get("source")
		Dim tg() As Double = s.Get("target")
		If src.Length <> tg.Length Then s.Put("source", CopyValues(tg))
	Next
	mMorph = 0
	RecomputeScales
	Dim duration As Int = IIf(mAnimated, MUNative.Duration(650), 0)
	morphClock.Start(duration, 0)
	RequestRefresh
End Sub

'Shows or hides a series (the legend does the same when tapped).
Public Sub SetSeriesVisible (SeriesIndex As Int, Visible As Boolean)
	If SeriesIndex < 0 Or SeriesIndex >= series.Size Then Return
	Dim s As Map = series.Get(SeriesIndex)
	Dim wanted As Float = IIf(Visible, 1, 0)
	Dim current As Float = s.Get("visTo")
	If current = wanted Then Return
	SnapshotSource(SeriesIndex)
	s.Put("visTo", wanted)
	BeginMorph
End Sub

Public Sub ToggleSeries (SeriesIndex As Int)
	If SeriesIndex < 0 Or SeriesIndex >= series.Size Then Return
	Dim s As Map = series.Get(SeriesIndex)
	Dim current As Float = s.Get("visTo")
	SetSeriesVisible(SeriesIndex, current < 0.5)
End Sub

Public Sub IsSeriesVisible (SeriesIndex As Int) As Boolean
	If SeriesIndex < 0 Or SeriesIndex >= series.Size Then Return False
	Dim s As Map = series.Get(SeriesIndex)
	Dim current As Float = s.Get("visTo")
	Return current >= 0.5
End Sub

'Removes every series and category.
Public Sub Clear
	series.Clear
	cats.Clear
	mSelected = -1
	RequestRefresh
End Sub

Public Sub getSeriesCount As Int
	Return series.Size
End Sub

Public Sub getCategoryCount As Int
	Return cats.Size
End Sub

'Value of a series at a point (the target of the last SetValues).
Public Sub ValueAt (SeriesIndex As Int, Index As Int) As Double
	If SeriesIndex < 0 Or SeriesIndex >= series.Size Then Return 0
	Dim s As Map = series.Get(SeriesIndex)
	Dim v() As Double = s.Get("target")
	If Index < 0 Or Index >= v.Length Then Return 0
	Return v(Index)
End Sub

'Fixes the range of the vertical axis instead of fitting it to the data. Call AutoRange to go back.
Public Sub SetYRange (MinValue As Double, MaxValue As Double)
	mHasFixed = True
	mFixedMin = MinValue
	mFixedMax = MaxValue
	RecomputeScales
	RequestRefresh
End Sub

Public Sub AutoRange
	mHasFixed = False
	RecomputeScales
	RequestRefresh
End Sub

'Number format of the values on the axis and in the tooltip, for example "$#,##0", "0.0%" or "#,##0 ms".
Public Sub setYFormat (Value As String)
	mYFormat = Value
	RequestRefresh
End Sub

Public Sub getYFormat As String
	Return mYFormat
End Sub

'Shortens the numbers on the axis (1.2K, 3M).
Public Sub setCompact (Value As Boolean)
	mCompact = Value
	RequestRefresh
End Sub

Public Sub getCompact As Boolean
	Return mCompact
End Sub

Public Sub setKind (Value As String)
	mKind = NormalizeKind(Value)
End Sub

Public Sub getKind As String
	Return mKind
End Sub

Public Sub setStacked (Value As Boolean)
	mStacked = Value
	If mBase.IsInitialized Then BeginMorph
End Sub

Public Sub getStacked As Boolean
	Return mStacked
End Sub

Public Sub setSmooth (Value As Boolean)
	mSmooth = Value
	RequestRefresh
End Sub

Public Sub getSmooth As Boolean
	Return mSmooth
End Sub

Public Sub setShowDots (Value As Boolean)
	mShowDots = Value
	RequestRefresh
End Sub

Public Sub getShowDots As Boolean
	Return mShowDots
End Sub

Public Sub setShowGrid (Value As Boolean)
	mShowGrid = Value
	RequestRefresh
End Sub

Public Sub getShowGrid As Boolean
	Return mShowGrid
End Sub

Public Sub setShowAxes (Value As Boolean)
	mShowAxes = Value
	mShowX = Value
	mShowY = Value
	RequestRefresh
End Sub

Public Sub getShowAxes As Boolean
	Return mShowAxes
End Sub

'The vertical axis fits the data instead of starting at 0, so a bar or an area that moves little still shows its
'ups and downs (a trend card). The area then fades toward the bottom of the chart.
Public Sub setFitToData (Value As Boolean)
	mFit = Value
	If mBase.IsInitialized Then BeginMorph
End Sub

Public Sub getFitToData As Boolean
	Return mFit
End Sub

'The labels of the horizontal axis only (ShowAxes sets both axes).
Public Sub setShowXAxis (Value As Boolean)
	mShowX = Value
	RequestRefresh
End Sub

Public Sub getShowXAxis As Boolean
	Return mShowX
End Sub

'The numbers of the vertical axis only.
Public Sub setShowYAxis (Value As Boolean)
	mShowY = Value
	RequestRefresh
End Sub

Public Sub getShowYAxis As Boolean
	Return mShowY
End Sub

'Where the numbers of the vertical axis go: "left" (default) or "right".
Public Sub setYAxisSide (Value As String)
	If Value.ToLowerCase = "right" Then mYSide = "right" Else mYSide = "left"
	RequestRefresh
End Sub

Public Sub getYAxisSide As String
	Return mYSide
End Sub

'Dashed vertical lines at every label of the horizontal axis.
Public Sub setShowVGrid (Value As Boolean)
	mVGrid = Value
	RequestRefresh
End Sub

Public Sub getShowVGrid As Boolean
	Return mVGrid
End Sub

'Axis numbers and labels in a monospace font (the look of many dashboards).
Public Sub setMonoLabels (Value As Boolean)
	mMono = Value
	RequestRefresh
End Sub

Public Sub getMonoLabels As Boolean
	Return mMono
End Sub

'Shape of the bars: "rounded" (rounded top, default) or "pill" (rounded at both ends).
Public Sub setBarStyle (Value As String)
	If Value.ToLowerCase = "pill" Then mBarStyle = "pill" Else mBarStyle = "rounded"
	RequestRefresh
End Sub

Public Sub getBarStyle As String
	Return mBarStyle
End Sub

'Bars filled with a vertical gradient. With colors 0 the gradient goes from the color of the series to a lighter
'one at the top (a bar from top color to bottom color when you give both). Works on bars that are not stacked.
Public Sub SetBarGradient (Enabled As Boolean, TopColor As Int, BottomColor As Int)
	mBarGradient = Enabled
	mGradTop = TopColor
	mGradBottom = BottomColor
	RequestRefresh
End Sub

'One color for the positive values of a bar and another for the negative ones (green and red in a profit chart).
Public Sub SetSignColors (PositiveColor As Int, NegativeColor As Int)
	mSignColors = True
	mPosColor = PositiveColor
	mNegColor = NegativeColor
	RequestRefresh
End Sub

Public Sub ClearSignColors
	mSignColors = False
	RequestRefresh
End Sub

'The value written on a small badge above every bar (when they are wide enough to take it).
Public Sub setShowValueLabels (Value As Boolean)
	mValueLabels = Value
	RequestRefresh
End Sub

Public Sub getShowValueLabels As Boolean
	Return mValueLabels
End Sub

'A dashed horizontal line at a value (a goal, an average).
Public Sub SetReferenceLine (Value As Double)
	mHasRef = True
	mRef = Value
	RecomputeScales
	RequestRefresh
End Sub

Public Sub ClearReferenceLine
	mHasRef = False
	RequestRefresh
End Sub

'Thickness of the lines in dip. Default 2.
Public Sub setLineWidth (Value As Float)
	mLineWidth = Max(0.5, Min(8, Value))
	Render
End Sub

Public Sub getLineWidth As Float
	Return mLineWidth
End Sub

'How strong the gradient under a line is, from 0 (none) to 1 (default); above 1 it is stronger.
Public Sub setAreaOpacity (Value As Float)
	mAreaOpacity = Max(0, Min(2, Value))
	mAreaOpacitySet = True
	Render
End Sub

Public Sub getAreaOpacity As Float
	Return mAreaOpacity
End Sub

'"card" (default: a card with the values of every series) or "badge" (a dark pill above the point with the value
'and the category, like the tooltip of many dashboards).
Public Sub setTooltipStyle (Value As String)
	If Value.ToLowerCase = "badge" Then mTipStyle = "badge" Else mTipStyle = "card"
	RequestRefresh
End Sub

Public Sub getTooltipStyle As String
	Return mTipStyle
End Sub

'Shows one label in every N (0 is automatic).
Public Sub setXLabelEvery (Value As Int)
	mXEvery = Max(0, Value)
	gridVersion = gridVersion + 1
	RequestRefresh
End Sub

Public Sub getXLabelEvery As Int
	Return mXEvery
End Sub

'"linear" (default) or "log": the vertical axis grows by powers of 10 (1, 10, 100, 1K...), so values that differ by
'orders of magnitude (revenue from $1 to $1B) all stay readable. Values of 0 or less sit on the bottom line. Bars start
'at the bottom of the axis and stacking is not used in a log chart.
Public Sub setYScale (Value As String)
	mLog = (Value.ToLowerCase = "log")
	If mBase.IsInitialized Then BeginMorph
End Sub

Public Sub getYScale As String
	If mLog Then Return "log"
	Return "linear"
End Sub

'Puts a series on the left axis ("left", default) or on a second vertical axis on the right ("right") with its own
'scale, for two measures with different units (revenue and orders). Use lines or areas on the right axis; bars belong
'to the left one. Stacking across the two axes is not meaningful.
Public Sub SetSeriesAxis (SeriesIndex As Int, Axis As String)
	If SeriesIndex < 0 Or SeriesIndex >= series.Size Then Return
	Dim s As Map = series.Get(SeriesIndex)
	If Axis.ToLowerCase = "right" Then s.Put("axis", 1) Else s.Put("axis", 0)
	RecomputeScales
	gridVersion = gridVersion + 1
	RequestRefresh
End Sub

'Number format of the second vertical axis (default: the same as YFormat).
'"linear" (default) or "log" for the second vertical axis (see YScale).
Public Sub setY2Scale (Value As String)
	mLog2 = (Value.ToLowerCase = "log")
	If mBase.IsInitialized Then BeginMorph
End Sub

Public Sub getY2Scale As String
	If mLog2 Then Return "log"
	Return "linear"
End Sub

Public Sub setY2Format (Value As String)
	mY2Format = Value
	gridVersion = gridVersion + 1
	RequestRefresh
End Sub

Public Sub getY2Format As String
	Return mY2Format
End Sub

'A second row of labels under the horizontal axis that groups the categories: Names has the name of each group and
'Sizes how many categories it covers (weeks over days: Array("Week 36", "Week 37"), Array(5, 5)). Thin dashed lines
'separate the groups.
Public Sub SetCategoryGroups (Names() As String, Sizes() As Int)
	groupNames.Clear
	groupSizes.Clear
	For i = 0 To Min(Names.Length, Sizes.Length) - 1
		groupNames.Add(Names(i))
		groupSizes.Add(Sizes(i))
	Next
	gridVersion = gridVersion + 1
	RequestRefresh
End Sub

Public Sub ClearCategoryGroups
	groupNames.Clear
	groupSizes.Clear
	gridVersion = gridVersion + 1
	RequestRefresh
End Sub

'A soft halo behind the lines, from 0 (none, default) to 1 (strong): the neon look.
Public Sub setGlow (Value As Float)
	mGlow = Max(0, Min(1, Value))
	Render
End Sub

Public Sub getGlow As Float
	Return mGlow
End Sub

'Value of the right axis seen from the left axis (so every series can be drawn with one scale).
Private Sub RightToLeft (Value As Double, MinV As Double, MaxV As Double) As Double
	Dim f As Double = RightFrac(Value, cur2Min, cur2Max)
	If mLog Then
		Dim la As Double = Logarithm(Max(MinV, 0.0000001), 10)
		Dim lb As Double = Logarithm(Max(MaxV, 0.0000001), 10)
		Return Power(10, la + f * (lb - la))
	End If
	Return MinV + f * (MaxV - MinV)
End Sub

'Where a value sits on the right axis, from 0 (bottom) to 1 (top), on a linear or a log scale.
Private Sub RightFrac (Value As Double, LowV As Double, HighV As Double) As Double
	If mLog2 Then
		Dim la As Double = Logarithm(Max(LowV, 0.0000001), 10)
		Dim lb As Double = Logarithm(Max(HighV, 0.0000001), 10)
		If lb - la = 0 Then Return 0
		Return (Logarithm(Max(Value, LowV), 10) - la) / (lb - la)
	End If
	Return (Value - LowV) / Math2Span(HighV - LowV)
End Sub

Private Sub IsLog (Axis As Int) As Boolean
	If Axis = 1 Then Return mLog2
	Return mLog
End Sub

Private Sub ScaleLerp2 (A As Double, B As Double, T As Double) As Double
	If mLog2 And A > 0 And B > 0 Then Return Power(10, MUChartKit.Lerp(Logarithm(A, 10), Logarithm(B, 10), T))
	Return MUChartKit.Lerp(A, B, T)
End Sub

Private Sub Math2Span (Value As Double) As Double
	If Abs(Value) < 0.0000001 Then Return 1
	Return Value
End Sub

'Interpolates the ends of an axis (in the log space when the scale is log, so the decades slide evenly).
Private Sub ScaleLerp (A As Double, B As Double, T As Double) As Double
	If mLog And A > 0 And B > 0 Then Return Power(10, MUChartKit.Lerp(Logarithm(A, 10), Logarithm(B, 10), T))
	Return MUChartKit.Lerp(A, B, T)
End Sub

Private Sub NextTick2 (V As Double) As Double
	If mLog2 Then Return V * 10
	Return V + tgt2Step
End Sub

Private Sub TickTolerance2 As Double
	If mLog2 Then Return tgt2Max * 0.0001
	Return tgt2Step * 0.001
End Sub

Private Sub NextTick (V As Double, StepV As Double) As Double
	If mLog Then Return V * 10
	Return V + StepV
End Sub

Private Sub TickTolerance (StepV As Double, MaxV As Double) As Double
	If mLog Then Return MaxV * 0.0001
	Return StepV * 0.001
End Sub

'Sets several options at once, in the look of a kind of chart:
'  "minimal": no axes, no grid, no legend: just the line and its gradient (a metric card).
'  "clean": a badge tooltip, dashed vertical lines and a quiet axis (a sales report).
'  "pills": bars rounded at both ends with a gradient and monospace labels (an activity widget).
'  "default": back to the standard look.
Public Sub UseStyle (Name As String)
	mShowAxes = True
	mShowX = True
	mShowY = True
	mShowGrid = True
	mShowLegend = True
	mVGrid = False
	mMono = False
	mBarStyle = "rounded"
	mBarGradient = False
	mTipStyle = "card"
	mAreaOpacity = 1
	mFit = False
	Select Name.ToLowerCase
		Case "minimal"
			mShowAxes = False
			mShowX = False
			mShowY = False
			mShowGrid = False
			mShowLegend = False
			mFit = True
		Case "clean"
			mFit = True
			mTipStyle = "badge"
			mVGrid = True
			mShowLegend = False
			mMono = True
		Case "pills"
			mBarStyle = "pill"
			mBarGradient = True
			mMono = True
		Case "default"
		Case Else
			Log("MUChart.UseStyle: unknown style '" & Name & "', use default, minimal, clean or pills.")
	End Select
	gridVersion = gridVersion + 1
	RequestRefresh
End Sub

Public Sub setShowLegend (Value As Boolean)
	mShowLegend = Value
	RequestRefresh
End Sub

Public Sub getShowLegend As Boolean
	Return mShowLegend
End Sub

Public Sub setAnimated (Value As Boolean)
	mAnimated = Value
End Sub

Public Sub getAnimated As Boolean
	Return mAnimated
End Sub

'What a screen reader announces first, followed by the figures. Default: Chart.
Public Sub setTitle (Value As String)
	mTitle = Value
	RequestRefresh
End Sub

Public Sub getTitle As String
	Return mTitle
End Sub

'-------------------------------------------------------------------------------------------------
' Selection
'-------------------------------------------------------------------------------------------------

'Highlights one category and shows its tooltip. PointSelected is raised.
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
	If Index >= cats.Size Then Index = cats.Size - 1
	If Index < -1 Then Index = -1
	Dim appearing As Boolean = mSelected < 0 And Index >= 0
	mSelected = Index
	UpdateTooltip(appearing)
	Render
	If Index >= 0 And Raise Then
		Dim text As String = CategoryDescription(Index)
		MUNative.Announce(mBase, text)
		If MUNative.HasSub(mCallback, mEvent & "_PointSelected", 2) Then
			CallSub3(mCallback, mEvent & "_PointSelected", Index, cats.Get(Index))
		End If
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
	If cv.IsInitialized Then
		cv.Release
		cvGrid.Release
	End If
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub

'-------------------------------------------------------------------------------------------------
' Values on screen
'-------------------------------------------------------------------------------------------------

Private Sub DisplayedVisibility (S As Map) As Float
	Dim a As Float = S.Get("visFrom")
	Dim b As Float = S.Get("visTo")
	Return a + (b - a) * mMorph
End Sub

Private Sub DisplayedValues (S As Map) As Double()
	Dim src() As Double = S.Get("source")
	Dim tg() As Double = S.Get("target")
	Dim v(tg.Length) As Double
	For i = 0 To tg.Length - 1
		Dim a As Double = tg(i)
		If i < src.Length Then a = src(i)
		v(i) = a + (tg(i) - a) * mMorph
	Next
	Return v
End Sub

Private Sub IsStackable (Kind As String) As Boolean
	Return mStacked And Kind <> "line"
End Sub

'Range of the vertical axis for the values at the end (Final = True) or at the start of the current morph.
Private Sub ScaleFor (Final As Boolean, Axis As Int) As Double()
	If mHasFixed And Axis = 0 Then Return MUChartKit.NiceScale(mFixedMin, mFixedMax, 5)
	Dim lo As Double = 0
	Dim hi As Double = 0
	Dim first As Boolean = True
	Dim needZero As Boolean = False
	Dim n As Int = cats.Size
	Dim posBar(n), negBar(n), posArea(n), negArea(n) As Double
	For Each s As Map In series
		Dim seriesAxis As Int = s.Get("axis")
		If seriesAxis <> Axis Then Continue
		Dim kind As String = s.Get("kind")
		If kind <> "line" And mFit = False And IsLog(Axis) = False Then needZero = True
		Dim v() As Double
		Dim vis As Float
		If Final Then
			v = s.Get("target")
			vis = s.Get("visTo")
		Else
			v = s.Get("source")
			vis = s.Get("visFrom")
		End If
		For i = 0 To Min(n, v.Length) - 1
			Dim x As Double = v(i) * vis
			If IsLog(Axis) And x <= 0 Then Continue
			If IsStackable(kind) And IsLog(Axis) = False Then
				If kind = "bar" Then
					If x >= 0 Then posBar(i) = posBar(i) + x Else negBar(i) = negBar(i) + x
				Else
					If x >= 0 Then posArea(i) = posArea(i) + x Else negArea(i) = negArea(i) + x
				End If
			Else
				If first Then
					lo = x
					hi = x
					first = False
				Else
					lo = Min(lo, x)
					hi = Max(hi, x)
				End If
			End If
		Next
	Next
	If mStacked And IsLog(Axis) = False Then
		For i = 0 To n - 1
			If first Then
				lo = negBar(i) + negArea(i)
				hi = posBar(i) + posArea(i)
				first = False
			End If
			lo = Min(lo, Min(negBar(i), negArea(i)))
			hi = Max(hi, Max(posBar(i), posArea(i)))
		Next
	End If
	If mHasRef And Axis = 0 Then
		If first Then
			lo = mRef
			hi = mRef
			first = False
		End If
		lo = Min(lo, mRef)
		hi = Max(hi, mRef)
	End If
	If needZero Then
		lo = Min(lo, 0)
		hi = Max(hi, 0)
	End If
	If IsLog(Axis) Then
		If first Then
			lo = 1
			hi = 10
		End If
		If lo <= 0 Then lo = hi / 10
		If lo <= 0 Then lo = 1
		Dim decLo As Double = Power(10, Floor(Logarithm(lo, 10) + 0.0000001))
		Dim decHi As Double = Power(10, Ceil(Logarithm(hi, 10) - 0.0000001))
		If decHi <= decLo Then decHi = decLo * 10
		Return Array As Double(decLo, decHi, 0)
	End If
	If first Then
		lo = 0
		hi = 1
	End If
	Return MUChartKit.NiceScale(lo, hi, 5)
End Sub

Private Sub RecomputeScales
	Dim before() As Double = ScaleFor(False, 0)
	Dim after() As Double = ScaleFor(True, 0)
	srcMin = before(0)
	srcMax = before(1)
	tgtMin = after(0)
	tgtMax = after(1)
	tgtStep = after(2)
	mHasRight = False
	For Each s As Map In series
		Dim ax As Int = s.Get("axis")
		If ax = 1 Then mHasRight = True
	Next
	If mHasRight Then
		Dim before2() As Double = ScaleFor(False, 1)
		Dim after2() As Double = ScaleFor(True, 1)
		src2Min = before2(0)
		src2Max = before2(1)
		tgt2Min = after2(0)
		tgt2Max = after2(1)
		tgt2Step = after2(2)
	End If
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
	RecomputeScales
	Rebuild
	If first And series.Size > 0 Then PlayEntrance
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim w As Int = mBase.Width
	Dim h As Int = mBase.Height
	If w < 40 Or h < 40 Then Return
	If cv.IsInitialized = False Or w <> surfaceW Or h <> surfaceH Then
		If cv.IsInitialized Then
			cv.Release
			cvGrid.Release
		End If
		cv.Initialize(w, h)
		cvGrid.Initialize(w, h)
		surfaceW = w
		surfaceH = h
		picture.SetLayoutAnimated(0, 0, 0, w, h)
		picture.SetBitmap(cv.Bitmap)
		gridPicture.SetLayoutAnimated(0, 0, 0, w, h)
		gridPicture.SetBitmap(cvGrid.Bitmap)
	End If
	gridKey = ""
	gridVersion = gridVersion + 1
	hasBars = False
	For Each s As Map In series
		Dim kind As String = s.Get("kind")
		If kind = "bar" Then hasBars = True
	Next
	BuildLegend
	MeasurePlot
	BuildProxies
	hit.SetLayoutAnimated(0, plotL, plotT, plotR - plotL, plotB - plotT + MUChartKit.Dp(24))
	MUNative.SetContentDescription(picture, Summary)
	UpdateTooltip(False)
	Render
End Sub

Private Sub MeasurePlot
	Dim dp8 As Float = MUChartKit.Dp(8)
	Dim w As Float = surfaceW
	Dim h As Float = surfaceH
	Dim axisSize As Float = MUChartKit.Sp(12)
	labelWidth = 0
	xInset = MUChartKit.Dp(10)
	widestX = 0
	If mShowY Then
		Dim tickStep As Double = tgtStep
		Dim v As Double = tgtMin
		Dim guard As Int = 0
		Do While v <= tgtMax + TickTolerance(tickStep, tgtMax) And guard < 40
			labelWidth = Max(labelWidth, cv.TextWidth(MUChartKit.FormatValue(v, mYFormat, mCompact), axisSize, AxisWeight(False)))
			v = NextTick(v, tickStep)
			guard = guard + 1
		Loop
	End If
	label2Width = 0
	If mHasRight And mShowY Then
		Dim v2 As Double = tgt2Min
		Dim guard2 As Int = 0
		Do While v2 <= tgt2Max + TickTolerance2 And guard2 < 40 And (tgt2Step > 0 Or mLog2)
			label2Width = Max(label2Width, cv.TextWidth(MUChartKit.FormatValue(v2, Y2Fmt, mCompact), axisSize, AxisWeight(False)))
			v2 = NextTick2(v2)
			guard2 = guard2 + 1
		Loop
	End If
	If mShowX Then
		For Each c As String In cats
			widestX = Max(widestX, cv.TextWidth(c, axisSize, AxisWeight(False)))
		Next
		xInset = Max(MUChartKit.Dp(10), widestX / 2)
		plotB = h - legendHeight - MUChartKit.Dp(28)
		If groupNames.Size > 0 Then plotB = plotB - MUChartKit.Dp(22)
	Else
		plotB = h - legendHeight - dp8
	End If
	Dim leftPad As Float = dp8
	Dim rightPad As Float = dp8
	If mShowY Then
		If mHasRight Then
			leftPad = labelWidth + dp8 * 1.5
			rightPad = label2Width + dp8 * 1.5
		Else If mYSide = "right" Then
			rightPad = labelWidth + dp8 * 1.5
		Else
			leftPad = labelWidth + dp8 * 1.5
		End If
	End If
	plotL = leftPad
	plotR = w - rightPad
	plotT = dp8 + axisSize / 2
	If plotB < plotT + 20 Then plotB = plotT + 20
End Sub

'Weight code of the axis text: 1 is monospace, 500 is for the selected label, 400 otherwise.
Private Sub AxisWeight (Selected As Boolean) As Int
	If mMono Then Return 1
	If Selected Then Return 500
	Return 400
End Sub

'A value of a series as text, with the number format of the axis the series belongs to.
Private Sub FmtFor (SeriesIndex As Int, Value As Double) As String
	Dim s As Map = series.Get(SeriesIndex)
	Dim ax As Int = s.Get("axis")
	If ax = 1 Then Return MUChartKit.FormatValue(Value, Y2Fmt, False)
	Return Fmt(Value)
End Sub

Private Sub Y2Fmt As String
	If mY2Format <> "" Then Return mY2Format
	Return mYFormat
End Sub

Private Sub BuildLegend
	Dim names As List
	names.Initialize
	If mShowLegend Then
		For Each s As Map In series
			names.Add(s.Get("name"))
		Next
	End If
	legendHeight = legendKit.Build(mBase, surfaceW, surfaceH, names, cv)
	StyleLegend
End Sub

Private Sub StyleLegend
	Dim tints, shown As List
	tints.Initialize
	shown.Initialize
	For i = 0 To series.Size - 1
		Dim s As Map = series.Get(i)
		Dim visibleNow As Float = s.Get("visTo")
		tints.Add(SeriesColor(i))
		shown.Add(visibleNow >= 0.5)
	Next
	legendKit.Restyle(tints, shown)
End Sub

'The legend items are toggles.
Private Sub legend_Toggle (Index As Int)
	ToggleSeries(Index)
End Sub

Private Sub MakeLabel (Weight As Int, Size As Float) As B4XView
	Dim l As Label
	l.Initialize("")
	Dim b As B4XView = l
	b.Font = MUTheme.Font(Size, Weight)
	b.SetTextAlignment("CENTER", "LEFT")
	b.TextColor = colText
	Return b
End Sub

Private Sub SeriesColor (Index As Int) As Int
	Dim s As Map = series.Get(Index)
	Dim c As Int = s.Get("color")
	If c <> 0 Then Return c
	Return MUTheme.ChartColor(Index, series.Size)
End Sub

'-------------------------------------------------------------------------------------------------
' Accessibility
'-------------------------------------------------------------------------------------------------

Private Sub Fmt (Value As Double) As String
	Return MUChartKit.FormatValue(Value, mYFormat, False)
End Sub

Private Sub CategoryDescription (Index As Int) As String
	Dim sb As StringBuilder
	sb.Initialize
	sb.Append(cats.Get(Index))
	For i = 0 To series.Size - 1
		If IsSeriesVisible(i) Then sb.Append(", ").Append(series.Get(i).As(Map).Get("name")).Append(" ").Append(FmtFor(i, ValueAt(i, Index)))
	Next
	Return sb.ToString
End Sub

Private Sub Summary As String
	Dim sb As StringBuilder
	sb.Initialize
	sb.Append(mTitle).Append(". ")
	If series.Size = 0 Or cats.Size = 0 Then
		Return sb.Append("No data.").ToString
	End If
	sb.Append(series.Size).Append(" series, ").Append(cats.Size).Append(" points from ").Append(cats.Get(0)).Append(" to ").Append(cats.Get(cats.Size - 1)).Append(". ")
	For i = 0 To Min(series.Size, 4) - 1
		Dim s As Map = series.Get(i)
		Dim v() As Double = s.Get("target")
		If v.Length = 0 Then Continue
		Dim lowIdx, highIdx As Int
		For k = 1 To v.Length - 1
			If v(k) < v(lowIdx) Then lowIdx = k
			If v(k) > v(highIdx) Then highIdx = k
		Next
		sb.Append(s.Get("name")).Append(": lowest ").Append(FmtFor(i, v(lowIdx))).Append(" in ").Append(cats.Get(Min(lowIdx, cats.Size - 1))).Append(", highest ").Append(FmtFor(i, v(highIdx))).Append(" in ").Append(cats.Get(Min(highIdx, cats.Size - 1))).Append(", last ").Append(FmtFor(i, v(v.Length - 1))).Append(". ")
	Next
	sb.Append("Touch a point to read its values.")
	Return sb.ToString
End Sub

'One transparent stop per category for a screen reader: it reads the values and a double tap selects it.
Private Sub BuildProxies
	proxies.RemoveAllViews
	proxies.SetLayoutAnimated(0, 0, 0, surfaceW, surfaceH)
	Dim n As Int = cats.Size
	If n = 0 Or n > 40 Then Return
	For i = 0 To n - 1
		Dim half As Float = SlotWidth / 2
		Dim p As B4XView = xui.CreatePanel("proxy")
		p.Color = xui.Color_Transparent
		p.Tag = i
		proxies.AddView(p, CatX(i) - half, plotT, SlotWidth, plotB - plotT + MUChartKit.Dp(24))
		MUNative.SetContentDescription(p, CategoryDescription(i))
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

Private Sub SlotWidth As Float
	Dim n As Int = Max(1, cats.Size)
	If hasBars Then Return (plotR - plotL) / n
	If n = 1 Then Return plotR - plotL
	Return (plotR - plotL - 2 * xInset) / (n - 1)
End Sub

Private Sub CatX (Index As Int) As Float
	Dim n As Int = Max(1, cats.Size)
	If hasBars Then Return plotL + (Index + 0.5) * (plotR - plotL) / n
	If n = 1 Then Return (plotL + plotR) / 2
	Return plotL + xInset + Index * (plotR - plotL - 2 * xInset) / (n - 1)
End Sub

Private Sub IndexAt (X As Float) As Int
	Dim n As Int = cats.Size
	If n = 0 Then Return -1
	Dim best As Int = 0
	Dim bestD As Float = 1000000
	For i = 0 To n - 1
		Dim d As Float = Abs(CatX(i) - X)
		If d < bestD Then
			bestD = d
			best = i
		End If
	Next
	Return best
End Sub

'-------------------------------------------------------------------------------------------------
' Entrance
'-------------------------------------------------------------------------------------------------

Private Sub PlayEntrance
	If mDisposed Or series.Size = 0 Then Return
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

'The chart is on screen: play the entrance.
Private Sub visible_Seen
	If mDisposed Then Return
	enterClock.Start(MUNative.Duration(1000), 0)
End Sub

Private Sub enter_Frame (Fraction As Float)
	If mFrames = 0 Then mFrameStart = DateTime.Now
	Dim t0 As Long = DateTime.Now
	mEnter = Fraction
	Render
	mFrames = mFrames + 1
	mRenderMs = mRenderMs + (DateTime.Now - t0)
	If Fraction >= 1 Then
		Log("MUCHART entrance frames=" & mFrames & " wall=" & (DateTime.Now - mFrameStart) & "ms render=" & NumberFormat2(mRenderMs / mFrames, 1, 1, 1, False) & "ms/frame")
		mFrames = 0
		mRenderMs = 0
	End If
End Sub

Private Sub morph_Frame (Fraction As Float)
	mMorph = MUChartKit.Ease(Fraction)
	If Fraction >= 1 Then
		mMorph = 1
		For Each s As Map In series
			s.Put("source", CopyValues(s.Get("target")))
			s.Put("visFrom", s.Get("visTo"))
		Next
		RebuildAfterMorph
		Return
	End If
	Render
End Sub

'At the end of a morph the final values become the start values, so the scales and the legend are refreshed.
Private Sub RebuildAfterMorph
	mMorph = 1
	RecomputeScales
	StyleLegend
	Rebuild
End Sub

'-------------------------------------------------------------------------------------------------
' Drawing
'-------------------------------------------------------------------------------------------------

Private Sub YOf (Value As Double, MinV As Double, MaxV As Double) As Float
	If MaxV - MinV = 0 Then Return plotB
	If mLog Then
		Dim la As Double = Logarithm(Max(MinV, 0.0000001), 10)
		Dim lb As Double = Logarithm(Max(MaxV, 0.0000001), 10)
		If lb - la = 0 Then Return plotB
		Dim lv As Double = Logarithm(Max(Value, MinV), 10)
		Return plotB - (lv - la) / (lb - la) * (plotB - plotT)
	End If
	Return plotB - (Value - MinV) / (MaxV - MinV) * (plotB - plotT)
End Sub

Private Sub Render
	If mDisposed Or cv.IsInitialized = False Or cv.IsReady = False Then Return
	cv.Clear
	Dim n As Int = cats.Size
	Dim sc As Int = series.Size
	If n = 0 Or sc = 0 Then
		If gridKey <> "empty" Then
			cvGrid.Clear
			cvGrid.DrawText("No data", surfaceW / 2, surfaceH / 2, MUChartKit.Sp(14), 400, "center", colMuted)
			cvGrid.Present(gridPicture)
			gridKey = "empty"
		End If
		Push
		Return
	End If
	Dim minV As Double = ScaleLerp(srcMin, tgtMin, mMorph)
	Dim maxV As Double = ScaleLerp(srcMax, tgtMax, mMorph)
	If maxV - minV < 0.0000001 Then maxV = minV + 1
	cur2Min = ScaleLerp2(src2Min, tgt2Min, mMorph)
	cur2Max = ScaleLerp2(src2Max, tgt2Max, mMorph)
	If cur2Max - cur2Min < 0.0000001 Then cur2Max = cur2Min + 1
	Dim dp1 As Float = MUChartKit.Dp(1)
	Dim axisSize As Float = MUChartKit.Sp(12)

	RenderGrid(minV, maxV, axisSize, dp1)
	'Selected category: a soft strip for bars, a dashed cursor for lines.
	If mSelected >= 0 And mSelected < n Then
		If hasBars Then
			Dim sw As Float = SlotWidth
			cv.RoundRect(CatX(mSelected) - sw / 2 + dp1 * 2, plotT, CatX(mSelected) + sw / 2 - dp1 * 2, plotB, MUChartKit.Dp(6), MUChartKit.Dp(6), MUChartKit.Dp(6), MUChartKit.Dp(6), colStrip)
		Else
			cv.SetDash(MUChartKit.Dp(3), MUChartKit.Dp(3))
			cv.Line(CatX(mSelected), plotT, CatX(mSelected), plotB, colMuted, dp1)
			cv.SetDash(0, 0)
		End If
	End If

	'Current values of every series, with the stacked bases.
	Dim values As List
	values.Initialize
	For Each s As Map In series
		Dim dv() As Double = DisplayedValues(s)
		Dim vis As Float = DisplayedVisibility(s)
		Dim onRight As Int = s.Get("axis")
		For i = 0 To dv.Length - 1
			dv(i) = dv(i) * vis
			If onRight = 1 Then dv(i) = RightToLeft(dv(i), minV, maxV)
		Next
		values.Add(dv)
	Next
	Dim lows, highs As List
	lows.Initialize
	highs.Initialize
	Dim posBar(n), negBar(n), posArea(n), negArea(n) As Double
	For k = 0 To sc - 1
		Dim s2 As Map = series.Get(k)
		Dim kind As String = s2.Get("kind")
		Dim v() As Double = values.Get(k)
		Dim lo(n), hi(n) As Double
		For i = 0 To n - 1
			Dim x As Double = 0
			If i < v.Length Then x = v(i)
			If IsStackable(kind) Then
				If kind = "bar" Then
					If x >= 0 Then
						lo(i) = posBar(i)
						hi(i) = posBar(i) + x
						posBar(i) = hi(i)
					Else
						hi(i) = negBar(i)
						lo(i) = negBar(i) + x
						negBar(i) = lo(i)
					End If
				Else
					If x >= 0 Then
						lo(i) = posArea(i)
						hi(i) = posArea(i) + x
						posArea(i) = hi(i)
					Else
						hi(i) = negArea(i)
						lo(i) = negArea(i) + x
						negArea(i) = lo(i)
					End If
				End If
			Else
				lo(i) = 0
				hi(i) = x
			End If
		Next
		lows.Add(lo)
		highs.Add(hi)
	Next

	DrawBars(minV, maxV, values, lows, highs)
	DrawAreas(minV, maxV, values, lows, highs)
	DrawLines(minV, maxV, values)
	DrawDots(minV, maxV, values, lows, highs)

	Push
End Sub

'Axes, grid and labels, on their own layer. Drawn again only when the scale, the selection or the layout changed.
Private Sub RenderGrid (MinV As Double, MaxV As Double, AxisSize As Float, Dp1 As Float)
	Dim key As String = Round(MinV * 1000) & "|" & Round(MaxV * 1000) & "|" & Round(cur2Min * 1000) & "|" & Round(cur2Max * 1000) & "|" & mSelected & "|" & gridVersion
	If key = gridKey Then Return
	gridKey = key
	cvGrid.Clear
	DrawGrid(MinV, MaxV, AxisSize, Dp1)
	If mShowX Then
		Dim n As Int = cats.Size
		Dim every As Int = Max(1, Ceil((widestX + MUChartKit.Dp(10)) / Max(1, Abs(SlotWidth))))
		If mXEvery > 0 Then every = mXEvery
		For i = 0 To n - 1
			If i Mod every = 0 Then
				Dim tint As Int = colMuted
				If i = mSelected Then tint = colText
				cvGrid.DrawText(cats.Get(i), CatX(i), plotB + MUChartKit.Dp(8) + AxisSize, AxisSize, AxisWeight(i = mSelected), "center", tint)
			End If
		Next
	End If
	'Second row of labels: groups of categories (weeks over days).
	If groupNames.Size > 0 And mShowX Then
		Dim firstIdx As Int = 0
		For g = 0 To groupNames.Size - 1
			Dim count As Int = groupSizes.Get(g)
			Dim lastIdx As Int = Min(cats.Size - 1, firstIdx + count - 1)
			If firstIdx > cats.Size - 1 Then Exit
			Dim gx As Float = (CatX(firstIdx) + CatX(lastIdx)) / 2
			cvGrid.DrawText(groupNames.Get(g), gx, plotB + MUChartKit.Dp(8) + AxisSize + MUChartKit.Dp(22), AxisSize, AxisWeight(False), "center", colMuted)
			If g < groupNames.Size - 1 And lastIdx < cats.Size - 1 Then
				Dim sepX As Float = (CatX(lastIdx) + CatX(lastIdx + 1)) / 2
				cvGrid.SetDash(MUChartKit.Dp(3), MUChartKit.Dp(4))
				cvGrid.Line(sepX, plotT, sepX, plotB + MUChartKit.Dp(30), colBorder, Dp1)
				cvGrid.SetDash(0, 0)
			End If
			firstIdx = lastIdx + 1
		Next
	End If
	cvGrid.Present(gridPicture)
End Sub

Private Sub Push
	cv.Present(picture)
End Sub

Private Sub DrawGrid (MinV As Double, MaxV As Double, AxisSize As Float, Dp1 As Float)
	Dim stepV As Double = tgtStep
	If stepV <= 0 And mLog = False Then Return
	If mVGrid Then
		cvGrid.SetDash(MUChartKit.Dp(3), MUChartKit.Dp(4))
		Dim everyV As Int = mXEvery
		If everyV < 1 Then everyV = Max(1, Ceil((widestX + MUChartKit.Dp(10)) / Max(1, Abs(SlotWidth))))
		For j = 0 To cats.Size - 1
			If j Mod everyV = 0 Then cvGrid.Line(CatX(j), plotT, CatX(j), plotB, colBorder, Dp1)
		Next
		cvGrid.SetDash(0, 0)
	End If
	If mHasRef Then
		cvGrid.SetDash(MUChartKit.Dp(5), MUChartKit.Dp(4))
		cvGrid.Line(plotL, YOf(mRef, MinV, MaxV), plotR, YOf(mRef, MinV, MaxV), colMuted, Dp1 * 1.5)
		cvGrid.SetDash(0, 0)
	End If
	Dim v As Double = tgtMin
	Dim guard As Int = 0
	Dim tol As Double = TickTolerance(stepV, tgtMax)
	Do While v <= tgtMax + tol And guard < 40
		If v >= MinV - tol And v <= MaxV + tol Then
			Dim y As Float = YOf(v, MinV, MaxV)
			If mShowGrid Then
				If Abs(v) < stepV * 0.001 And MinV < 0 Then
					cvGrid.Line(plotL, y, plotR, y, colMuted, Dp1)
				Else
					cvGrid.SetDash(MUChartKit.Dp(3), MUChartKit.Dp(4))
					cvGrid.Line(plotL, y, plotR, y, colBorder, Dp1)
					cvGrid.SetDash(0, 0)
				End If
			End If
			If mShowY Then
				Dim yText As String = MUChartKit.FormatValue(v, mYFormat, mCompact)
				If mYSide = "right" Then
					cvGrid.DrawText(yText, plotR + MUChartKit.Dp(10), y + AxisSize * 0.36, AxisSize, AxisWeight(False), "left", colMuted)
				Else
					cvGrid.DrawText(yText, plotL - MUChartKit.Dp(10), y + AxisSize * 0.36, AxisSize, AxisWeight(False), "right", colMuted)
				End If
			End If
		End If
		v = NextTick(v, stepV)
		guard = guard + 1
	Loop
	'Second vertical axis: its own numbers on the right.
	If mHasRight And mShowY And (tgt2Step > 0 Or mLog2) Then
		Dim v2 As Double = tgt2Min
		Dim g2 As Int = 0
		Do While v2 <= tgt2Max + TickTolerance2 And g2 < 40
			Dim f As Double = RightFrac(v2, cur2Min, cur2Max)
			If f >= -0.001 And f <= 1.001 Then
				Dim y2 As Float = plotB - f * (plotB - plotT)
				cvGrid.DrawText(MUChartKit.FormatValue(v2, Y2Fmt, mCompact), plotR + MUChartKit.Dp(10), y2 + AxisSize * 0.36, AxisSize, AxisWeight(False), "left", colMuted)
			End If
			v2 = NextTick2(v2)
			g2 = g2 + 1
		Loop
	End If
End Sub

'A small badge with a value above (or below, for a negative) a bar.
Private Sub IsLargest (Values() As Double, Index As Int) As Boolean
	For j = 0 To Values.Length - 1
		If Values(j) > Values(Index) Then Return False
	Next
	Return True
End Sub

'Three steps when the bars are narrow: a badge; the number alone in a smaller size; and, if even that does not fit,
'only on the selected bar and on the largest one.
Private Sub DrawValueBadge (CenterX As Float, EdgeY As Float, Above As Boolean, Value As Double, Tone As Int, Emphasis As Boolean)
	Dim fontPx As Float = MUChartKit.Sp(11)
	Dim text As String = MUChartKit.FormatValue(Value, mYFormat, True)
	Dim w As Float = cv.TextWidth(text, fontPx, 500) + MUChartKit.Dp(10)
	Dim h As Float = MUChartKit.Dp(18)
	If w > SlotWidth * 1.15 Then
		Dim small As Float = MUChartKit.Sp(10)
		Dim plain As Float = cv.TextWidth(text, small, 500)
		If plain > SlotWidth * 1.3 And Emphasis = False Then Return
		Dim baseline As Float = EdgeY - MUChartKit.Dp(5)
		If Above = False Then baseline = EdgeY + MUChartKit.Dp(5) + small * 0.8
		cv.DrawText(text, CenterX, baseline, small, 500, "center", colText)
		Return
	End If
	Dim top As Float = EdgeY - MUChartKit.Dp(4) - h
	If Above = False Then top = EdgeY + MUChartKit.Dp(4)
	Dim base As Int = MUTheme.WithAlpha(Tone, 1)
	Dim fill As Int = base
	Dim ink As Int = 0xFFFFFFFF
	If MUTheme.Contrast(0xFF0A0A0A, fill) > MUTheme.Contrast(0xFFFFFFFF, fill) Then ink = 0xFF0A0A0A
	cv.RoundRect(CenterX - w / 2, top, CenterX + w / 2, top + h, h / 2, h / 2, h / 2, h / 2, fill)
	cv.DrawText(text, CenterX, top + h * 0.5 + fontPx * 0.36, fontPx, 500, "center", ink)
End Sub

Private Sub BarSeries As List
	Dim result As List
	result.Initialize
	For i = 0 To series.Size - 1
		Dim s As Map = series.Get(i)
		Dim kind As String = s.Get("kind")
		If kind = "bar" Then result.Add(i)
	Next
	Return result
End Sub

Private Sub DrawBars (MinV As Double, MaxV As Double, Values As List, Lows As List, Highs As List)
	If hasBars = False Then Return
	Dim bars As List = BarSeries
	Dim n As Int = cats.Size
	Dim nb As Int = IIf(mStacked, 1, bars.Size)
	Dim slot As Float = SlotWidth
	Dim gap As Float = MUChartKit.Dp(3)
	Dim barW As Float = Min(MUChartKit.Dp(40), (slot * 0.7 - (nb - 1) * gap) / nb)
	Dim groupW As Float = nb * barW + (nb - 1) * gap
	Dim radius As Float = MUChartKit.Dp(4)
	Dim y0 As Float = YOf(0, MinV, MaxV)
	If mLog Then y0 = plotB
	For i = 0 To n - 1
		Dim g As Float = 1
		If mEnter < 1 Then
			Dim start As Float = 0
			If n > 1 Then start = 0.45 * i / (n - 1)
			g = MUChartKit.Ease(MUChartKit.Slice(mEnter, start, 0.55))
		End If
		Dim dimmed As Boolean = mSelected >= 0 And mSelected <> i
		Dim left0 As Float = CatX(i) - groupW / 2
		For b = 0 To bars.Size - 1
			Dim si As Int = bars.Get(b)
			Dim lo() As Double = Lows.Get(si)
			Dim hi() As Double = Highs.Get(si)
			Dim c As Int = SeriesColor(si)
			If mSignColors Then
				If hi(i) >= 0 Then c = mPosColor Else c = mNegColor
			End If
			If dimmed Then c = MUTheme.WithAlpha(c, 0.45)
			Dim yHi As Float = y0 + (YOf(hi(i), MinV, MaxV) - y0) * g
			Dim yLo As Float = y0 + (YOf(lo(i), MinV, MaxV) - y0) * g
			Dim l As Float = left0
			If mStacked = False Then l = left0 + b * (barW + gap)
			Dim topY As Float = Min(yHi, yLo)
			Dim botY As Float = Max(yHi, yLo)
			If botY - topY < 0.5 Then Continue
			If mStacked Then
				Dim isTop As Boolean = IsTopSegment(si, i, Highs, Lows)
				Dim rTop As Float = IIf(isTop, radius, 0)
				cv.RoundRect(l, topY, l + barW, botY, rTop, rTop, 0, 0, c)
				If lo(i) <> 0 And Abs(lo(i)) > 0.0000001 Then cv.Line(l, botY, l + barW, botY, colCard, MUChartKit.Dp(1))
			Else
				Dim rTop2 As Float = radius
				Dim rBot2 As Float = 0
				If hi(i) < 0 Then
					rTop2 = 0
					rBot2 = radius
				End If
				If mBarStyle = "pill" Then
					rTop2 = barW / 2
					rBot2 = barW / 2
				End If
				If mBarGradient Then
					Dim topC As Int = mGradTop
					Dim botC As Int = mGradBottom
					If topC = 0 Then topC = MUTheme.Blend(0xFFFFFFFF, c, 0.35)
					If botC = 0 Then botC = c
					If dimmed Then
						topC = MUTheme.WithAlpha(topC, 0.45)
						botC = MUTheme.WithAlpha(botC, 0.45)
					End If
					cv.RoundRectGradient(l, topY, l + barW, botY, rTop2, rTop2, rBot2, rBot2, topC, botC)
				Else
					cv.RoundRect(l, topY, l + barW, botY, rTop2, rTop2, rBot2, rBot2, c)
				End If
				If mValueLabels And g >= 1 Then DrawValueBadge(l + barW / 2, IIf(hi(i) >= 0, topY, botY), hi(i) >= 0, ValueAt(si, i), c, (i = mSelected Or IsLargest(hi, i)))
			End If
		Next
	Next
End Sub

'True when no other visible stacked bar sits on top of this one at the same category.
Private Sub IsTopSegment (SeriesIndex As Int, Index As Int, Highs As List, Lows As List) As Boolean
	Dim hi() As Double = Highs.Get(SeriesIndex)
	Dim me1 As Double = hi(Index)
	For k = SeriesIndex + 1 To series.Size - 1
		Dim s As Map = series.Get(k)
		Dim kind As String = s.Get("kind")
		If kind = "bar" Then
			Dim other() As Double = Highs.Get(k)
			Dim lowOther() As Double = Lows.Get(k)
			If Abs(other(Index) - lowOther(Index)) > 0.0000001 And ((me1 >= 0 And other(Index) > me1) Or (me1 < 0 And lowOther(Index) < me1)) Then Return False
		End If
	Next
	Return True
End Sub

Private Sub PointsOf (Ys() As Double, MinV As Double, MaxV As Double, ByRefX() As Double) As Double()
	Dim n As Int = cats.Size
	Dim py(n) As Double
	For i = 0 To n - 1
		ByRefX(i) = CatX(i)
		Dim v As Double = 0
		If i < Ys.Length Then v = Ys(i)
		py(i) = YOf(v, MinV, MaxV)
	Next
	Return py
End Sub

Private Sub AppendCurve (Xs() As Double, Ys() As Double, Ts() As Double, Backward As Boolean)
	Dim n As Int = Xs.Length
	If Backward Then
		For i = n - 2 To 0 Step -1
			If mSmooth Then
				Dim dx As Double = (Xs(i + 1) - Xs(i)) / 3
				cv.PathCubic(Xs(i + 1) - dx, Ys(i + 1) - dx * Ts(i + 1), Xs(i) + dx, Ys(i) + dx * Ts(i), Xs(i), Ys(i))
			Else
				cv.PathLine(Xs(i), Ys(i))
			End If
		Next
	Else
		For i = 0 To n - 2
			If mSmooth Then
				Dim dx2 As Double = (Xs(i + 1) - Xs(i)) / 3
				cv.PathCubic(Xs(i) + dx2, Ys(i) + dx2 * Ts(i), Xs(i + 1) - dx2, Ys(i + 1) - dx2 * Ts(i + 1), Xs(i + 1), Ys(i + 1))
			Else
				cv.PathLine(Xs(i + 1), Ys(i + 1))
			End If
		Next
	End If
End Sub

Private Sub RevealRight As Float
	If mEnter >= 1 Then Return surfaceW + 10
	Dim e As Float = MUChartKit.Ease(mEnter)
	Return plotL - MUChartKit.Dp(6) + (plotR - plotL + MUChartKit.Dp(12)) * e
End Sub

Private Sub DrawAreas (MinV As Double, MaxV As Double, Values As List, Lows As List, Highs As List)
	Dim n As Int = cats.Size
	If n < 2 Then Return
	Dim e As Float = 1
	If mEnter < 1 Then e = MUChartKit.Ease(mEnter)
	Dim yBase As Float = YOf(Max(MinV, Min(MaxV, 0)), MinV, MaxV)
	If mLog Then yBase = plotB
	For k = 0 To series.Size - 1
		Dim s As Map = series.Get(k)
		Dim kind As String = s.Get("kind")
		If kind <> "area" Then Continue
		Dim c As Int = SeriesColor(k)
		Dim hi() As Double = Highs.Get(k)
		Dim lo() As Double = Lows.Get(k)
		Dim xs(n), ys(n), yl(n) As Double
		Dim topPts() As Double = PointsOf(hi, MinV, MaxV, xs)
		Dim tt() As Double = MUChartKit.Tangents(xs, topPts)
		cv.Save
		cv.ClipRect(0, 0, RevealRight, surfaceH)
		cv.PathReset
		cv.PathMove(xs(0), topPts(0))
		AppendCurve(xs, topPts, tt, False)
		If mStacked Then
			Dim lowPts() As Double = PointsOf(lo, MinV, MaxV, xs)
			Dim lt() As Double = MUChartKit.Tangents(xs, lowPts)
			cv.PathLine(xs(n - 1), lowPts(n - 1))
			AppendCurve(xs, lowPts, lt, True)
			cv.PathClose
			cv.PathFill(MUTheme.WithAlpha(c, 0.28 * e))
		Else
			cv.PathLine(xs(n - 1), yBase)
			cv.PathLine(xs(0), yBase)
			cv.PathClose
			Dim topAlpha As Float = Min(0.9, IIf(MUTheme.IsDark, 0.42, 0.34) * mAreaOpacity)
			Dim yTop As Float = yBase
			For i = 0 To n - 1
				yTop = Min(yTop, topPts(i))
			Next
			If yBase - yTop < 4 Then yTop = yBase - 4
			cv.PathFillGradient(yTop, yBase, MUTheme.WithAlpha(c, topAlpha), MUTheme.WithAlpha(c, 0.02), e)
		End If
		cv.Restore
	Next
End Sub

Private Sub DrawLines (MinV As Double, MaxV As Double, Values As List)
	Dim n As Int = cats.Size
	If n < 1 Then Return
	Dim width As Float = MUChartKit.Dp(mLineWidth)
	For k = 0 To series.Size - 1
		Dim s As Map = series.Get(k)
		Dim kind As String = s.Get("kind")
		If kind = "bar" Then Continue
		Dim c As Int = SeriesColor(k)
		Dim v() As Double
		If kind = "area" And mStacked Then
			Dim hi() As Double = StackedTop(k, Values)
			v = hi
		Else
			v = Values.Get(k)
		End If
		Dim xs(n) As Double
		Dim pts() As Double = PointsOf(v, MinV, MaxV, xs)
		If n = 1 Then Continue
		Dim tt() As Double = MUChartKit.Tangents(xs, pts)
		cv.Save
		cv.ClipRect(0, 0, RevealRight, surfaceH)
		cv.PathReset
		cv.PathMove(xs(0), pts(0))
		AppendCurve(xs, pts, tt, False)
		If mGlow > 0 Then
			cv.PathStroke(MUTheme.WithAlpha(c, 0.10 * mGlow), width * 6)
			cv.PathStroke(MUTheme.WithAlpha(c, 0.18 * mGlow), width * 3)
		End If
		cv.PathStroke(c, width)
		cv.Restore
	Next
End Sub

'Cumulative values of the stacked area series up to k (what its top edge shows).
Private Sub StackedTop (K As Int, Values As List) As Double()
	Dim n As Int = cats.Size
	Dim total(n) As Double
	For j = 0 To K
		Dim s As Map = series.Get(j)
		Dim kind As String = s.Get("kind")
		If kind = "area" Then
			Dim v() As Double = Values.Get(j)
			For i = 0 To Min(n, v.Length) - 1
				total(i) = total(i) + v(i)
			Next
		End If
	Next
	Return total
End Sub

Private Sub DrawDots (MinV As Double, MaxV As Double, Values As List, Lows As List, Highs As List)
	Dim n As Int = cats.Size
	Dim reveal As Float = RevealRight
	For k = 0 To series.Size - 1
		Dim s As Map = series.Get(k)
		Dim kind As String = s.Get("kind")
		If kind = "bar" Then Continue
		Dim c As Int = SeriesColor(k)
		Dim v() As Double
		If kind = "area" And mStacked Then
			v = StackedTop(k, Values)
		Else
			v = Values.Get(k)
		End If
		For i = 0 To n - 1
			Dim x As Float = CatX(i)
			If x > reveal Then Continue
			Dim selectedHere As Boolean = i = mSelected
			If mShowDots Or selectedHere Then
				Dim y As Float = YOf(IIf(i < v.Length, v(i), 0), MinV, MaxV)
				Dim r As Float = IIf(selectedHere, MUChartKit.Dp(5), MUChartKit.Dp(3.5))
				cv.Circle(x, y, r + MUChartKit.Dp(2), colCard)
				cv.Circle(x, y, r, c)
			End If
		Next
	Next
End Sub

'-------------------------------------------------------------------------------------------------
' Touch and tooltip
'-------------------------------------------------------------------------------------------------

Private Sub hit_Touch (Action As Int, X As Float, Y As Float)
	'X and Y are relative to the touch layer, which starts at the plot.
	Dim gx As Float = X + plotL
	Select Action
		Case 0
			touchX = X
			touchY = Y
			scrubbing = False
		Case 2
			If scrubbing = False And Abs(X - touchX) > MUChartKit.Dp(8) And Abs(X - touchX) > Abs(Y - touchY) Then
				scrubbing = True
				MUNative.SetDisallowIntercept(hit, True)
			End If
			If scrubbing Then
				Dim idx As Int = IndexAt(gx)
				If idx <> mSelected Then SelectInternal(idx, True)
			End If
		Case 1
			If scrubbing = False And Abs(X - touchX) < MUChartKit.Dp(10) And Abs(Y - touchY) < MUChartKit.Dp(10) Then
				Dim idx2 As Int = IndexAt(gx)
				If idx2 = mSelected Then SelectInternal(-1, False) Else SelectInternal(idx2, True)
			End If
			scrubbing = False
		Case 3
			scrubbing = False
	End Select
End Sub

'A dark pill above the point of the first visible series with its value and the category.
Private Sub BuildBadgeTip (Animate As Boolean)
	Dim first As Int = -1
	For i = 0 To series.Size - 1
		If IsSeriesVisible(i) Then
			first = i
			Exit
		End If
	Next
	If first < 0 Then Return
	Dim value As Double = ValueAt(first, mSelected)
	Dim valueText As String = FmtFor(first, value)
	Dim sp12 As Float = MUChartKit.Sp(12)
	Dim sp11 As Float = MUChartKit.Sp(11)
	Dim catText As String = cats.Get(mSelected)
	Dim w As Float = Max(cv.TextWidth(valueText, sp12, 500), cv.TextWidth(catText, sp11, 400)) + MUChartKit.Dp(20)
	Dim h As Int = 40dip
	tip = xui.CreatePanel("")
	tip.SetColorAndBorder(colText, 0, 0, MUTheme.ControlRadius)
	Dim valueLbl As B4XView = MakeLabel(600, 13)
	valueLbl.Text = valueText
	valueLbl.TextColor = colCard
	valueLbl.SetTextAlignment("CENTER", "CENTER")
	Dim catLbl As B4XView = MakeLabel(400, 11)
	catLbl.Text = catText
	catLbl.TextColor = MUTheme.Blend(colCard, colText, 0.7)
	catLbl.SetTextAlignment("CENTER", "CENTER")
	mBase.AddView(tip, 0, 0, w, h)
	tip.AddView(valueLbl, 0, 3dip, w, 20dip)
	tip.AddView(catLbl, 0, 20dip, w, 16dip)
	MUNative.SetDecorative(tip)
	MUNative.SetDecorative(valueLbl)
	MUNative.SetDecorative(catLbl)
	Dim px As Float = CatX(mSelected)
	Dim py As Float = YOf(value, tgtMin, tgtMax)
	Dim tipAxis As Int = series.Get(first).As(Map).Get("axis")
	If tipAxis = 1 Then py = plotB - RightFrac(value, tgt2Min, tgt2Max) * (plotB - plotT)
	Dim left As Float = Max(0, Min(surfaceW - w, px - w / 2))
	Dim top As Float = py - h - MUChartKit.Dp(12)
	If top < 0 Then top = py + MUChartKit.Dp(12)
	tip.SetLayoutAnimated(0, left, top, w, h)
	If Animate Then
		tip.Alpha = 0
		tip.SetAlphaAnimated(MUNative.Duration(120), 1)
	End If
End Sub

Private Sub UpdateTooltip (Animate As Boolean)
	If tip.IsInitialized Then tip.RemoveViewFromParent
	tipDots.Clear
	tipNames.Clear
	tipValues.Clear
	If mSelected < 0 Or mSelected >= cats.Size Or cv.IsInitialized = False Then Return
	If mTipStyle = "badge" Then
		BuildBadgeTip(Animate)
		Return
	End If
	Dim padding As Int = 10dip
	Dim rowH As Int = 20dip
	Dim dotSize As Int = 8dip
	tip = xui.CreatePanel("")
	tip.SetColorAndBorder(colCard, 1dip, colBorder, MUTheme.ControlRadius + 2dip)
	Dim title As B4XView = MakeLabel(500, 12)
	title.Text = cats.Get(mSelected)
	title.TextColor = colText
	Dim w As Float = MUChartKit.Dp(0)
	Dim sp12 As Float = MUChartKit.Sp(12)
	Dim titleW As Float = cv.TextWidth(cats.Get(mSelected), sp12, 500)
	Dim rowsW As Float = 0
	Dim visible As List
	visible.Initialize
	For i = 0 To series.Size - 1
		If IsSeriesVisible(i) Then visible.Add(i)
	Next
	For Each ia As Int In visible
		Dim s As Map = series.Get(ia)
		Dim nm As String = s.Get("name")
		Dim vs As String = FmtFor(ia, ValueAt(ia, mSelected))
		rowsW = Max(rowsW, cv.TextWidth(nm, sp12, 400) + cv.TextWidth(vs, sp12, 500) + MUChartKit.Dp(8 + 6 + 16))
	Next
	w = Max(titleW, rowsW) + padding * 2
	Dim h As Int = padding + 20dip + visible.Size * rowH + padding - 2dip
	mBase.AddView(tip, 0, 0, w, h)
	tip.AddView(title, padding, padding - 2dip, w - padding * 2, 20dip)
	Dim y As Int = padding - 2dip + 20dip
	For Each ib As Int In visible
		Dim s2 As Map = series.Get(ib)
		Dim dot As B4XView = xui.CreatePanel("")
		dot.SetColorAndBorder(SeriesColor(ib), 0, 0, 4dip)
		tip.AddView(dot, padding, y + (rowH - dotSize) / 2, dotSize, dotSize)
		Dim nameLbl As B4XView = MakeLabel(400, 12)
		nameLbl.Text = s2.Get("name")
		nameLbl.TextColor = colMuted
		tip.AddView(nameLbl, padding + dotSize + 6dip, y, w - padding * 2 - dotSize - 6dip, rowH)
		Dim valueLbl As B4XView = MakeLabel(500, 12)
		valueLbl.Text = FmtFor(ib, ValueAt(ib, mSelected))
		valueLbl.SetTextAlignment("CENTER", "RIGHT")
		MUNative.SetTabularFigures(valueLbl)
		tip.AddView(valueLbl, padding, y, w - padding * 2, rowH)
		MUNative.SetDecorative(dot)
		MUNative.SetDecorative(nameLbl)
		MUNative.SetDecorative(valueLbl)
		y = y + rowH
	Next
	MUNative.SetDecorative(tip)
	MUNative.SetDecorative(title)
	'Beside the point, on the side with more room, never outside the chart.
	Dim px As Float = CatX(mSelected)
	Dim left As Float = px + MUChartKit.Dp(14)
	If px > surfaceW / 2 Then left = px - w - MUChartKit.Dp(14)
	left = Max(0, Min(surfaceW - w, left))
	Dim top As Float = plotT + MUChartKit.Dp(4)
	tip.SetLayoutAnimated(0, left, top, w, h)
	If Animate Then
		tip.Alpha = 0
		tip.SetAlphaAnimated(MUNative.Duration(120), 1)
	End If
End Sub
