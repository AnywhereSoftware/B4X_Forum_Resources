B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Text, DisplayName: Text, FieldType: String, DefaultValue: Option
#DesignerProperty: Key: Group, DisplayName: Group, FieldType: String, DefaultValue: group1
#DesignerProperty: Key: Checked, DisplayName: Checked, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: ValueChanged (Value As Boolean)

'ModernUI radio button (ReUI look). Radios that share a parent and the same Group behave as one set:
'checking one unchecks the others. ValueChanged is raised only by the radio the user taps.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private circle, dot, labelView, touch As B4XView
	Private mText As String = "Option"
	Private mGroup As String = "group1"
	Private mChecked, mDisposed As Boolean
	Private mEnabled As Boolean = True
	Private mDescription As String
	Private Const CIRCLE_SIZE As Int = 20dip
	Private Const DOT_SIZE As Int = 10dip
	Private Const TEXT_GAP As Int = 8dip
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
	mText = Props.GetDefault("Text", mText)
	mGroup = Props.GetDefault("Group", mGroup)
	mChecked = Props.GetDefault("Checked", mChecked)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	circle = xui.CreatePanel("")
	dot = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	labelView = l
	MUNative.SetSingleLineEllipsis(labelView)
	labelView.SetTextAlignment("CENTER", "LEFT")
	touch = xui.CreatePanel("touch")
	touch.Color = xui.Color_Transparent
	mBase.AddView(circle, 0, 0, CIRCLE_SIZE, CIRCLE_SIZE)
	mBase.AddView(dot, 0, 0, DOT_SIZE, DOT_SIZE)
	mBase.AddView(labelView, 0, 0, 1dip, 1dip)
	mBase.AddView(touch, 0, 0, 1dip, 1dip)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
	If mChecked Then UncheckGroupMates
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If circle.IsInitialized = False Then Return
	Dim top As Int = (Height - CIRCLE_SIZE) / 2
	circle.SetLayoutAnimated(0, 0, top, CIRCLE_SIZE, CIRCLE_SIZE)
	dot.SetLayoutAnimated(0, (CIRCLE_SIZE - DOT_SIZE) / 2, top + (CIRCLE_SIZE - DOT_SIZE) / 2, DOT_SIZE, DOT_SIZE)
	labelView.SetLayoutAnimated(0, CIRCLE_SIZE + TEXT_GAP, 0, Max(1dip, Width - CIRCLE_SIZE - TEXT_GAP), Height)
	touch.SetLayoutAnimated(0, 0, 0, Width, Height)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim edge As Int = MUTheme.GetColor(MUTheme.CONTROL)
	If mChecked Then edge = MUTheme.GetColor(MUTheme.PRIMARY)
	circle.SetColorAndBorder(xui.Color_Transparent, 1dip, edge, CIRCLE_SIZE / 2)
	dot.SetColorAndBorder(MUTheme.GetColor(MUTheme.PRIMARY), 0, 0, DOT_SIZE / 2)
	dot.Visible = mChecked
	labelView.Font = MUTheme.Font(14, 400)
	labelView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	labelView.Text = mText
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	touch.Enabled = mEnabled
	Dim description As String = mDescription
	If description = "" Then description = mText
	Dim state As String = MUTheme.GetOffText
	If mChecked Then state = MUTheme.GetOnText
	MUNative.SetContentDescription(touch, description & ", " & state)
End Sub

Private Sub touch_Click
	If mDisposed Or mEnabled = False Or mChecked Then Return
	mChecked = True
	UncheckGroupMates
	ApplyTheme
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_ValueChanged", 1) Then
		CallSub2(mCallback, mEventName & "_ValueChanged", True)
	End If
End Sub
#if B4J
Private Sub touch_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then touch_Click
End Sub
#end if

Private Sub UncheckGroupMates
	If mBase.IsInitialized = False Or mGroup = "" Then Return
	If mBase.Parent.IsInitialized = False Then Return
	For Each v As B4XView In mBase.Parent.GetAllViewsRecursive
		Dim t As Object = v.Tag
		If t <> Null Then
			If MUNative.HasSub(t, "UncheckIfInGroup", 2) Then CallSub3(t, "UncheckIfInGroup", mGroup, mBase)
		End If
	Next
End Sub

'Called by the other radios of the group. Not for your code.
Public Sub UncheckIfInGroup (GroupName As String, Except As B4XView)
	If mDisposed Or mChecked = False Then Return
	If GroupName <> mGroup Then Return
	If Except = mBase Then Return
	mChecked = False
	ApplyTheme
End Sub

Public Sub setText (Value As String)
	mText = Value
	ApplyTheme
End Sub

Public Sub getText As String
	Return mText
End Sub

'Radios with the same group and the same parent are mutually exclusive.
Public Sub setGroup (Value As String)
	mGroup = Value
End Sub

Public Sub getGroup As String
	Return mGroup
End Sub

'Changing it by code does not raise ValueChanged. Checking by code does not uncheck the others.
Public Sub setChecked (Value As Boolean)
	mChecked = Value
	If mChecked Then UncheckGroupMates
	ApplyTheme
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
