B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Orientation, DisplayName: Orientation, FieldType: String, DefaultValue: horizontal, List: horizontal|vertical
#DesignerProperty: Key: Text, DisplayName: Text, FieldType: String, DefaultValue:

'ModernUI separator (ReUI look): a 1dip line in the border color. A horizontal one can carry a short
'centered text ("or continue with"). The line is decorative: screen readers skip it (the text is read).
'The base view only needs to be as thick as you want the free space to be: 1dip is enough, 16dip adds air.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private lineA, lineB, labelView As B4XView
	Private mOrientation As String = "horizontal"
	Private mText As String
	Private mDisposed As Boolean
	Private Const THICKNESS As Int = 1dip
	Private Const TEXT_GAP As Int = 8dip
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
	mOrientation = NormalizeOrientation(Props.GetDefault("Orientation", mOrientation))
	mText = Props.GetDefault("Text", mText)
	mBase.Color = xui.Color_Transparent
	lineA = xui.CreatePanel("")
	lineB = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	labelView = l
	labelView.SetTextAlignment("CENTER", "CENTER")
	mBase.AddView(lineA, 0, 0, 1dip, 1dip)
	mBase.AddView(lineB, 0, 0, 1dip, 1dip)
	mBase.AddView(labelView, 0, 0, 1dip, 1dip)
	MUNative.SetDecorative(mBase)
	ApplyTheme
	Layout(mBase.Width, mBase.Height)
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If lineA.IsInitialized = False Then Return
	Dim t As Int = Max(1, THICKNESS)
	If mOrientation = "vertical" Then
		labelView.Visible = False
		lineB.Visible = False
		lineA.SetLayoutAnimated(0, (Width - t) / 2, 0, t, Height)
		Return
	End If
	Dim middle As Int = (Height - t) / 2
	If mText = "" Then
		labelView.Visible = False
		lineB.Visible = False
		lineA.SetLayoutAnimated(0, 0, middle, Width, t)
		Return
	End If
	labelView.Visible = True
	lineB.Visible = True
	Dim textWidth As Int = Min(MUNative.MeasureText(labelView) + 2 * TEXT_GAP, Width)
	Dim textLeft As Int = (Width - textWidth) / 2
	labelView.SetLayoutAnimated(0, textLeft, 0, textWidth, Height)
	lineA.SetLayoutAnimated(0, 0, middle, Max(0, textLeft), t)
	lineB.SetLayoutAnimated(0, textLeft + textWidth, middle, Max(0, Width - textLeft - textWidth), t)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	lineA.Color = MUTheme.GetColor(MUTheme.BORDER)
	lineB.Color = MUTheme.GetColor(MUTheme.BORDER)
	labelView.Font = MUTheme.Font(12, 400)
	labelView.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	labelView.Text = mText
End Sub

Private Sub NormalizeOrientation (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "horizontal", "vertical"
			Return v
	End Select
	Log("MUSeparator: unknown Orientation '" & Value & "', using horizontal.")
	Return "horizontal"
End Sub

Public Sub setOrientation (Value As String)
	mOrientation = NormalizeOrientation(Value)
	If mBase.IsInitialized Then Layout(mBase.Width, mBase.Height)
End Sub

Public Sub getOrientation As String
	Return mOrientation
End Sub

'Text in the middle of a horizontal separator. Empty for a plain line.
Public Sub setText (Value As String)
	mText = Value
	If mBase.IsInitialized Then
		ApplyTheme
		Layout(mBase.Width, mBase.Height)
	End If
End Sub

Public Sub getText As String
	Return mText
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
