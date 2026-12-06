B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Shape, DisplayName: Shape, FieldType: String, DefaultValue: rect, List: rect|circle|text
#DesignerProperty: Key: Animated, DisplayName: Animated, FieldType: Boolean, DefaultValue: True

'ModernUI skeleton: a muted placeholder that pulses while content loads. Use the real layout, then
'replace the skeletons with the content. Hidden from screen readers. Call Dispose to stop the pulse.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private body As B4XView
	Private mShape As String = "rect"
	Private mAnimated As Boolean = True
	Private mLooping, mDisposed As Boolean
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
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
	mShape = NormalizeShape(Props.GetDefault("Shape", mShape))
	mAnimated = Props.GetDefault("Animated", mAnimated)
	mBase.Color = xui.Color_Transparent
	body = xui.CreatePanel("")
	mBase.AddView(body, 0, 0, 1dip, 1dip)
	MUNative.SetDecorative(mBase)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
	If mAnimated Then PulseLoop
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
	ApplyTheme
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If body.IsInitialized Then body.SetLayoutAnimated(0, 0, 0, Width, Height)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim radius As Int = MUTheme.ControlRadius
	If mShape = "circle" Then
		radius = Min(mBase.Width, mBase.Height) / 2
	Else If mShape = "text" Then
		radius = Min(MUTheme.ControlRadius, mBase.Height / 2)
	End If
	body.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, radius)
End Sub

Private Sub PulseLoop
	If mLooping Then Return
	mLooping = True
	Do While mAnimated And mDisposed = False And MUNative.IsReducedMotion = False
		body.SetAlphaAnimated(1000, 0.5)
		Sleep(1000)
		If mAnimated = False Or mDisposed Then Exit
		body.SetAlphaAnimated(1000, 1)
		Sleep(1000)
	Loop
	If body.IsInitialized Then body.Alpha = 1
	mLooping = False
End Sub

Private Sub NormalizeShape (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "rect", "circle", "text"
			Return v
	End Select
	Log("MUSkeleton: unknown Shape '" & Value & "', using rect.")
	Return "rect"
End Sub

Public Sub setShape (Value As String)
	mShape = NormalizeShape(Value)
	ApplyTheme
End Sub

Public Sub getShape As String
	Return mShape
End Sub

Public Sub setAnimated (Value As Boolean)
	mAnimated = Value
	If mBase.IsInitialized And mAnimated Then PulseLoop
End Sub

Public Sub getAnimated As Boolean
	Return mAnimated
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	mAnimated = False
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
