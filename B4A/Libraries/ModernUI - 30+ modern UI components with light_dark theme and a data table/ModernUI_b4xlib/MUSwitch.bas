B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Checked, DisplayName: Checked, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: ValueChanged (Value As Boolean)

'ModernUI switch (ReUI look): 40x22dip track, 18dip thumb. The base view is the hit area (at least 48dip).
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private track, thumb, touch As B4XView
	Private mChecked As Boolean
	Private mEnabled As Boolean = True
	Private mDescription As String = "Switch"
	Private mDisposed As Boolean
	Private Const TRACK_W As Int = 40dip
	Private Const TRACK_H As Int = 22dip
	Private Const THUMB_SIZE As Int = 18dip
	Private Const GAP As Int = 2dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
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
	mChecked = Props.GetDefault("Checked", mChecked)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	track = xui.CreatePanel("")
	thumb = xui.CreatePanel("")
	touch = xui.CreatePanel("touch")
	touch.Color = xui.Color_Transparent
	mBase.AddView(track, 0, 0, 1dip, 1dip)
	mBase.AddView(thumb, 0, 0, 1dip, 1dip)
	mBase.AddView(touch, 0, 0, 1dip, 1dip)
	Layout(mBase.Width, mBase.Height, 0)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height, 0)
End Sub

Private Sub Layout (Width As Double, Height As Double, Duration As Int)
	If track.IsInitialized = False Then Return
	Dim left As Int = (Width - TRACK_W) / 2
	Dim top As Int = (Height - TRACK_H) / 2
	track.SetLayoutAnimated(0, left, top, TRACK_W, TRACK_H)
	Dim thumbLeft As Int = left + GAP
	If mChecked Then thumbLeft = left + TRACK_W - GAP - THUMB_SIZE
	thumb.SetLayoutAnimated(Duration, thumbLeft, top + GAP, THUMB_SIZE, THUMB_SIZE)
	touch.SetLayoutAnimated(0, 0, 0, Width, Height)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim fill As Int = MUTheme.GetColor(MUTheme.CONTROL)
	If mChecked Then fill = MUTheme.GetColor(MUTheme.PRIMARY)
	track.SetColorAndBorder(fill, 0, 0, TRACK_H / 2)
	thumb.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 0, 0, THUMB_SIZE / 2)
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	touch.Enabled = mEnabled
	Dim state As String = MUTheme.GetOffText
	If mChecked Then state = MUTheme.GetOnText
	MUNative.SetContentDescription(touch, mDescription & ", " & state)
End Sub

Private Sub touch_Click
	If mDisposed Or mEnabled = False Then Return
	mChecked = Not(mChecked)
	Layout(mBase.Width, mBase.Height, MUNative.Duration(150))
	ApplyTheme
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_ValueChanged", 1) Then
		CallSub2(mCallback, mEventName & "_ValueChanged", mChecked)
	End If
End Sub
#if B4J
Private Sub touch_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then touch_Click
End Sub
#end if

'Changing it by code does not raise ValueChanged.
Public Sub setChecked (Value As Boolean)
	mChecked = Value
	If mBase.IsInitialized Then
		Layout(mBase.Width, mBase.Height, MUNative.Duration(150))
		ApplyTheme
	End If
End Sub

Public Sub getChecked As Boolean
	Return mChecked
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

'Read by TalkBack together with the state (On or Off).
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
	If touch.IsInitialized Then touch.Enabled = False
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
