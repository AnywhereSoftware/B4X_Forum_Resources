B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Title, DisplayName: Title, FieldType: String, DefaultValue: Total revenue
#DesignerProperty: Key: Value, DisplayName: Value, FieldType: Float, DefaultValue: 0
#DesignerProperty: Key: ValueFormat, DisplayName: Value format, FieldType: String, DefaultValue: #,##0
#DesignerProperty: Key: Animated, DisplayName: Animated, FieldType: Boolean, DefaultValue: True

'ModernUI stat card (a KPI): a title, a big number that counts up, a change badge (green with an up arrow, red with
'a down arrow) with a note, and an optional sparkline. It follows the theme and reads as one sentence to a
'screen reader. Change the number with Value and the card counts from the old one to the new one.
'  stat.Title = "Total revenue"
'  stat.ValueFormat = "$#,##0"
'  stat.Value = 45231
'  stat.SetDelta(12.5, "from last month")
'  stat.SetSparkline(Array As Double(12, 18, 14, 22, 30, 27, 35))
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEvent As String
	Private titleLabel, valueLabel, noteLabel, pill, pillLabel As B4XView
	Private pillIcon As MUIcon
	Private spark As MUSparkline
	Private clock As MUTween
	Private visibility As MUVisibility
	Private mTitle, mFormat, mNote As String
	Private mValue, mFrom As Double
	Private mDelta As Double
	Private mHasDelta, mLowerIsBetter, mCompact, mHasSpark As Boolean
	Private mAnimated As Boolean = True
	Private mShown As Double
	Private mDisposed As Boolean
	Private mPlayToken As Int
	Private mSparkKind As String = "area"
	Private mBordered As Boolean = True
	Private mDeltaStyle As String = "pill"
	Private circleBg As B4XView
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
	clock.Initialize(Me, "count")
	visibility.Initialize(Me, "visible")
End Sub

Public Sub AddToParent (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim b As B4XView = xui.CreatePanel("")
	Parent.AddView(b, Left, Top, Width, Height)
	Dim props As Map
	props.Initialize
	DesignerCreateView(b, Null, props)
End Sub

'Height that fits the content, in pixels.
Public Sub PreferredHeight As Int
	Return 120dip
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	mTitle = Props.GetDefault("Title", "")
	mFormat = Props.GetDefault("ValueFormat", "#,##0")
	mAnimated = Props.GetDefault("Animated", True)
	Dim v As Double = Props.GetDefault("Value", 0)
	mValue = v
	mFrom = v
	mShown = v
	titleLabel = MakeLabel(500, 14)
	valueLabel = MakeLabel(600, 28)
	noteLabel = MakeLabel(400, 12)
	pillLabel = MakeLabel(500, 12)
	pill = xui.CreatePanel("")
	mBase.AddView(titleLabel, 0, 0, 1dip, 1dip)
	mBase.AddView(valueLabel, 0, 0, 1dip, 1dip)
	mBase.AddView(pill, 0, 0, 1dip, 1dip)
	mBase.AddView(noteLabel, 0, 0, 1dip, 1dip)
	circleBg = xui.CreatePanel("")
	pill.AddView(circleBg, 0, 0, 1dip, 1dip)
	pill.AddView(pillLabel, 0, 0, 1dip, 1dip)
	MUNative.SetDecorative(circleBg)
	pillIcon.Initialize(Me, "")
	pillIcon.AddToParent(pill, 0, 0, 14dip, 14dip)
	spark.Initialize(Me, "")
	spark.AddToParent(mBase, 0, 0, 10dip, 10dip)
	spark.mBase.Visible = False
	MUNative.SetDecorative(titleLabel)
	MUNative.SetDecorative(valueLabel)
	MUNative.SetDecorative(noteLabel)
	MUNative.SetDecorative(pill)
	MUNative.SetDecorative(pillLabel)
	MUNative.SetDecorative(spark.mBase)
	ApplyTheme
	PlayCount
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	ApplyTheme
End Sub

Private Sub MakeLabel (Weight As Int, Size As Float) As B4XView
	Dim l As Label
	l.Initialize("")
	Dim b As B4XView = l
	b.Font = MUTheme.Font(Size, Weight)
	b.SetTextAlignment("CENTER", "LEFT")
	Return b
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim w As Int = mBase.Width
	Dim h As Int = mBase.Height
	If w < 40 Or h < 40 Then Return
	Dim pad As Int = 16dip
	If mBordered Then
		mBase.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.CardRadius)
	Else
		mBase.SetColorAndBorder(xui.Color_Transparent, 0, 0, 0)
		pad = 0
	End If
	Dim innerW As Int = w - pad * 2
	titleLabel.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	valueLabel.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	noteLabel.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	titleLabel.Text = mTitle
	noteLabel.Text = mNote
	'The sparkline sits at the right of the number; the number gets the rest.
	Dim sparkW As Int = 0
	If mHasSpark Then sparkW = Min(120dip, innerW * 0.38)
	titleLabel.SetLayoutAnimated(0, pad, pad - 2dip, innerW, 22dip)
	valueLabel.SetLayoutAnimated(0, pad, pad + 24dip, innerW - sparkW - 8dip, 40dip)
	If mHasSpark Then
		If mHasDelta Then
			Dim sparkGood As Boolean = (mDelta >= 0) = (mLowerIsBetter = False)
			spark.Tone = IIf(sparkGood, "success", "destructive")
		Else
			spark.Tone = "default"
		End If
		spark.mBase.Visible = True
		spark.mBase.SetLayoutAnimated(0, w - pad - sparkW, pad + 20dip, sparkW, 48dip)
	Else
		spark.mBase.Visible = False
	End If
	Dim pillW As Int = 0
	If mHasDelta Then
		Dim good As Boolean = (mDelta >= 0) = (mLowerIsBetter = False)
		Dim tone As Int = IIf(good, MUTheme.SUCCESS, MUTheme.DESTRUCTIVE)
		Dim toneText As Int = IIf(good, MUTheme.SUCCESS_TEXT, MUTheme.DESTRUCTIVE_TEXT)
		pill.Visible = True
		If mDeltaStyle = "pill" Then
			pill.SetColorAndBorder(MUTheme.Tint(tone, MUTheme.CARD), 0, 0, 11dip)
		Else
			pill.SetColorAndBorder(xui.Color_Transparent, 0, 0, 0)
		End If
		circleBg.Visible = (mDeltaStyle = "circle")
		circleBg.SetColorAndBorder(MUTheme.Tint(tone, MUTheme.CARD), 0, 0, 10dip)
		pillLabel.TextColor = MUTheme.GetColor(toneText)
		pillLabel.Text = DeltaText
		If mDeltaStyle = "circle" Then
			pillIcon.Name = IIf(mDelta >= 0, "arrow-up", "arrow-down")
		Else
			pillIcon.Name = IIf(mDelta >= 0, "trending-up", "trending-down")
		End If
		pillIcon.Color = MUTheme.GetColor(toneText)
		Dim textW As Int = MUNative.MeasureText(pillLabel)
		If mDeltaStyle = "pill" Then
			pillW = 8dip + 14dip + 4dip + textW + 10dip
			pill.SetLayoutAnimated(0, pad, h - pad - 24dip, pillW, 24dip)
			pillIcon.mBase.SetLayoutAnimated(0, 8dip, 5dip, 14dip, 14dip)
			pillLabel.SetLayoutAnimated(0, 8dip + 14dip + 4dip, 0, textW + 4dip, 24dip)
		Else If mDeltaStyle = "circle" Then
			pillW = 22dip + 6dip + textW + 4dip
			pill.SetLayoutAnimated(0, pad, h - pad - 24dip, pillW, 24dip)
			circleBg.SetLayoutAnimated(0, 0, 2dip, 20dip, 20dip)
			pillIcon.mBase.SetLayoutAnimated(0, 4dip, 6dip, 12dip, 12dip)
			pillLabel.SetLayoutAnimated(0, 26dip, 0, textW + 4dip, 24dip)
		Else
			pillW = 14dip + 4dip + textW + 4dip
			pill.SetLayoutAnimated(0, pad, h - pad - 24dip, pillW, 24dip)
			pillIcon.mBase.SetLayoutAnimated(0, 0, 5dip, 14dip, 14dip)
			pillLabel.SetLayoutAnimated(0, 18dip, 0, textW + 4dip, 24dip)
		End If
		noteLabel.Visible = mNote <> ""
		noteLabel.SetLayoutAnimated(0, pad + pillW + 8dip, h - pad - 24dip, innerW - pillW - 8dip, 24dip)
	Else
		pill.Visible = False
		noteLabel.Visible = mNote <> ""
		noteLabel.SetLayoutAnimated(0, pad, h - pad - 24dip, innerW, 24dip)
	End If
	valueLabel.Text = FormatNow
	MUNative.SetContentDescription(mBase, Summary)
End Sub

'-------------------------------------------------------------------------------------------------
' Properties
'-------------------------------------------------------------------------------------------------

Public Sub setTitle (Value As String)
	mTitle = Value
	ApplyTheme
End Sub

Public Sub getTitle As String
	Return mTitle
End Sub

'The number. If the card is on screen it counts from the number it showed to the new one.
Public Sub setValue (Value As Double)
	mFrom = mShown
	mValue = Value
	If mBase.IsInitialized Then PlayCount Else mShown = Value
End Sub

Public Sub getValue As Double
	Return mValue
End Sub

'Format of the number, for example "$#,##0", "#,##0.0" or "0%" (see MUChart.YFormat).
Public Sub setValueFormat (Value As String)
	mFormat = Value
	ApplyTheme
End Sub

Public Sub getValueFormat As String
	Return mFormat
End Sub

Public Sub setCompact (Value As Boolean)
	mCompact = Value
	ApplyTheme
End Sub

Public Sub getCompact As Boolean
	Return mCompact
End Sub

Public Sub setAnimated (Value As Boolean)
	mAnimated = Value
End Sub

Public Sub getAnimated As Boolean
	Return mAnimated
End Sub

'Shows a change badge. Change is the percent (12.5 is +12.5%, negative is a drop); Note goes beside it, for
'example "from last month". Up is green and down is red, unless LowerIsBetter is True (churn, errors, cost).
Public Sub SetDelta (Change As Double, Note As String)
	mHasDelta = True
	mDelta = Change
	mNote = Note
	ApplyTheme
End Sub

'Removes the change badge.
Public Sub ClearDelta
	mHasDelta = False
	mNote = ""
	ApplyTheme
End Sub

'Borders and padding of the card (default True). False gives just the texts, to put several in one card of yours.
Public Sub setBordered (Value As Boolean)
	mBordered = Value
	ApplyTheme
End Sub

Public Sub getBordered As Boolean
	Return mBordered
End Sub

'Look of the change: "pill" (default: a tinted pill with a trend icon), "circle" (an arrow in a tinted circle and the
'number beside it) or "text" (the colored number with a trend icon, no background).
Public Sub setDeltaStyle (Value As String)
	Select Value.ToLowerCase
		Case "pill", "circle", "text"
			mDeltaStyle = Value.ToLowerCase
		Case Else
			Log("MUStat: unknown DeltaStyle '" & Value & "', use pill, circle or text.")
	End Select
	ApplyTheme
End Sub

Public Sub getDeltaStyle As String
	Return mDeltaStyle
End Sub

'When a lower number is the good news the colors swap: a drop is green.
Public Sub setLowerIsBetter (Value As Boolean)
	mLowerIsBetter = Value
	ApplyTheme
End Sub

Public Sub getLowerIsBetter As Boolean
	Return mLowerIsBetter
End Sub

'Adds a sparkline at the right of the number. Kind is area, line or bar (see SparkKind); it is green or red like the change badge.
Public Sub SetSparkline (Values() As Double)
	mHasSpark = True
	spark.Kind = mSparkKind
	spark.SetValues(Values)
	ApplyTheme
End Sub

Public Sub setSparkKind (Value As String)
	mSparkKind = Value
	If mHasSpark Then spark.Kind = Value
End Sub

Public Sub getSparkKind As String
	Return mSparkKind
End Sub

Public Sub RemoveSparkline
	mHasSpark = False
	ApplyTheme
End Sub

Public Sub Replay
	spark.Replay
	mFrom = 0
	PlayCount
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	mPlayToken = mPlayToken + 1
	visibility.StopWatching
	clock.Cancel
	spark.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub

'-------------------------------------------------------------------------------------------------
' Count up
'-------------------------------------------------------------------------------------------------

Private Sub PlayCount
	If mDisposed Then Return
	mPlayToken = mPlayToken + 1
	visibility.StopWatching
	If mAnimated = False Or MUNative.IsReducedMotion Then
		mShown = mValue
		valueLabel.Text = FormatNow
		Return
	End If
	clock.Cancel
	mShown = mFrom
	valueLabel.Text = FormatNow
	visibility.Watch(mBase)
End Sub

'The card is on screen: count up.
Private Sub visible_Seen
	If mDisposed Then Return
	clock.Start(MUNative.Duration(1000), 0)
End Sub

Private Sub count_Frame (Fraction As Float)
	mShown = mFrom + (mValue - mFrom) * MUChartKit.Ease(Fraction)
	valueLabel.Text = FormatNow
	If Fraction >= 1 Then
		mShown = mValue
		valueLabel.Text = FormatNow
		MUNative.SetContentDescription(mBase, Summary)
	End If
End Sub

Private Sub FormatNow As String
	Return MUChartKit.FormatValue(mShown, mFormat, mCompact)
End Sub

Private Sub DeltaText As String
	Dim sign As String = ""
	If mDelta > 0 Then sign = "+"
	Return sign & MUChartKit.FormatValue(mDelta, "0.#", False) & "%"
End Sub

Private Sub Summary As String
	Dim text As String = mTitle & ": " & MUChartKit.FormatValue(mValue, mFormat, mCompact)
	If mHasDelta Then
		Dim word As String = "up"
		If mDelta < 0 Then word = "down"
		text = text & ", " & word & " " & MUChartKit.FormatValue(Abs(mDelta), "0.#", False) & " percent"
		If mNote <> "" Then text = text & " " & mNote
	End If
	Return text
End Sub
