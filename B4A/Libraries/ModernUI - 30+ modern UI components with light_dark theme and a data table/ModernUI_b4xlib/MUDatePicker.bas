B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Placeholder, DisplayName: Placeholder, FieldType: String, DefaultValue: Pick a date
#DesignerProperty: Key: Invalid, DisplayName: Invalid, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: DateChanged (Ticks As Long)

'ModernUI date picker (ReUI "date picker"): a field with a calendar icon that opens an MUCalendar in a
'popover below it. The date is shown in the format of the device. Dates are ticks (milliseconds, as
'DateTime.Now); Date is 0 while nothing is chosen. Min and Max grey out the days outside them.
'Tapping outside closes the calendar; call HandleBack from Activity_KeyPress for the back button.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private ring, frame, textView, iconView, touch As B4XView
	Private pop As MUPopover
	Private cal As MUCalendar
	Private mPlaceholder As String = "Pick a date"
	Private mDate, mMin, mMax As Long
	Private mInvalid As Boolean
	Private mEnabled As Boolean = True
	Private mDescription As String
	Private mPreviousText As String = "Previous month"
	Private mNextText As String = "Next month"
	Private mOpen, mDisposed As Boolean
	Private Const FRAME_HEIGHT As Int = 36dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	pop.Initialize(Me, "pop")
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
	mPlaceholder = Props.GetDefault("Placeholder", mPlaceholder)
	mInvalid = Props.GetDefault("Invalid", mInvalid)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	ring = xui.CreatePanel("")
	frame = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	textView = l
	textView.SetTextAlignment("CENTER", "LEFT")
	MUNative.SetSingleLineEllipsis(textView)
	MUNative.SetDecorative(textView)
	Dim iv As ImageView
	iv.Initialize("")
	iconView = iv
	MUNative.SetDecorative(iconView)
	touch = xui.CreatePanel("touch")
	touch.Color = xui.Color_Transparent
	mBase.AddView(ring, 0, 0, 1dip, 1dip)
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(iconView, 0, 0, 1dip, 1dip)
	mBase.AddView(textView, 0, 0, 1dip, 1dip)
	mBase.AddView(touch, 0, 0, 1dip, 1dip)
	MUNative.SetClipChildren(mBase, False)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If frame.IsInitialized = False Then Return
	Dim ringSize As Int = 3dip
	Dim h As Int = Min(Height, FRAME_HEIGHT)
	Dim top As Int = (Height - h) / 2
	frame.SetLayoutAnimated(0, 0, top, Width, h)
	ring.SetLayoutAnimated(0, -ringSize, top - ringSize, Width + 2 * ringSize, h + 2 * ringSize)
	iconView.SetLayoutAnimated(0, 12dip, top + (h - 16dip) / 2, 16dip, 16dip)
	textView.SetLayoutAnimated(0, 12dip + 16dip + 8dip, top, Max(1dip, Width - 12dip - 16dip - 8dip - 12dip), h)
	touch.SetLayoutAnimated(0, 0, 0, Width, Height)
	MUNative.SetRipple2(touch, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.06), MUTheme.ControlRadius, 0, top)
End Sub

'The date written the way the device does it ("Nov 28, 2026").
Private Sub FormatDate (Ticks As Long) As String
	Dim formats As JavaObject
	formats.InitializeStatic("java.text.DateFormat")
	Dim df As JavaObject = formats.RunMethodJO("getDateInstance", Array(2))
	Dim d As JavaObject
	d.InitializeNewInstance("java.util.Date", Array(Ticks))
	Return df.RunMethod("format", Array(d))
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim borderColor As Int = MUTheme.GetColor(MUTheme.CONTROL)
	Dim ringColor As Int = 0
	If mInvalid Then
		borderColor = MUTheme.GetColor(MUTheme.DESTRUCTIVE)
		Dim alpha As Float = 0.2
		If MUTheme.IsDark Then alpha = 0.4
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.DESTRUCTIVE), alpha)
	Else If mOpen Then
		borderColor = MUTheme.GetColor(MUTheme.RING)
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), 0.5)
	End If
	frame.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 1dip, borderColor, MUTheme.ControlRadius)
	If ringColor <> 0 Then
		ring.SetColorAndBorder(xui.Color_Transparent, 3dip, ringColor, MUTheme.ControlRadius + 3dip)
		ring.Visible = True
	Else
		ring.Visible = False
	End If
	Dim shown As String = mPlaceholder
	If mDate <> 0 Then shown = FormatDate(mDate)
	textView.Font = MUTheme.Font(14, 400)
	textView.Text = shown
	If mDate <> 0 Then textView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND) Else textView.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim bmp As B4XBitmap = MUIcons.Render("calendar", 16dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 2)
	If bmp.IsInitialized Then iconView.SetBitmap(bmp)
	touch.Enabled = mEnabled
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	Dim word As String = MUTheme.GetCollapsedText
	If mOpen Then word = MUTheme.GetExpandedText
	Dim description As String = shown & ", " & word
	If mDescription <> "" Then description = mDescription & ", " & description
	MUNative.SetContentDescription(touch, description)
End Sub

Private Sub touch_Click
	If mDisposed Or mEnabled = False Then Return
	If mOpen Then Close Else Open
End Sub
#if B4J
Private Sub touch_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then touch_Click
End Sub
#end if

'Opens the calendar. The user does it by tapping the field.
Public Sub Open
	If mOpen Or mDisposed Or mEnabled = False Then Return
	mOpen = True
	Dim w As Int = 304dip
	'The calendar has to be initialized before it can tell its height (its constants are set there).
	cal.Initialize(Me, "cal")
	Dim calendarHeight As Int = cal.PreferredHeight(w)
	Dim card As B4XView = pop.Show(mBase, w, calendarHeight + 16dip)
	cal.AddToParent(card, 8dip, 8dip, card.Width - 16dip, calendarHeight)
	cal.SetButtonTexts(mPreviousText, mNextText)
	cal.setMin(mMin)
	cal.setMax(mMax)
	If mDate <> 0 Then cal.SetDate(mDate)
	MUNative.SetPaneTitle(card, mPlaceholder)
	ApplyTheme
End Sub

Private Sub cal_DateChanged (Ticks As Long)
	mDate = Ticks
	Close
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_DateChanged", 1) Then
		CallSub2(mCallback, mEventName & "_DateChanged", Ticks)
	End If
End Sub

Private Sub pop_Closed
	mOpen = False
	ApplyTheme
End Sub

'Closes the calendar without changing the date.
Public Sub Close
	If mOpen = False Then Return
	pop.Close
End Sub

Public Sub IsOpen As Boolean
	Return mOpen
End Sub

'Call it from Activity_KeyPress: closes the calendar and returns True when the back button was used on it.
Public Sub HandleBack As Boolean
	Return pop.HandleBack
End Sub


'The words TalkBack reads for the two month buttons of the calendar (translate them).
Public Sub SetButtonTexts (PreviousText As String, NextText As String)
	mPreviousText = PreviousText
	mNextText = NextText
End Sub

'The chosen date in ticks, or 0 when nothing is chosen. Setting it does not raise DateChanged.
Public Sub setDate (Ticks As Long)
	mDate = Ticks
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getDate As Long
	Return mDate
End Sub

'The earliest date that can be chosen (ticks, 0 for no limit).
Public Sub setMin (Ticks As Long)
	mMin = Ticks
End Sub

Public Sub getMin As Long
	Return mMin
End Sub

'The latest date that can be chosen (ticks, 0 for no limit).
Public Sub setMax (Ticks As Long)
	mMax = Ticks
End Sub

Public Sub getMax As Long
	Return mMax
End Sub

Public Sub setPlaceholder (Value As String)
	mPlaceholder = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getPlaceholder As String
	Return mPlaceholder
End Sub

Public Sub setInvalid (Value As Boolean)
	mInvalid = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getInvalid As Boolean
	Return mInvalid
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

'What the field is for ("Birthday"). TalkBack reads it before the chosen date.
Public Sub setContentDescription (Value As String)
	mDescription = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	pop.Dispose
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
