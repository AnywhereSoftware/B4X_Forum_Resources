B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Title, DisplayName: Title, FieldType: String, DefaultValue: Heads up
#DesignerProperty: Key: Description, DisplayName: Description, FieldType: String, DefaultValue: Something needs your attention.
#DesignerProperty: Key: Tone, DisplayName: Tone, FieldType: String, DefaultValue: neutral, List: neutral|info|success|warning|destructive

'ModernUI alert (ReUI look): a title and a description in a soft tinted box. The height depends on
'the text: use AddToParentAuto, or PreferredHeight to size it yourself.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private frame, titleView, descriptionView As B4XView
	Private mTitle As String = "Heads up"
	Private mDescriptionText As String = "Something needs your attention."
	Private mTone As String = "neutral"
	Private mDisposed As Boolean
	Private Const PAD As Int = 16dip
	Private Const TITLE_HEIGHT As Int = 20dip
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

'Creates the alert with the height its text needs and returns that height.
Public Sub AddToParentAuto (Parent As B4XView, Left As Int, Top As Int, Width As Int) As Int
	AddToParent(Parent, Left, Top, Width, 80dip)
	Dim h As Int = PreferredHeight(Width)
	mBase.SetLayoutAnimated(0, Left, Top, Width, h)
	Layout(Width, h)
	Return h
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	mTitle = Props.GetDefault("Title", mTitle)
	mDescriptionText = Props.GetDefault("Description", mDescriptionText)
	mTone = NormalizeTone(Props.GetDefault("Tone", mTone))
	mBase.Color = xui.Color_Transparent
	frame = xui.CreatePanel("")
	Dim t As Label
	t.Initialize("")
	titleView = t
	MUNative.SetSingleLineEllipsis(titleView)
	Dim d As Label
	d.Initialize("")
	descriptionView = d
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(titleView, 0, 0, 1dip, 1dip)
	mBase.AddView(descriptionView, 0, 0, 1dip, 1dip)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If frame.IsInitialized = False Then Return
	frame.SetLayoutAnimated(0, 0, 0, Width, Height)
	titleView.SetLayoutAnimated(0, PAD, PAD, Max(1dip, Width - 2 * PAD), TITLE_HEIGHT)
	descriptionView.SetLayoutAnimated(0, PAD, PAD + TITLE_HEIGHT + 4dip, Max(1dip, Width - 2 * PAD), Max(1dip, Height - 2 * PAD - TITLE_HEIGHT - 4dip))
End Sub

'Height in pixels that fits the title and the description for the given width.
Public Sub PreferredHeight (Width As Int) As Int
	descriptionView.Font = MUTheme.Font(14, 400)
	descriptionView.Text = mDescriptionText
	Return 2 * PAD + TITLE_HEIGHT + 4dip + MUNative.MeasureHeight(descriptionView, Width - 2 * PAD)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim fill As Int = MUTheme.GetColor(MUTheme.CARD)
	Dim stroke As Int = MUTheme.GetColor(MUTheme.BORDER)
	Dim titleColor As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim bodyColor As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Select mTone
		Case "info"
			fill = MUTheme.Tint(MUTheme.INFO, MUTheme.BACKGROUND)
			stroke = MUTheme.TintBorder(MUTheme.INFO, MUTheme.BACKGROUND)
			titleColor = MUTheme.GetColor(MUTheme.INFO_TEXT)
			bodyColor = titleColor
		Case "success"
			fill = MUTheme.Tint(MUTheme.SUCCESS, MUTheme.BACKGROUND)
			stroke = MUTheme.TintBorder(MUTheme.SUCCESS, MUTheme.BACKGROUND)
			titleColor = MUTheme.GetColor(MUTheme.SUCCESS_TEXT)
			bodyColor = titleColor
		Case "warning"
			fill = MUTheme.Tint(MUTheme.WARNING, MUTheme.BACKGROUND)
			stroke = MUTheme.TintBorder(MUTheme.WARNING, MUTheme.BACKGROUND)
			titleColor = MUTheme.GetColor(MUTheme.WARNING_TEXT)
			bodyColor = titleColor
		Case "destructive"
			fill = MUTheme.Tint(MUTheme.DESTRUCTIVE, MUTheme.BACKGROUND)
			stroke = MUTheme.TintBorder(MUTheme.DESTRUCTIVE, MUTheme.BACKGROUND)
			titleColor = MUTheme.GetColor(MUTheme.DESTRUCTIVE_TEXT)
			bodyColor = titleColor
	End Select
	frame.SetColorAndBorder(fill, 1dip, stroke, MUTheme.CardRadius)
	titleView.Font = MUTheme.Font(14, 600)
	titleView.TextColor = titleColor
	titleView.Text = mTitle
	descriptionView.Font = MUTheme.Font(14, 400)
	descriptionView.TextColor = bodyColor
	descriptionView.Text = mDescriptionText
	MUNative.SetContentDescription(mBase, mTitle & ". " & mDescriptionText)
End Sub

Private Sub NormalizeTone (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "neutral", "info", "success", "warning", "destructive"
			Return v
	End Select
	Log("MUAlert: unknown Tone '" & Value & "', using neutral.")
	Return "neutral"
End Sub

Public Sub setTitle (Value As String)
	mTitle = Value
	ApplyTheme
End Sub

Public Sub getTitle As String
	Return mTitle
End Sub

Public Sub setDescription (Value As String)
	mDescriptionText = Value
	ApplyTheme
End Sub

Public Sub getDescription As String
	Return mDescriptionText
End Sub

Public Sub setTone (Value As String)
	mTone = NormalizeTone(Value)
	ApplyTheme
End Sub

Public Sub getTone As String
	Return mTone
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
