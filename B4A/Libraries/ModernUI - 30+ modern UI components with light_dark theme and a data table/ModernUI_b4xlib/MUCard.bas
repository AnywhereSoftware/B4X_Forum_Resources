B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Padding, DisplayName: Padding, FieldType: String, DefaultValue: default, List: default|sm

'ModernUI card (ReUI look): card fill, 1dip border, 12dip corners. Add children to Content.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Public Content As B4XView
	Private frame As B4XView
	Private mPadding As String = "default"
	Private mDisposed As Boolean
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
	mPadding = NormalizePadding(Props.GetDefault("Padding", mPadding))
	mBase.Color = xui.Color_Transparent
	frame = xui.CreatePanel("")
	Content = xui.CreatePanel("")
	Content.Color = xui.Color_Transparent
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(Content, 0, 0, 1dip, 1dip)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

'Inner padding in pixels.
Public Sub PaddingSize As Int
	If mPadding = "sm" Then Return 12dip
	Return 16dip
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If frame.IsInitialized = False Then Return
	Dim pad As Int = PaddingSize
	frame.SetLayoutAnimated(0, 0, 0, Width, Height)
	Content.SetLayoutAnimated(0, pad, pad, Max(1dip, Width - 2 * pad), Max(1dip, Height - 2 * pad))
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	frame.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.CardRadius)
End Sub

Private Sub NormalizePadding (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "default", "sm"
			Return v
	End Select
	Log("MUCard: unknown Padding '" & Value & "', using default.")
	Return "default"
End Sub

Public Sub setPadding (Value As String)
	mPadding = NormalizePadding(Value)
	If mBase.IsInitialized Then Layout(mBase.Width, mBase.Height)
End Sub

Public Sub getPadding As String
	Return mPadding
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
