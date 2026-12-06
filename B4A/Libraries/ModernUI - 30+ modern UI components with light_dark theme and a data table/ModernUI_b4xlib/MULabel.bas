B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Text, DisplayName: Text, FieldType: String, DefaultValue: Label
#DesignerProperty: Key: Style, DisplayName: Style, FieldType: String, DefaultValue: body, List: h1|h2|h3|h4|large|lead|body|small|muted|code
#DesignerProperty: Key: Tone, DisplayName: Tone, FieldType: String, DefaultValue: default, List: default|muted|primary|success|info|warning|destructive
#DesignerProperty: Key: Align, DisplayName: Align, FieldType: String, DefaultValue: left, List: left|center|right
#DesignerProperty: Key: MaxLines, DisplayName: Max lines (0 = no limit), FieldType: Int, DefaultValue: 0

'ModernUI label (ReUI typography): text that follows the theme and changes color with it, so it never
'needs recoloring after MUTheme.Refresh. Wraps to several lines: use AddToParentAuto (it returns the
'height the text needs for that width) or PreferredHeight to size it yourself.
'Styles: h1 h2 h3 h4 (headings, announced as headings by TalkBack), large, lead, body, small, muted, code.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private frame, textView As B4XView
	Private mText As String = "Label"
	Private mStyle As String = "body"
	Private mTone As String = "default"
	Private mAlign As String = "left"
	Private mMaxLines As Int
	Private mDescription As String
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

'Creates the label with the height its text needs for Width and returns that height.
Public Sub AddToParentAuto (Parent As B4XView, Left As Int, Top As Int, Width As Int) As Int
	AddToParent(Parent, Left, Top, Width, 24dip)
	Dim h As Int = PreferredHeight(Width)
	mBase.SetLayoutAnimated(0, Left, Top, Width, h)
	Layout(Width, h)
	Return h
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	mText = Props.GetDefault("Text", mText)
	mStyle = NormalizeStyle(Props.GetDefault("Style", mStyle))
	mTone = NormalizeTone(Props.GetDefault("Tone", mTone))
	mAlign = NormalizeAlign(Props.GetDefault("Align", mAlign))
	mMaxLines = Props.GetDefault("MaxLines", mMaxLines)
	mBase.Color = xui.Color_Transparent
	frame = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	textView = l
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(textView, 0, 0, 1dip, 1dip)
	ApplyTheme
	Layout(mBase.Width, mBase.Height)
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If textView.IsInitialized = False Then Return
	Dim w As Int = Width
	'The code style hugs its text, like an inline snippet.
	If mStyle = "code" Then w = Min(Width, MUNative.MeasureText(textView) + 12dip)
	frame.SetLayoutAnimated(0, 0, 0, w, Height)
	textView.SetLayoutAnimated(0, 0, 0, w, Height)
End Sub

'Height in pixels that the text needs when it wraps to Width.
Public Sub PreferredHeight (Width As Int) As Int
	'Before AddToParent there is no label yet: a temporary one is measured instead.
	Dim target As B4XView = textView
	If target.IsInitialized = False Then
		Dim temp As Label
		temp.Initialize("")
		target = temp
	End If
	ApplyStyleTo(target)
	Dim w As Int = Max(1dip, Width)
	If mStyle = "code" Then w = Max(1dip, Min(Width, MUNative.MeasureText(target) + 12dip))
	Return Max(16dip, MUNative.MeasureHeight(target, w))
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	ApplyStyle
	If mStyle = "code" Then
		frame.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, 4dip)
	Else
		frame.SetColorAndBorder(xui.Color_Transparent, 0, 0, 0)
	End If
	Layout(mBase.Width, mBase.Height)
End Sub

'Font, spacing, color and text for the current style. Also used to measure.
Private Sub ApplyStyle
	ApplyStyleTo(textView)
End Sub

'Font, spacing, color and text for the current style, on any label (also used to measure).
Private Sub ApplyStyleTo (Target As B4XView)
	Dim size As Float = 14
	Dim weight As Int = 400
	Dim spacing As Float = 1.25
	Dim muted As Boolean = False
	Select mStyle
		Case "h1"
			size = 28
			weight = 700
			spacing = 1.1
		Case "h2"
			size = 24
			weight = 600
			spacing = 1.1
		Case "h3"
			size = 20
			weight = 600
			spacing = 1.15
		Case "h4"
			size = 16
			weight = 600
			spacing = 1.2
		Case "large"
			size = 18
			weight = 600
			spacing = 1.2
		Case "lead"
			size = 18
			spacing = 1.25
			muted = True
		Case "small"
			size = 12
			weight = 500
			spacing = 1.2
		Case "muted"
			muted = True
		Case "code"
			size = 13
			weight = 600
			spacing = 1.1
	End Select
	If mStyle = "code" Then
#if B4A
		Target.Font = xui.CreateFont(Typeface.MONOSPACE, size)
#else if B4J
		Dim fonts As JavaObject
		fonts.InitializeStatic("javafx.scene.text.Font")
		Dim fontSize As Double = size
		Dim mono As Font = fonts.RunMethod("font", Array("Monospaced", fontSize))
		Target.Font = xui.CreateFont(mono, size)
#end if
	Else
		Target.Font = MUTheme.Font(size, weight)
	End If
	Target.Text = mText
	Target.TextColor = ToneColor(muted)
	Target.SetTextAlignment("TOP", AlignName)
	MUNative.SetLineSpacing(Target, spacing)
	MUNative.SetMaxLines(Target, mMaxLines)
	If mStyle = "code" Then MUNative.SetPadding(Target, 6dip, 2dip, 6dip, 2dip) Else MUNative.SetPadding(Target, 0, 0, 0, 0)
	MUNative.SetHeading(Target, mStyle = "h1" Or mStyle = "h2" Or mStyle = "h3" Or mStyle = "h4")
	If mDescription <> "" Then MUNative.SetContentDescription(Target, mDescription)
End Sub

Private Sub ToneColor (StyleIsMuted As Boolean) As Int
	Select mTone
		Case "muted"
			Return MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
		Case "primary"
			Return MUTheme.GetColor(MUTheme.PRIMARY)
		Case "success"
			Return MUTheme.GetColor(MUTheme.SUCCESS_TEXT)
		Case "info"
			Return MUTheme.GetColor(MUTheme.INFO_TEXT)
		Case "warning"
			Return MUTheme.GetColor(MUTheme.WARNING_TEXT)
		Case "destructive"
			Return MUTheme.GetColor(MUTheme.DESTRUCTIVE_TEXT)
	End Select
	If StyleIsMuted Then Return MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Return MUTheme.GetColor(MUTheme.FOREGROUND)
End Sub

Private Sub AlignName As String
	Select mAlign
		Case "center"
			Return "CENTER"
		Case "right"
			Return "RIGHT"
	End Select
	Return "LEFT"
End Sub

Private Sub NormalizeStyle (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "h1", "h2", "h3", "h4", "large", "lead", "body", "small", "muted", "code"
			Return v
	End Select
	Log("MULabel: unknown Style '" & Value & "', using body.")
	Return "body"
End Sub

Private Sub NormalizeTone (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "default", "muted", "primary", "success", "info", "warning", "destructive"
			Return v
	End Select
	Log("MULabel: unknown Tone '" & Value & "', using default.")
	Return "default"
End Sub

Private Sub NormalizeAlign (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "left", "center", "right"
			Return v
	End Select
	Log("MULabel: unknown Align '" & Value & "', using left.")
	Return "left"
End Sub

Public Sub setText (Value As String)
	mText = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getText As String
	Return mText
End Sub

Public Sub setStyle (Value As String)
	mStyle = NormalizeStyle(Value)
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getStyle As String
	Return mStyle
End Sub

'default (the style's own color), muted, primary, success, info, warning or destructive.
Public Sub setTone (Value As String)
	mTone = NormalizeTone(Value)
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getTone As String
	Return mTone
End Sub

Public Sub setAlign (Value As String)
	mAlign = NormalizeAlign(Value)
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getAlign As String
	Return mAlign
End Sub

'0 means no limit. With a limit, the last line ends with an ellipsis.
Public Sub setMaxLines (Value As Int)
	mMaxLines = Max(0, Value)
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getMaxLines As Int
	Return mMaxLines
End Sub

'What a screen reader says instead of the text (the text by default).
Public Sub setContentDescription (Value As String)
	mDescription = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
