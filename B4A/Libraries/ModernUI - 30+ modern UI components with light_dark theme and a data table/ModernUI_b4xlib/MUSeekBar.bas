B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: ValueChanged (Value As Int, UserChanged As Boolean)

'Internal input layer of MUSlider (not a public component): a native SeekBar on B4A (dragging, keys and the TalkBack slider
'gestures come for free) and, on B4J, a transparent panel that turns the mouse position into a whole value. The slider draws
'the track and the thumb itself. It raises EventName_ValueChanged (Value, UserChanged) on the callback.
Sub Class_Globals
	Private xui As XUI
	Private mCallback As Object
	Private mEvent As String
	Private mView As B4XView
	Private mMax As Int = 100
	Private mValue As Int
	Private mThumb As Int = 16dip
#if B4A
	Private sb As SeekBar
#else if B4J
	Private mDown As Boolean
#end if
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
#if B4A
	sb.Initialize("sb")
	mView = sb
#else if B4J
	mView = xui.CreatePanel("sb")
	mView.Color = xui.Color_Transparent
	MUDesktop.RegisterKeys(mView, Me, "sb_Key")
#end if
End Sub

Public Sub getView As B4XView
	Return mView
End Sub

'Width in pixels of the thumb that is drawn: the travel of the pointer is the view width minus it.
Public Sub SetThumb (ThumbPx As Int)
	mThumb = ThumbPx
End Sub

Public Sub setMax (Value As Int)
	mMax = Max(1, Value)
#if B4A
	sb.Max = mMax
#else if B4J
	mValue = Min(mValue, mMax)
#end if
End Sub

Public Sub getMax As Int
#if B4A
	Return sb.Max
#else if B4J
	Return mMax
#end if
End Sub

'Changing it by code raises ValueChanged with UserChanged False, as the SeekBar does.
Public Sub setValue (Value As Int)
#if B4A
	sb.Value = Value
#else if B4J
	Dim v As Int = Max(0, Min(mMax, Value))
	If v = mValue Then Return
	mValue = v
	If mCallback = Null Then Return
	If xui.SubExists(mCallback, mEvent & "_ValueChanged", 2) Then CallSub3(mCallback, mEvent & "_ValueChanged", v, False)
#end if
End Sub

Public Sub getValue As Int
#if B4A
	Return sb.Value
#else if B4J
	Return mValue
#end if
End Sub

#if B4A
Private Sub sb_ValueChanged (Value As Int, UserChanged As Boolean)
	If mCallback = Null Then Return
	If xui.SubExists(mCallback, mEvent & "_ValueChanged", 2) Then CallSub3(mCallback, mEvent & "_ValueChanged", Value, UserChanged)
End Sub
#else if B4J
'Arrow keys, Home, End and Page Up / Down while the slider has the keyboard (MUDesktop sends them).
Private Sub sb_Key (Code As String)
	Dim stepSize As Int = 1
	Dim v As Int = mValue
	Select Code
		Case "LEFT", "DOWN"
			v = v - stepSize
		Case "RIGHT", "UP"
			v = v + stepSize
		Case "PAGE_DOWN"
			v = v - Max(1, mMax / 10)
		Case "PAGE_UP"
			v = v + Max(1, mMax / 10)
		Case "HOME"
			v = 0
		Case "END"
			v = mMax
	End Select
	v = Max(0, Min(mMax, v))
	If v = mValue Then Return
	mValue = v
	If mCallback = Null Then Return
	If xui.SubExists(mCallback, mEvent & "_ValueChanged", 2) Then CallSub3(mCallback, mEvent & "_ValueChanged", v, True)
End Sub

'Action 0 is the press, 2 the drag and 1 the release.
Private Sub sb_Touch (Action As Int, X As Float, Y As Float)
	If mView.Enabled = False Then Return
	If Action = 0 Then mDown = True
	If mDown = False Then Return
	If Action = 1 Then mDown = False
	Dim span As Float = Max(1, mView.Width - mThumb)
	Dim fraction As Float = Max(0, Min(1, (X - mThumb / 2) / span))
	Dim v As Int = Round(fraction * mMax)
	If v = mValue Then Return
	mValue = v
	If mCallback = Null Then Return
	If xui.SubExists(mCallback, mEvent & "_ValueChanged", 2) Then CallSub3(mCallback, mEvent & "_ValueChanged", v, True)
End Sub
#end if
