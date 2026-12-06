B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Text, DisplayName: Text, FieldType: String, DefaultValue: Badge
#DesignerProperty: Key: Tone, DisplayName: Tone, FieldType: String, DefaultValue: neutral, List: neutral|primary|success|info|warning|destructive
#DesignerProperty: Key: Surface, DisplayName: Surface, FieldType: String, DefaultValue: background, List: background|card

'ModernUI badge (ReUI look): neutral is an outline, every other tone is a soft tinted pill.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private body, labelView As B4XView
	Private mText As String = "Badge"
	Private mTone As String = "neutral"
	Private mSurface As String = "background"
	Private mDescription As String
	Private mDisposed As Boolean
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
End Sub

'Creates the badge by code. PreferredWidth gives the width that fits the text.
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
	mTone = NormalizeTone(Props.GetDefault("Tone", mTone))
	mSurface = NormalizeSurface(Props.GetDefault("Surface", mSurface))
	mBase.Color = xui.Color_Transparent
	body = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	labelView = l
	labelView.SetTextAlignment("CENTER", "CENTER")
	MUNative.SetSingleLineEllipsis(labelView)
	mBase.AddView(body, 0, 0, 1dip, 1dip)
	mBase.AddView(labelView, 0, 0, 1dip, 1dip)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If body.IsInitialized = False Then Return
	Dim h As Int = Min(Height, 22dip)
	Dim top As Int = (Height - h) / 2
	body.SetLayoutAnimated(0, 0, top, Width, h)
	labelView.SetLayoutAnimated(0, 10dip, top, Max(1dip, Width - 20dip), h)
End Sub

'Width in pixels that fits the current text.
Public Sub PreferredWidth As Int
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Font = MUTheme.Font(12, 500)
	x.Text = mText
	Return MUNative.MeasureText(x) + 20dip + 2dip
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim surface As Int = MUTheme.BACKGROUND
	If mSurface = "card" Then surface = MUTheme.CARD
	Dim fill As Int = xui.Color_Transparent
	Dim stroke As Int = MUTheme.GetColor(MUTheme.BORDER)
	Dim txt As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Select mTone
		Case "primary"
			fill = MUTheme.Tint(MUTheme.PRIMARY, surface)
			stroke = MUTheme.TintBorder(MUTheme.PRIMARY, surface)
		Case "success"
			fill = MUTheme.Tint(MUTheme.SUCCESS, surface)
			stroke = MUTheme.TintBorder(MUTheme.SUCCESS, surface)
			txt = MUTheme.GetColor(MUTheme.SUCCESS_TEXT)
		Case "info"
			fill = MUTheme.Tint(MUTheme.INFO, surface)
			stroke = MUTheme.TintBorder(MUTheme.INFO, surface)
			txt = MUTheme.GetColor(MUTheme.INFO_TEXT)
		Case "warning"
			fill = MUTheme.Tint(MUTheme.WARNING, surface)
			stroke = MUTheme.TintBorder(MUTheme.WARNING, surface)
			txt = MUTheme.GetColor(MUTheme.WARNING_TEXT)
		Case "destructive"
			fill = MUTheme.Tint(MUTheme.DESTRUCTIVE, surface)
			stroke = MUTheme.TintBorder(MUTheme.DESTRUCTIVE, surface)
			txt = MUTheme.GetColor(MUTheme.DESTRUCTIVE_TEXT)
	End Select
	body.SetColorAndBorder(fill, 1dip, stroke, 11dip)
	labelView.Font = MUTheme.Font(12, 500)
	labelView.TextColor = txt
	labelView.Text = mText
	Dim description As String = mDescription
	If description = "" Then description = mText
	MUNative.SetContentDescription(mBase, description)
End Sub

Private Sub NormalizeTone (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "neutral", "primary", "success", "info", "warning", "destructive"
			Return v
	End Select
	Log("MUBadge: unknown Tone '" & Value & "', using neutral.")
	Return "neutral"
End Sub

Private Sub NormalizeSurface (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "background", "card"
			Return v
	End Select
	Log("MUBadge: unknown Surface '" & Value & "', using background.")
	Return "background"
End Sub

Public Sub setText (Value As String)
	mText = Value
	ApplyTheme
End Sub

Public Sub getText As String
	Return mText
End Sub

Public Sub setTone (Value As String)
	mTone = NormalizeTone(Value)
	ApplyTheme
End Sub

Public Sub getTone As String
	Return mTone
End Sub

Public Sub setSurface (Value As String)
	mSurface = NormalizeSurface(Value)
	ApplyTheme
End Sub

Public Sub getSurface As String
	Return mSurface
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
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
