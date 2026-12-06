B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Text, DisplayName: Text, FieldType: String, DefaultValue: Checkbox
#DesignerProperty: Key: Checked, DisplayName: Checked, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: ValueChanged (Value As Boolean)

'ModernUI checkbox (ReUI look): a 20dip box and a label. The whole row is the hit area (use 48dip height).
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private box, tick, labelView, touch As B4XView
	Private cvs As B4XCanvas
	Private mCanvasReady As Boolean
	Private mText As String = "Checkbox"
	Private mChecked, mDisposed As Boolean
	Private mEnabled As Boolean = True
	Private mDescription As String
	Private Const BOX_SIZE As Int = 20dip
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
	mChecked = Props.GetDefault("Checked", mChecked)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	box = xui.CreatePanel("")
	tick = xui.CreatePanel("")
	tick.Color = xui.Color_Transparent
	Dim l As Label
	l.Initialize("")
	labelView = l
	MUNative.SetSingleLineEllipsis(labelView)
	labelView.SetTextAlignment("CENTER", "LEFT")
	touch = xui.CreatePanel("touch")
	touch.Color = xui.Color_Transparent
	mBase.AddView(box, 0, 0, BOX_SIZE, BOX_SIZE)
	mBase.AddView(tick, 0, 0, BOX_SIZE, BOX_SIZE)
	mBase.AddView(labelView, 0, 0, 1dip, 1dip)
	mBase.AddView(touch, 0, 0, 1dip, 1dip)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If box.IsInitialized = False Then Return
	Dim top As Int = (Height - BOX_SIZE) / 2
	box.SetLayoutAnimated(0, 0, top, BOX_SIZE, BOX_SIZE)
	tick.SetLayoutAnimated(0, 0, top, BOX_SIZE, BOX_SIZE)
	labelView.SetLayoutAnimated(0, BOX_SIZE + TEXT_GAP, 0, Max(1dip, Width - BOX_SIZE - TEXT_GAP), Height)
	touch.SetLayoutAnimated(0, 0, 0, Width, Height)
	If mCanvasReady = False Then
		cvs.Initialize(tick)
		mCanvasReady = True
	End If
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	If mChecked Then
		box.SetColorAndBorder(MUTheme.GetColor(MUTheme.PRIMARY), 1dip, MUTheme.GetColor(MUTheme.PRIMARY), 4dip)
	Else
		box.SetColorAndBorder(xui.Color_Transparent, 1dip, MUTheme.GetColor(MUTheme.CONTROL), 4dip)
	End If
	labelView.Font = MUTheme.Font(14, 400)
	labelView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	labelView.Text = mText
	DrawTick
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	touch.Enabled = mEnabled
	Dim description As String = mDescription
	If description = "" Then description = mText
	Dim state As String = MUTheme.GetOffText
	If mChecked Then state = MUTheme.GetOnText
	MUNative.SetContentDescription(touch, description & ", " & state)
End Sub

Private Sub DrawTick
	If mCanvasReady = False Then Return
	cvs.ClearRect(cvs.TargetRect)
	If mChecked Then
		Dim color As Int = MUTheme.GetColor(MUTheme.PRIMARY_FOREGROUND)
		Dim s As Float = BOX_SIZE
		cvs.DrawLine(s * 0.25, s * 0.52, s * 0.43, s * 0.70, color, 2dip)
		cvs.DrawLine(s * 0.43, s * 0.70, s * 0.76, s * 0.32, color, 2dip)
	End If
	cvs.Invalidate
End Sub

Private Sub touch_Click
	If mDisposed Or mEnabled = False Then Return
	mChecked = Not(mChecked)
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

Public Sub setText (Value As String)
	mText = Value
	ApplyTheme
End Sub

Public Sub getText As String
	Return mText
End Sub

'Changing it by code does not raise ValueChanged.
Public Sub setChecked (Value As Boolean)
	mChecked = Value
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

'Read by TalkBack together with the state (On or Off). Empty means the visible text.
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
