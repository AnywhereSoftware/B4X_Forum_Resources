B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: WeekStartsOnMonday, DisplayName: Week starts on Monday, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: DateChanged (Ticks As Long)
#Event: MonthChanged (Year As Int, Month As Int)

'ModernUI calendar (ReUI look): one month with the previous and next buttons, the weekday names and
'a grid of days. The month and weekday names and the date read by TalkBack follow the language of the
'device. Dates are ticks (milliseconds, as DateTime.Now): the time of day is ignored.
'
'    cal.Initialize(Me, "cal")
'    cal.AddToParent(page.mBase, 0, 0, width, cal.PreferredHeight(width))
'    cal.SetDate(DateTime.Now)
'    Sub cal_DateChanged (Ticks As Long) ...
'
'Min and Max (ticks, 0 for none) grey out the days outside them. Tapping a day of the previous or the
'next month selects it and shows that month.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private previousTouch, nextTouch, previousIcon, nextIcon, titleView As B4XView
	Private weekdayViews, cellViews, cellBackgrounds, cellLabels As List
	Private mYear, mMonth As Int
	Private mSelectedKey, mMinKey, mMaxKey As Int
	Private mMondayFirst As Boolean = True
	Private mEnabled As Boolean = True
	Private mPreviousText As String = "Previous month"
	Private mNextText As String = "Next month"
	Private mDisposed As Boolean
	Private monthNames() As String
	Private weekdayNames() As String
	Private Const HEADER_HEIGHT As Int = 44dip
	Private Const WEEKDAY_HEIGHT As Int = 28dip
	Private Const ROW_HEIGHT As Int = 40dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	InitLists
End Sub

Private Sub InitLists
	If weekdayViews.IsInitialized Then Return
	weekdayViews.Initialize
	cellViews.Initialize
	cellBackgrounds.Initialize
	cellLabels.Initialize
End Sub

Public Sub AddToParent (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim b As B4XView = xui.CreatePanel("")
	Parent.AddView(b, Left, Top, Width, Height)
	Dim props As Map
	props.Initialize
	DesignerCreateView(b, Null, props)
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	InitLists
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	mMondayFirst = Props.GetDefault("WeekStartsOnMonday", mMondayFirst)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	LoadNames
	If mYear = 0 Then
		mYear = DateTime.GetYear(DateTime.Now)
		mMonth = DateTime.GetMonth(DateTime.Now)
	End If
	previousIcon = NewIcon
	nextIcon = NewIcon
	Dim l As Label
	l.Initialize("")
	titleView = l
	titleView.SetTextAlignment("CENTER", "CENTER")
	mBase.AddView(titleView, 0, 0, 1dip, 1dip)
	previousTouch = xui.CreatePanel("previous")
	nextTouch = xui.CreatePanel("next")
	previousTouch.Color = xui.Color_Transparent
	nextTouch.Color = xui.Color_Transparent
	mBase.AddView(previousTouch, 0, 0, 1dip, 1dip)
	mBase.AddView(nextTouch, 0, 0, 1dip, 1dip)
	For i = 0 To 6
		Dim w As Label
		w.Initialize("")
		Dim wv As B4XView = w
		wv.SetTextAlignment("CENTER", "CENTER")
		MUNative.SetDecorative(wv)
		mBase.AddView(wv, 0, 0, 1dip, 1dip)
		weekdayViews.Add(wv)
	Next
	For i = 0 To 41
		Dim cell As B4XView = xui.CreatePanel("day")
		cell.Color = xui.Color_Transparent
		cell.Tag = i
		Dim bg As B4XView = xui.CreatePanel("")
		Dim dl As Label
		dl.Initialize("")
		Dim dv As B4XView = dl
		dv.SetTextAlignment("CENTER", "CENTER")
		MUNative.SetDecorative(dv)
		mBase.AddView(bg, 0, 0, 1dip, 1dip)
		mBase.AddView(dv, 0, 0, 1dip, 1dip)
		mBase.AddView(cell, 0, 0, 1dip, 1dip)
		cellViews.Add(cell)
		cellBackgrounds.Add(bg)
		cellLabels.Add(dv)
	Next
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Private Sub NewIcon As B4XView
	Dim iv As ImageView
	iv.Initialize("")
	Dim icon As B4XView = iv
	MUNative.SetDecorative(icon)
	mBase.AddView(icon, 0, 0, 16dip, 16dip)
	Return icon
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

'Height that fits the header, the weekday names and six rows of days.
Public Sub PreferredHeight (Width As Int) As Int
	Return HEADER_HEIGHT + WEEKDAY_HEIGHT + 6 * ROW_HEIGHT
End Sub

Private Sub LoadNames
	Dim symbols As JavaObject
	symbols.InitializeNewInstance("java.text.DateFormatSymbols", Null)
	monthNames = symbols.RunMethod("getMonths", Null)
	weekdayNames = symbols.RunMethod("getShortWeekdays", Null)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If titleView.IsInitialized = False Then Return
	Dim button As Int = 40dip
	previousTouch.SetLayoutAnimated(0, 0, (HEADER_HEIGHT - button) / 2, button, button)
	nextTouch.SetLayoutAnimated(0, Width - button, (HEADER_HEIGHT - button) / 2, button, button)
	previousIcon.SetLayoutAnimated(0, (button - 16dip) / 2, (HEADER_HEIGHT - 16dip) / 2, 16dip, 16dip)
	nextIcon.SetLayoutAnimated(0, Width - button + (button - 16dip) / 2, (HEADER_HEIGHT - 16dip) / 2, 16dip, 16dip)
	titleView.SetLayoutAnimated(0, button, 0, Max(1dip, Width - 2 * button), HEADER_HEIGHT)
	Dim cellWidth As Double = Width / 7
	For i = 0 To 6
		Dim wv As B4XView = weekdayViews.Get(i)
		wv.SetLayoutAnimated(0, i * cellWidth, HEADER_HEIGHT, cellWidth, WEEKDAY_HEIGHT)
	Next
	Dim gridTop As Int = HEADER_HEIGHT + WEEKDAY_HEIGHT
	For i = 0 To 41
		Dim column As Int = i Mod 7
		Dim row As Int = i / 7
		Dim x As Int = column * cellWidth
		Dim y As Int = gridTop + row * ROW_HEIGHT
		Dim cell As B4XView = cellViews.Get(i)
		Dim bg As B4XView = cellBackgrounds.Get(i)
		Dim dv As B4XView = cellLabels.Get(i)
		cell.SetLayoutAnimated(0, x, y, cellWidth, ROW_HEIGHT)
		Dim side As Int = Min(cellWidth, ROW_HEIGHT) - 4dip
		bg.SetLayoutAnimated(0, x + (cellWidth - side) / 2, y + (ROW_HEIGHT - side) / 2, side, side)
		dv.SetLayoutAnimated(0, x, y, cellWidth, ROW_HEIGHT)
	Next
End Sub

'-------------------------------------------------------------------------------------------------
' Dates
'-------------------------------------------------------------------------------------------------

Private Sub IsLeap (Year As Int) As Boolean
	Return (Year Mod 4 = 0 And Year Mod 100 <> 0) Or Year Mod 400 = 0
End Sub

Private Sub DaysInMonth (Year As Int, Month As Int) As Int
	Select Month
		Case 2
			If IsLeap(Year) Then Return 29 Else Return 28
		Case 4, 6, 9, 11
			Return 30
	End Select
	Return 31
End Sub

'Day of the week: 0 is Sunday.
Private Sub Weekday (Year As Int, Month As Int, Day As Int) As Int
	Dim offsets() As Int = Array As Int(0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4)
	Dim y As Int = Year
	If Month < 3 Then y = y - 1
	Return (y + y / 4 - y / 100 + y / 400 + offsets(Month - 1) + Day) Mod 7
End Sub

Private Sub MakeKey (Year As Int, Month As Int, Day As Int) As Int
	Return Year * 10000 + Month * 100 + Day
End Sub

Private Sub KeyOfTicks (Ticks As Long) As Int
	Return MakeKey(DateTime.GetYear(Ticks), DateTime.GetMonth(Ticks), DateTime.GetDayOfMonth(Ticks))
End Sub

Private Sub TicksOf (DayKey As Int) As Long
	Dim y As Int = Floor(DayKey / 10000)
	Dim m As Int = Floor(DayKey / 100) Mod 100
	Dim d As Int = DayKey Mod 100
	Dim cal As JavaObject
	cal.InitializeNewInstance("java.util.GregorianCalendar", Array(y, m - 1, d))
	Dim ms As Long = cal.RunMethod("getTimeInMillis", Null)
	Return ms
End Sub

'The date of a cell (0 to 41) as a key: year * 10000 + month * 100 + day.
Private Sub CellKey (Index As Int) As Int
	Dim firstColumn As Int = Weekday(mYear, mMonth, 1)
	If mMondayFirst Then firstColumn = (firstColumn + 6) Mod 7
	Dim day As Int = Index - firstColumn + 1
	Dim year As Int = mYear
	Dim month As Int = mMonth
	If day < 1 Then
		month = month - 1
		If month < 1 Then
			month = 12
			year = year - 1
		End If
		day = DaysInMonth(year, month) + day
	Else If day > DaysInMonth(mYear, mMonth) Then
		day = day - DaysInMonth(mYear, mMonth)
		month = month + 1
		If month > 12 Then
			month = 1
			year = year + 1
		End If
	End If
	Return MakeKey(year, month, day)
End Sub

Private Sub LongDate (DayKey As Int) As String
	Dim formats As JavaObject
	formats.InitializeStatic("java.text.DateFormat")
	Dim df As JavaObject = formats.RunMethodJO("getDateInstance", Array(1))
	Dim ticks As Long = TicksOf(DayKey)
	Dim d As JavaObject
	d.InitializeNewInstance("java.util.Date", Array(ticks))
	Return df.RunMethod("format", Array(d))
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Or cellViews.Size = 0 Then Return
	Dim todayKey As Int = KeyOfTicks(DateTime.Now)
	titleView.Font = MUTheme.Font(14, 600)
	titleView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	titleView.Text = monthNames(mMonth - 1) & " " & mYear
	MUNative.SetHeading(titleView, True)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim p As B4XBitmap = MUIcons.Render("chevron-left", 16dip, MUTheme.GetColor(MUTheme.FOREGROUND), 2)
	If p.IsInitialized Then previousIcon.SetBitmap(p)
	Dim n As B4XBitmap = MUIcons.Render("chevron-right", 16dip, MUTheme.GetColor(MUTheme.FOREGROUND), 2)
	If n.IsInitialized Then nextIcon.SetBitmap(n)
	Dim ripple As Int = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.1)
	MUNative.SetRipple(previousTouch, ripple, MUTheme.ControlRadius, 0)
	MUNative.SetRipple(nextTouch, ripple, MUTheme.ControlRadius, 0)
	MUNative.SetContentDescription(previousTouch, mPreviousText)
	MUNative.SetContentDescription(nextTouch, mNextText)
	previousTouch.Enabled = mEnabled
	nextTouch.Enabled = mEnabled
	For i = 0 To 6
		Dim wv As B4XView = weekdayViews.Get(i)
		Dim dayOfWeek As Int = i + 1
		If mMondayFirst Then dayOfWeek = ((i + 1) Mod 7) + 1
		Dim name As String = weekdayNames(dayOfWeek)
		wv.Text = name.SubString2(0, 1).ToUpperCase
		wv.Font = MUTheme.Font(12, 400)
		wv.TextColor = muted
	Next
	For i = 0 To 41
		Dim key As Int = CellKey(i)
		Dim cell As B4XView = cellViews.Get(i)
		Dim bg As B4XView = cellBackgrounds.Get(i)
		Dim dv As B4XView = cellLabels.Get(i)
		Dim inMonth As Boolean = Floor(key / 100) = mYear * 100 + mMonth
		Dim isSelected As Boolean = key = mSelectedKey
		Dim isToday As Boolean = key = todayKey
		Dim disabled As Boolean = (mMinKey > 0 And key < mMinKey) Or (mMaxKey > 0 And key > mMaxKey)
		dv.Text = NumberFormat(key Mod 100, 1, 0)
		dv.Font = MUTheme.Font(14, 400)
		Dim fill As Int = xui.Color_Transparent
		Dim text As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
		If inMonth = False Then text = muted
		If isToday Then fill = MUTheme.GetColor(MUTheme.MUTED)
		If isSelected Then
			fill = MUTheme.GetColor(MUTheme.PRIMARY)
			text = MUTheme.GetColor(MUTheme.PRIMARY_FOREGROUND)
			dv.Font = MUTheme.Font(14, 500)
		End If
		bg.SetColorAndBorder(fill, 0, 0, MUTheme.ControlRadius)
		dv.TextColor = text
		cell.Enabled = mEnabled And Not(disabled)
		If disabled Then
			bg.Alpha = 0.35
			dv.Alpha = 0.35
		Else
			bg.Alpha = 1
			dv.Alpha = 1
		End If
		MUNative.SetRipple2(cell, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.1), MUTheme.ControlRadius, 2dip, 2dip)
		MUNative.SetContentDescription(cell, LongDate(key))
		MUNative.SetSelected(cell, isSelected)
	Next
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
End Sub

Private Sub previous_Click
	If mDisposed Or mEnabled = False Then Return
	ShowMonth2(mYear, mMonth - 1, True)
End Sub
#if B4J
Private Sub previous_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then previous_Click
End Sub
#end if

Private Sub next_Click
	If mDisposed Or mEnabled = False Then Return
	ShowMonth2(mYear, mMonth + 1, True)
End Sub
#if B4J
Private Sub next_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then next_Click
End Sub
#end if

Private Sub day_Click
	If mDisposed Or mEnabled = False Then Return
	Dim cell As B4XView = Sender
	Dim key As Int = CellKey(cell.Tag)
	mSelectedKey = key
	Dim y As Int = Floor(key / 10000)
	Dim m As Int = Floor(key / 100) Mod 100
	If y <> mYear Or m <> mMonth Then
		ShowMonth2(y, m, True)
	Else
		ApplyTheme
	End If
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_DateChanged", 1) Then
		CallSub2(mCallback, mEventName & "_DateChanged", TicksOf(key))
	End If
End Sub
#if B4J
Private Sub day_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then day_Click
End Sub
#end if

Private Sub ShowMonth2 (Year As Int, Month As Int, Raise As Boolean)
	Dim y As Int = Year
	Dim m As Int = Month
	If m < 1 Then
		m = 12
		y = y - 1
	Else If m > 12 Then
		m = 1
		y = y + 1
	End If
	mYear = y
	mMonth = m
	ApplyTheme
	If Raise And mCallback <> Null And xui.SubExists(mCallback, mEventName & "_MonthChanged", 2) Then
		CallSub3(mCallback, mEventName & "_MonthChanged", mYear, mMonth)
	End If
End Sub

'-------------------------------------------------------------------------------------------------
' Properties
'-------------------------------------------------------------------------------------------------

'Selects a date and shows its month. 0 clears the selection. It does not raise DateChanged.
Public Sub SetDate (Ticks As Long)
	If Ticks = 0 Then
		mSelectedKey = 0
	Else
		mSelectedKey = KeyOfTicks(Ticks)
		mYear = Floor(mSelectedKey / 10000)
		mMonth = Floor(mSelectedKey / 100) Mod 100
	End If
	If mBase.IsInitialized Then ApplyTheme
End Sub

'The selected date (midnight of that day), or 0 when nothing is selected.
Public Sub GetDate As Long
	If mSelectedKey = 0 Then Return 0
	Return TicksOf(mSelectedKey)
End Sub

'Shows a month without changing the selection. Month is 1 to 12.
Public Sub ShowMonth (Year As Int, Month As Int)
	ShowMonth2(Year, Month, False)
End Sub

Public Sub getYear As Int
	Return mYear
End Sub

Public Sub getMonth As Int
	Return mMonth
End Sub

'The earliest date that can be chosen (0 for no limit).
Public Sub setMin (Ticks As Long)
	If Ticks = 0 Then mMinKey = 0 Else mMinKey = KeyOfTicks(Ticks)
	If mBase.IsInitialized Then ApplyTheme
End Sub

'The latest date that can be chosen (0 for no limit).
Public Sub setMax (Ticks As Long)
	If Ticks = 0 Then mMaxKey = 0 Else mMaxKey = KeyOfTicks(Ticks)
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub setWeekStartsOnMonday (Value As Boolean)
	mMondayFirst = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getWeekStartsOnMonday As Boolean
	Return mMondayFirst
End Sub

'The words TalkBack reads for the two month buttons (translate them).
Public Sub SetButtonTexts (PreviousText As String, NextText As String)
	mPreviousText = PreviousText
	mNextText = NextText
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
