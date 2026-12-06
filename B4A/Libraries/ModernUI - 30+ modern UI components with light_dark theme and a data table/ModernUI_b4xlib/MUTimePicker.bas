B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Placeholder, DisplayName: Placeholder, FieldType: String, DefaultValue: Pick a time
#DesignerProperty: Key: Format, DisplayName: Format, FieldType: String, DefaultValue: auto, List: auto|24h|12h
#DesignerProperty: Key: MinuteStep, DisplayName: Minute step, FieldType: Int, DefaultValue: 5
#DesignerProperty: Key: Invalid, DisplayName: Invalid, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: TimeChanged (Minutes As Int)

'ModernUI time picker (ReUI "time picker"): a field with a clock icon that opens a popover with a column of
'hours, a column of minutes and, in 12 hour mode, AM and PM. The time is a number of minutes since midnight
'(9:30 is 570); Time is -1 while nothing is chosen. Format "auto" follows the device. MinuteStep 5 offers
'0, 5, 10... Tapping outside closes the popover; call HandleBack from Activity_KeyPress for the back button.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private ring, frame, textView, iconView, touch As B4XView
	Private pop As MUPopover
	Private hourSv, minSv As MUScrollBox
	Private hourItems, minItems, ampmItems As List
	Private mPlaceholder As String = "Pick a time"
	Private mFormat As String = "auto"
	Private mStep As Int = 5
	Private mTime As Int = -1
	Private mTentative As Int
	Private mInvalid As Boolean
	Private mEnabled As Boolean = True
	Private mDescription As String
	Private mHourText As String = "Hour"
	Private mMinuteText As String = "Minute"
	Private mSetText As String = "Set"
	Private mOpen, mDisposed As Boolean
	Private Const FRAME_HEIGHT As Int = 36dip
	Private Const ROW_H As Int = 44dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	pop.Initialize(Me, "pop")
	hourItems.Initialize
	minItems.Initialize
	ampmItems.Initialize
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
	If hourItems.IsInitialized = False Then
		pop.Initialize(Me, "pop")
		hourItems.Initialize
		minItems.Initialize
		ampmItems.Initialize
	End If
	mPlaceholder = Props.GetDefault("Placeholder", mPlaceholder)
	mFormat = NormalizeFormat(Props.GetDefault("Format", mFormat))
	mStep = Max(1, Min(30, Props.GetDefault("MinuteStep", mStep)))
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

'True when the clock is shown with 24 hours: by the Format property or, in auto, by the device setting.
Private Sub Is24Hour As Boolean
	If mFormat = "24h" Then Return True
	If mFormat = "12h" Then Return False
#if B4A
	Try
		Dim ba As JavaObject
		ba.InitializeStatic("anywheresoftware.b4a.BA")
		Dim ctx As JavaObject = ba.GetField("applicationContext")
		Dim df As JavaObject
		df.InitializeStatic("android.text.format.DateFormat")
		Return df.RunMethod("is24HourFormat", Array(ctx))
	Catch
		Return True
	End Try
#else if B4J
	'The short time pattern of the system locale says whether the hour is 0 to 23 (H) or 1 to 12 (h).
	Try
		Dim formats As JavaObject
		formats.InitializeStatic("java.text.DateFormat")
		Dim shortFormat As JavaObject = formats.RunMethod("getTimeInstance", Array(3))
		Dim pattern As String = shortFormat.RunMethod("toPattern", Null)
		Return pattern.Contains("H")
	Catch
		Return True
	End Try
#end if
End Sub

Private Sub Two (Value As Int) As String
	Return NumberFormat(Value, 2, 0)
End Sub

Private Sub AmText As String
	Return "AM"
End Sub

Private Sub FormatTime (Minutes As Int) As String
	Dim h As Int = Floor(Minutes / 60)
	Dim m As Int = Minutes Mod 60
	If Is24Hour Then Return Two(h) & ":" & Two(m)
	Dim h12 As Int = h Mod 12
	If h12 = 0 Then h12 = 12
	Dim suffix As String = "AM"
	If h >= 12 Then suffix = "PM"
	Return h12 & ":" & Two(m) & " " & suffix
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
	If mTime >= 0 Then shown = FormatTime(mTime)
	textView.Font = MUTheme.Font(14, 400)
	textView.Text = shown
	If mTime >= 0 Then textView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND) Else textView.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim bmp As B4XBitmap = MUIcons.Render("clock", 16dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 2)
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

'Opens the popover. The user does it by tapping the field.
Public Sub Open
	If mOpen Or mDisposed Or mEnabled = False Then Return
	mOpen = True
	Dim twelve As Boolean = Is24Hour = False
	Dim w As Int = 224dip
	If twelve Then w = 280dip
	Dim h As Int = 340dip
	Dim card As B4XView = pop.Show(mBase, w, h)
	MUNative.SetPaneTitle(card, mPlaceholder)
	If mTime >= 0 Then
		mTentative = mTime
	Else
		mTentative = 9 * 60
	End If
	mTentative = mTentative - (mTentative Mod mStep)
	hourItems.Clear
	minItems.Clear
	ampmItems.Clear
	Dim columns As Int = 2
	If twelve Then columns = 3
	Dim innerW As Int = w - 16dip
	Dim gap As Int = 8dip
	Dim colW As Int = (innerW - gap * (columns - 1)) / columns
	Dim listTop As Int = 36dip
	Dim listH As Int = h - listTop - 64dip
	Dim fore As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim x As Int = 8dip
	MUKit.MakeLabel(card, mHourText, 12, 500, fore, "CENTER", x, 8dip, colW, 24dip)
	Dim hourCount As Int = 24
	If twelve Then hourCount = 12
	hourSv.Initialize(hourCount * ROW_H, False)
	card.AddView(hourSv.View, x, listTop, colW, listH)
	For i = 0 To hourCount - 1
		Dim v As Int = i
		If twelve Then v = i + 1
		AddCell(hourSv.Panel, "hour", hourItems, i * ROW_H, colW, v, "" & v)
	Next
	x = x + colW + gap
	MUKit.MakeLabel(card, mMinuteText, 12, 500, fore, "CENTER", x, 8dip, colW, 24dip)
	Dim minCount As Int = Ceil(60 / mStep)
	minSv.Initialize(minCount * ROW_H, False)
	card.AddView(minSv.View, x, listTop, colW, listH)
	For i = 0 To minCount - 1
		AddCell(minSv.Panel, "minute", minItems, i * ROW_H, colW, i * mStep, Two(i * mStep))
	Next
	If twelve Then
		x = x + colW + gap
		MUKit.MakeLabel(card, "AM / PM", 12, 500, fore, "CENTER", x, 8dip, colW, 24dip)
		Dim ampmPanel As B4XView = xui.CreatePanel("")
		card.AddView(ampmPanel, x, listTop, colW, 2 * ROW_H)
		AddCell(ampmPanel, "ampm", ampmItems, 0, colW, 0, "AM")
		AddCell(ampmPanel, "ampm", ampmItems, ROW_H, colW, 1, "PM")
	End If
	Dim done As MUButton
	done.Initialize(Me, "done")
	done.Text = mSetText
	done.AddToParent(card, 8dip, h - 56dip, w - 16dip, 48dip)
	RefreshCells
	ApplyTheme
	Sleep(60)
	If mOpen Then
		ScrollTo(hourSv, SelectedHourIndex, listH)
		ScrollTo(minSv, Round(Mod2(mTentative) / mStep), listH)
	End If
End Sub

Private Sub Mod2 (Minutes As Int) As Int
	Return Minutes Mod 60
End Sub

Private Sub SelectedHourIndex As Int
	Dim h As Int = Floor(mTentative / 60)
	If Is24Hour Then Return h
	Dim h12 As Int = h Mod 12
	If h12 = 0 Then h12 = 12
	Return h12 - 1
End Sub

Private Sub ScrollTo (Sv As MUScrollBox, Index As Int, ViewH As Int)
	Sv.ScrollPosition = Max(0, Index * ROW_H - (ViewH - ROW_H) / 2)
End Sub

Private Sub AddCell (Parent As B4XView, EventName As String, Items As List, Top As Int, Width As Int, Value As Int, Text As String)
	Dim cell As B4XView = xui.CreatePanel(EventName)
	cell.Tag = Value
	Parent.AddView(cell, 0, Top, Width, ROW_H)
	Dim lbl As B4XView = MUKit.MakeLabel(cell, Text, 15, 500, MUTheme.GetColor(MUTheme.FOREGROUND), "CENTER", 0, 0, Width, ROW_H)
	MUNative.SetDecorative(lbl)
	MUNative.SetContentDescription(cell, Text)
	Items.Add(cell)
End Sub

'Paints the selected hour, minute and AM or PM.
Private Sub RefreshCells
	Dim twelve As Boolean = Is24Hour = False
	Dim h As Int = Floor(mTentative / 60)
	Dim selHour As Int = h
	If twelve Then
		selHour = h Mod 12
		If selHour = 0 Then selHour = 12
	End If
	Dim selMinute As Int = mTentative Mod 60
	Dim selAmPm As Int = 0
	If h >= 12 Then selAmPm = 1
	PaintColumn(hourItems, selHour)
	PaintColumn(minItems, selMinute)
	PaintColumn(ampmItems, selAmPm)
End Sub

Private Sub PaintColumn (Items As List, Selected As Int)
	For Each cell As B4XView In Items
		Dim value As Int = cell.Tag
		Dim lbl As B4XView = cell.GetView(0)
		If value = Selected Then
			cell.SetColorAndBorder(MUTheme.GetColor(MUTheme.PRIMARY), 0, 0, MUTheme.ControlRadius)
			lbl.TextColor = MUTheme.GetColor(MUTheme.PRIMARY_FOREGROUND)
		Else
			cell.Color = xui.Color_Transparent
			lbl.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
		End If
		MUNative.SetSelected(cell, value = Selected)
	Next
End Sub

Private Sub hour_Click
	Dim c As B4XView = Sender
	Dim value As Int = c.Tag
	Dim h As Int = Floor(mTentative / 60)
	If Is24Hour Then
		h = value
	Else
		Dim pm As Boolean = (h >= 12)
		h = value Mod 12
		If pm Then h = h + 12
	End If
	mTentative = h * 60 + (mTentative Mod 60)
	RefreshCells
End Sub
#if B4J
Private Sub hour_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then hour_Click
End Sub
#end if

Private Sub minute_Click
	Dim c As B4XView = Sender
	Dim value As Int = c.Tag
	mTentative = Floor(mTentative / 60) * 60 + value
	RefreshCells
End Sub
#if B4J
Private Sub minute_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then minute_Click
End Sub
#end if

Private Sub ampm_Click
	Dim c As B4XView = Sender
	Dim value As Int = c.Tag
	Dim h As Int = Floor(mTentative / 60)
	h = h Mod 12
	If value = 1 Then h = h + 12
	mTentative = h * 60 + (mTentative Mod 60)
	RefreshCells
End Sub
#if B4J
Private Sub ampm_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then ampm_Click
End Sub
#end if

Private Sub done_Click
	mTime = mTentative
	Close
	MUKit.Raise1(mCallback, mEventName, "_TimeChanged", mTime)
End Sub
#if B4J
Private Sub done_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then done_Click
End Sub
#end if

Private Sub pop_Closed
	mOpen = False
	ApplyTheme
End Sub

'Closes the popover without changing the time.
Public Sub Close
	If mOpen = False Then Return
	pop.Close
End Sub

Public Sub IsOpen As Boolean
	Return mOpen
End Sub

'Call it from Activity_KeyPress: closes the popover and returns True when the back button was used on it.
Public Sub HandleBack As Boolean
	Return pop.HandleBack
End Sub

'The words in the popover (translate them): the two column titles and the button that confirms.
Public Sub SetTexts (HourText As String, MinuteText As String, SetText As String)
	mHourText = HourText
	mMinuteText = MinuteText
	mSetText = SetText
End Sub

Private Sub NormalizeFormat (Value As String) As String
	Dim v As String = Value.ToLowerCase
	If v = "auto" Or v = "24h" Or v = "12h" Then Return v
	Log("MUTimePicker: unknown Format '" & Value & "', using auto.")
	Return "auto"
End Sub

'Minutes since midnight, or -1 when nothing is chosen. Setting it does not raise TimeChanged.
Public Sub setTime (Minutes As Int)
	If Minutes < 0 Then mTime = -1 Else mTime = Minutes Mod 1440
	ApplyTheme
End Sub

Public Sub getTime As Int
	Return mTime
End Sub

Public Sub getHour As Int
	If mTime < 0 Then Return -1
	Return Floor(mTime / 60)
End Sub

Public Sub getMinute As Int
	If mTime < 0 Then Return -1
	Return mTime Mod 60
End Sub

Public Sub setFormat (Value As String)
	mFormat = NormalizeFormat(Value)
	ApplyTheme
End Sub

Public Sub getFormat As String
	Return mFormat
End Sub

Public Sub setMinuteStep (Value As Int)
	mStep = Max(1, Min(30, Value))
End Sub

Public Sub getMinuteStep As Int
	Return mStep
End Sub

Public Sub setPlaceholder (Value As String)
	mPlaceholder = Value
	ApplyTheme
End Sub

Public Sub getPlaceholder As String
	Return mPlaceholder
End Sub

Public Sub setInvalid (Value As Boolean)
	mInvalid = Value
	ApplyTheme
End Sub

Public Sub getInvalid As Boolean
	Return mInvalid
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

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	pop.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
