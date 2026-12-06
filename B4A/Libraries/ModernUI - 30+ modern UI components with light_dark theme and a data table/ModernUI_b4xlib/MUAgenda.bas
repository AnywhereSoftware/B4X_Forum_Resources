B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: EventClick (Index As Int)

'ModernUI agenda (the list view of an event calendar, ReUI look): the days that have events, one under the
'other, each with its events sorted by time. An event has a date (ticks), a start and an end in minutes since
'midnight (both 0 for an all day event), a title, an optional place and a tone for its bar. Today is marked.
'Use it under MUCalendar: SetDate there, then ShowFrom here. The view is as tall as its events (PreferredHeight)
'and does not scroll by itself: put it in a page that does. Index in EventClick is the order AddEvent was called.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private events As List
	Private mFrom As Long
	Private mDays As Int = 30
	Private mDescription As String = "Agenda"
	Private mTodayText As String = "Today"
	Private mAllDayText As String = "All day"
	Private mEmptyText As String = "No events"
	Private mDisposed As Boolean
	Private Const HEADER_H As Int = 36dip
	Private Const ROW_H As Int = 60dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	events.Initialize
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
	If events.IsInitialized = False Then events.Initialize
	mBase.Color = xui.Color_Transparent
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

'Adds an event. DayTicks is any moment of that day (ticks). Start and End are minutes since midnight; use 0 and 0
'for an all day event. Place can be "". Tone: neutral, primary, success, info, warning or destructive.
Public Sub AddEvent (DayTicks As Long, StartMinutes As Int, EndMinutes As Int, Title As String, Place As String, Tone As String)
	Dim m As Map
	m.Initialize
	m.Put("day", DayStart(DayTicks))
	m.Put("start", StartMinutes)
	m.Put("end", EndMinutes)
	m.Put("title", Title)
	m.Put("place", Place)
	m.Put("tone", NormalizeTone(Tone))
	m.Put("index", events.Size)
	events.Add(m)
	Rebuild
End Sub

Public Sub ClearEvents
	events.Clear
	Rebuild
End Sub

Public Sub getCount As Int
	Return events.Size
End Sub

'The first day that is listed (any moment of it) and how many days from there. Events outside are hidden.
Public Sub ShowFrom (DayTicks As Long, Days As Int)
	mFrom = DayStart(DayTicks)
	mDays = Max(1, Days)
	Rebuild
End Sub

Private Sub DayStart (Ticks As Long) As Long
	Return DateTime.DateParse(DateTime.Date(Ticks))
End Sub

Private Sub Two (Value As Int) As String
	Return NumberFormat(Value, 2, 0)
End Sub

Private Sub TimeText (Minutes As Int) As String
	Return Two(Floor(Minutes / 60)) & ":" & Two(Minutes Mod 60)
End Sub

Private Sub ToneColor (Tone As String) As Int
	Select Tone
		Case "primary"
			Return MUTheme.GetColor(MUTheme.PRIMARY)
		Case "success"
			Return MUTheme.GetColor(MUTheme.SUCCESS_TEXT)
		Case "info"
			Return MUTheme.GetColor(MUTheme.INFO_TEXT)
		Case "warning"
			Return MUTheme.GetColor(MUTheme.WARNING_TEXT)
		Case "destructive"
			Return MUTheme.GetColor(MUTheme.DESTRUCTIVE_TEXT)
	End Select
	Return MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
End Sub

Private Sub NormalizeTone (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "neutral", "primary", "success", "info", "warning", "destructive"
			Return v
	End Select
	Log("MUAgenda: unknown Tone '" & Value & "', using neutral.")
	Return "neutral"
End Sub

'The events that are listed, sorted by day and then by start time.
Private Sub VisibleEvents As List
	Dim result As List
	result.Initialize
	Dim last As Long = mFrom + mDays * DateTime.TicksPerDay
	For Each m As Map In events
		Dim day As Long = m.Get("day")
		If mFrom = 0 Or (day >= mFrom And day < last) Then result.Add(m)
	Next
	'Insertion sort: lists are short and the order of equal events must stay the order they were added in.
	For i = 1 To result.Size - 1
		Dim item As Map = result.Get(i)
		Dim j As Int = i - 1
		Dim moving As Boolean = True
		Do While j >= 0 And moving
			If Before(item, result.Get(j)) Then
				result.Set(j + 1, result.Get(j))
				j = j - 1
			Else
				moving = False
			End If
		Loop
		result.Set(j + 1, item)
	Next
	Return result
End Sub

Private Sub Before (A As Map, B As Map) As Boolean
	Dim da As Long = A.Get("day")
	Dim db As Long = B.Get("day")
	If da <> db Then Return da < db
	Dim sa As Int = A.Get("start")
	Dim sb As Int = B.Get("start")
	Return sa < sb
End Sub

Private Sub DayTitle (Day As Long) As String
	Dim saved As String = DateTime.DateFormat
	DateTime.DateFormat = "EEE, MMM d"
	Dim s As String = DateTime.Date(Day)
	DateTime.DateFormat = saved
	Return s
End Sub

'Height in pixels that fits the days and their events.
Public Sub PreferredHeight As Int
	Dim list As List = VisibleEvents
	If list.Size = 0 Then Return 72dip
	Dim h As Int = 0
	Dim lastDay As Long = -1
	For Each m As Map In list
		Dim day As Long = m.Get("day")
		If day <> lastDay Then
			h = h + HEADER_H
			lastDay = day
		End If
		h = h + ROW_H
	Next
	Return h
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	Dim list As List = VisibleEvents
	Dim w As Int = mBase.Width
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	If list.Size = 0 Then
		Dim empty As B4XView = MUKit.MakeLabel(mBase, mEmptyText, 14, 400, muted, "CENTER", 0, 0, w, 72dip)
		MUNative.SetContentDescription(empty, mEmptyText)
		If mBase.Height <> 72dip Then mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, w, 72dip)
		Return
	End If
	Dim today As Long = DayStart(DateTime.Now)
	Dim y As Int = 0
	Dim lastDay As Long = -1
	For Each m As Map In list
		Dim day As Long = m.Get("day")
		If day <> lastDay Then
			lastDay = day
			Dim title As String = DayTitle(day)
			Dim isToday As Boolean = (day = today)
			Dim weight As Int = 600
			Dim color As Int = fore
			If isToday Then color = MUTheme.GetColor(MUTheme.PRIMARY)
			Dim hl As B4XView = MUKit.MakeLabel(mBase, title, 13, weight, color, "LEFT", 4dip, y, w - 80dip, HEADER_H)
			MUNative.SetHeading(hl, True)
			If isToday Then
				MUNative.SetContentDescription(hl, mTodayText & ", " & title)
				Dim chip As B4XView = xui.CreatePanel("")
				mBase.AddView(chip, w - 70dip, y + 8dip, 66dip, 20dip)
				chip.SetColorAndBorder(MUTheme.Tint(MUTheme.PRIMARY, MUTheme.BACKGROUND), 1dip, MUTheme.TintBorder(MUTheme.PRIMARY, MUTheme.BACKGROUND), 10dip)
				MUNative.SetDecorative(chip)
				Dim tl As B4XView = MUKit.MakeLabel(chip, mTodayText, 11, 600, MUTheme.GetColor(MUTheme.FOREGROUND), "CENTER", 0, 0, 66dip, 20dip)
				MUNative.SetDecorative(tl)
			End If
			Dim line As B4XView = xui.CreatePanel("")
			line.Color = MUTheme.GetColor(MUTheme.BORDER)
			mBase.AddView(line, 0, y + HEADER_H - 1dip, w, 1dip)
			MUNative.SetDecorative(line)
			y = y + HEADER_H
		End If
		Dim tone As String = m.Get("tone")
		Dim allDay As Boolean = (m.Get("start") = 0 And m.Get("end") = 0)
		Dim timeLabel As String = mAllDayText
		If allDay = False Then timeLabel = TimeText(m.Get("start")) & Chr(10) & TimeText(m.Get("end"))
		Dim tt As B4XView = MUKit.MakeLabel(mBase, timeLabel, 12, 500, muted, "RIGHT", 0, y, 56dip, ROW_H)
		tt.SetTextAlignment("CENTER", "RIGHT")
		MUNative.SetDecorative(tt)
		Dim bar As B4XView = xui.CreatePanel("")
		mBase.AddView(bar, 68dip, y + 8dip, 4dip, ROW_H - 16dip)
		bar.SetColorAndBorder(ToneColor(tone), 0, 0, 2dip)
		MUNative.SetDecorative(bar)
		Dim nameLabel As B4XView = MUKit.MakeLabel(mBase, m.Get("title"), 14, 600, fore, "LEFT", 84dip, y + 8dip, w - 88dip, 22dip)
		MUNative.SetSingleLineEllipsis(nameLabel)
		MUNative.SetDecorative(nameLabel)
		Dim place As String = m.Get("place")
		If place <> "" Then
			Dim pl As B4XView = MUKit.MakeLabel(mBase, place, 13, 400, muted, "LEFT", 84dip, y + 30dip, w - 88dip, 20dip)
			MUNative.SetSingleLineEllipsis(pl)
			MUNative.SetDecorative(pl)
		End If
		Dim t As B4XView = xui.CreatePanel("item")
		t.Color = xui.Color_Transparent
		t.Tag = m.Get("index")
		mBase.AddView(t, 0, y, w, ROW_H)
		MUNative.SetRipple(t, MUTheme.WithAlpha(fore, 0.06), MUTheme.ControlRadius, 0)
		Dim say As String = m.Get("title") & ", " & DayTitle(day) & ", "
		If allDay Then say = say & mAllDayText Else say = say & TimeText(m.Get("start")) & " - " & TimeText(m.Get("end"))
		If place <> "" Then say = say & ", " & place
		MUNative.SetContentDescription(t, say)
		y = y + ROW_H
	Next
	If mBase.Height <> y Then mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, w, y)
	MUNative.SetContentDescription(mBase, mDescription)
End Sub

Private Sub item_Click
	If mDisposed Then Return
	Dim t As B4XView = Sender
	Dim index As Int = t.Tag
	MUKit.Raise1(mCallback, mEventName, "_EventClick", index)
End Sub
#if B4J
Private Sub item_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then item_Click
End Sub
#end if

'The title, the day and the time of an event, by the order it was added in.
Public Sub GetTitle (Index As Int) As String
	If Index < 0 Or Index >= events.Size Then Return ""
	Dim m As Map = events.Get(Index)
	Return m.Get("title")
End Sub

Public Sub ApplyTheme
	Rebuild
End Sub

'The words of the control (translate them): the mark on today, "All day" and the text when there is nothing.
Public Sub SetTexts (TodayText As String, AllDayText As String, EmptyText As String)
	mTodayText = TodayText
	mAllDayText = AllDayText
	mEmptyText = EmptyText
	Rebuild
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	If mBase.IsInitialized Then MUNative.SetContentDescription(mBase, Value)
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
