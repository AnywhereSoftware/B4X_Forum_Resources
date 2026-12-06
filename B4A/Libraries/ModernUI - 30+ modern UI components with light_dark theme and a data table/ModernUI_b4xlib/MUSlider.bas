B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Min, DisplayName: Min, FieldType: Int, DefaultValue: 0
#DesignerProperty: Key: Max, DisplayName: Max, FieldType: Int, DefaultValue: 100
#DesignerProperty: Key: Step, DisplayName: Step, FieldType: Int, DefaultValue: 1
#DesignerProperty: Key: Value, DisplayName: Value, FieldType: Int, DefaultValue: 0
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: ValueChanged (Value As Double)

'ModernUI slider (ReUI look): a 6dip track, a primary range and a 16dip thumb. The base view is the
'touch area, so give it at least 48dip of height: the whole area drags the thumb.
'The drawing is ours but the input is a native SeekBar laid over it and made invisible, so dragging,
'the keyboard and the TalkBack slider gestures (swipe up and down to change the value) work like in
'any Android slider. Value, Min, Max and Step are numbers (Double): Step 5 gives 0, 5, 10...
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private track, rangeView, ring, thumb, seekView As B4XView
	Private seek As MUSeekBar
	Private mMin As Double = 0
	Private mMax As Double = 100
	Private mStep As Double = 1
	Private mValue As Double
	Private mEnabled As Boolean = True
	Private mDescription As String = "Slider"
	Private mDisposed As Boolean
	Private mRingToken As Int
	Private Const TRACK_H As Int = 6dip
	Private Const THUMB_SIZE As Int = 16dip
	Private Const RING_W As Int = 4dip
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
	mMin = Props.GetDefault("Min", mMin)
	mMax = Props.GetDefault("Max", mMax)
	mStep = Props.GetDefault("Step", mStep)
	mValue = Props.GetDefault("Value", mValue)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	If mStep <= 0 Then mStep = 1
	If mMax <= mMin Then mMax = mMin + mStep
	mBase.Color = xui.Color_Transparent
	track = xui.CreatePanel("")
	rangeView = xui.CreatePanel("")
	ring = xui.CreatePanel("")
	thumb = xui.CreatePanel("")
	seek.Initialize(Me, "seek")
	seek.SetThumb(THUMB_SIZE)
	seekView = seek.View
	mBase.AddView(track, 0, 0, 1dip, 1dip)
	mBase.AddView(rangeView, 0, 0, 1dip, 1dip)
	mBase.AddView(ring, 0, 0, 1dip, 1dip)
	mBase.AddView(thumb, 0, 0, 1dip, 1dip)
	'The native bar goes last so it receives the touches.
	mBase.AddView(seekView, 0, 0, 1dip, 1dip)
	MUNative.SetClipChildren(mBase, False)
	MUNative.PrepareSeekBar(seekView, THUMB_SIZE)
	ring.Visible = False
	ConfigureSeek
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

'Number of steps between Min and Max, as the native bar counts them.
Private Sub StepCount As Int
	Return Max(1, Round((mMax - mMin) / mStep))
End Sub

Private Sub ConfigureSeek
	seek.Max = StepCount
	mValue = Snap(mValue)
	seek.Value = Round((mValue - mMin) / mStep)
End Sub

'Keeps a value inside Min and Max and on a step.
Private Sub Snap (Value As Double) As Double
	Dim steps As Int = Round((Min(mMax, Max(mMin, Value)) - mMin) / mStep)
	Return Round2(Min(mMax, mMin + steps * mStep), 6)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If track.IsInitialized = False Then Return
	Dim trackTop As Int = (Height - TRACK_H) / 2
	Dim thumbTop As Int = (Height - THUMB_SIZE) / 2
	Dim span As Int = Max(0, Width - THUMB_SIZE)
	Dim fraction As Float = 0
	If seek.Max > 0 Then fraction = seek.Value / seek.Max
	Dim thumbLeft As Int = Round(fraction * span)
	track.SetLayoutAnimated(0, 0, trackTop, Width, TRACK_H)
	rangeView.SetLayoutAnimated(0, 0, trackTop, thumbLeft + THUMB_SIZE / 2, TRACK_H)
	ring.SetLayoutAnimated(0, thumbLeft - RING_W, thumbTop - RING_W, THUMB_SIZE + 2 * RING_W, THUMB_SIZE + 2 * RING_W)
	thumb.SetLayoutAnimated(0, thumbLeft, thumbTop, THUMB_SIZE, THUMB_SIZE)
	seekView.SetLayoutAnimated(0, 0, 0, Width, Height)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	track.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, TRACK_H / 2)
	rangeView.SetColorAndBorder(MUTheme.GetColor(MUTheme.PRIMARY), 0, 0, TRACK_H / 2)
	ring.SetColorAndBorder(MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), 0.5), 0, 0, (THUMB_SIZE + 2 * RING_W) / 2)
	thumb.SetColorAndBorder(xui.Color_White, 1dip, MUTheme.GetColor(MUTheme.PRIMARY), THUMB_SIZE / 2)
	seekView.Enabled = mEnabled
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	MUNative.SetContentDescription(seekView, mDescription)
End Sub

Private Sub seek_ValueChanged (Value As Int, UserChanged As Boolean)
	If track.IsInitialized = False Or mDisposed Then Return
	mValue = Round2(Min(mMax, mMin + Value * mStep), 6)
	Layout(mBase.Width, mBase.Height)
	If UserChanged = False Then Return
	ShowRing
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_ValueChanged", 1) Then
		CallSub2(mCallback, mEventName & "_ValueChanged", mValue)
	End If
End Sub

'A halo around the thumb while the user drags it; it goes away shortly after the last change.
Private Sub ShowRing
	mRingToken = mRingToken + 1
	Dim token As Int = mRingToken
	ring.Visible = True
	Sleep(700)
	If token = mRingToken And mDisposed = False Then ring.Visible = False
End Sub

'Changing it by code does not raise ValueChanged. The value is moved onto the nearest step.
Public Sub setValue (Value As Double)
	mValue = Snap(Value)
	If seek.IsInitialized Then seek.Value = Round((mValue - mMin) / mStep)
End Sub

Public Sub getValue As Double
	Return mValue
End Sub

Public Sub setMin (Value As Double)
	mMin = Value
	If mMax <= mMin Then mMax = mMin + mStep
	If seek.IsInitialized Then ConfigureSeek
End Sub

Public Sub getMin As Double
	Return mMin
End Sub

Public Sub setMax (Value As Double)
	mMax = Value
	If mMax <= mMin Then mMax = mMin + mStep
	If seek.IsInitialized Then ConfigureSeek
End Sub

Public Sub getMax As Double
	Return mMax
End Sub

'Distance between the values the thumb can take. It has to be greater than zero.
Public Sub setStep (Value As Double)
	If Value <= 0 Then
		Log("MUSlider: Step must be greater than zero, using 1.")
		Value = 1
	End If
	mStep = Value
	If seek.IsInitialized Then ConfigureSeek
End Sub

Public Sub getStep As Double
	Return mStep
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

'What TalkBack reads before the value ("Volume, 40 percent"). Say what the slider controls.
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
	If seekView.IsInitialized Then seekView.Enabled = False
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
