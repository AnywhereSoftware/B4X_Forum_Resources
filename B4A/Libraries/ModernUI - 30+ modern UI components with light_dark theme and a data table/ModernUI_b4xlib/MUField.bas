B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Label, DisplayName: Label, FieldType: String, DefaultValue: Label
#DesignerProperty: Key: Description, DisplayName: Description, FieldType: String, DefaultValue:
#DesignerProperty: Key: Error, DisplayName: Error, FieldType: String, DefaultValue:
#DesignerProperty: Key: Required, DisplayName: Required, FieldType: Boolean, DefaultValue: False

'ModernUI field (ReUI look): the form pattern. A visible label above a control, with a help text
'below it that turns into a red error message. Wraps an MUInput (CreateInput), an MUTextArea
'(CreateTextArea) or any view you add to its mBase and register with SetControl.
'
'    Dim email As MUField
'    email.Initialize(Me, "")
'    email.Label = "Email"
'    email.Description = "We never share it."
'    email.AddToParent(page.mBase, 0, 0, page.mBase.Width, 100dip)
'    Dim input As MUInput = email.CreateInput(Me, "email")
'    page.Add(email.mBase)              'Add, not Add2: the field sizes itself
'    ...
'    email.Error = "Enter a valid email"   'shows the message, marks the input invalid, tells TalkBack
'
'The height depends on the text: Relayout recomputes it and tells the parent MUStack.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private labelView, helpView, mControl As B4XView
	Private mControlHeight As Int = 48dip
	Private mLabel As String = "Label"
	Private mDescription, mError, mAutoDescription As String
	Private mRequired, mDisposed As Boolean
	Private Const LABEL_HEIGHT As Int = 20dip
	Private Const LABEL_GAP As Int = 8dip
	Private Const HELP_GAP As Int = 6dip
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
	mLabel = Props.GetDefault("Label", mLabel)
	mDescription = Props.GetDefault("Description", mDescription)
	mError = Props.GetDefault("Error", mError)
	mRequired = Props.GetDefault("Required", mRequired)
	mBase.Color = xui.Color_Transparent
	Dim l1 As Label
	l1.Initialize("")
	labelView = l1
	MUNative.SetSingleLineEllipsis(labelView)
	Dim l2 As Label
	l2.Initialize("")
	helpView = l2
	mBase.AddView(labelView, 0, 0, 1dip, 1dip)
	mBase.AddView(helpView, 0, 0, 1dip, 1dip)
	ApplyTheme
	Layout(mBase.Width, mBase.Height)
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

'Creates an MUInput (48dip tall) inside the field and returns it. Events use Callback and EventName.
Public Sub CreateInput (Callback As Object, EventName As String) As MUInput
	Dim input As MUInput
	input.Initialize(Callback, EventName)
	input.AddToParent(mBase, 0, 0, mBase.Width, 48dip)
	SetControl2(input.mBase, 48dip)
	Return input
End Sub

'Creates an MUTextArea sized for Rows lines inside the field and returns it.
Public Sub CreateTextArea (Callback As Object, EventName As String, Rows As Int) As MUTextArea
	Dim area As MUTextArea
	area.Initialize(Callback, EventName)
	area.Rows = Rows
	Dim h As Int = area.PreferredHeight
	area.AddToParent(mBase, 0, 0, mBase.Width, h)
	SetControl2(area.mBase, h)
	Return area
End Sub

'Registers a view that you already added to mBase (a slider, a select...) as the control of the field.
Public Sub SetControl (Control As B4XView)
	SetControl2(Control, Control.Height)
End Sub

Public Sub SetControl2 (Control As B4XView, ControlHeight As Int)
	mControl = Control
	mControlHeight = ControlHeight
	Relayout
	ApplyTheme
End Sub

'The view that the field wraps.
Public Sub getControl As B4XView
	Return mControl
End Sub

'Computes the height the field needs for its current width, resizes mBase and tells the parent
'MUStack. Returns the height. It runs by itself when you change Label, Description or Error.
Public Sub Relayout As Int
	If mBase.IsInitialized = False Then Return 0
	Dim w As Int = Max(1dip, mBase.Width)
	Dim total As Int = TotalHeight(w)
	mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, w, total)
	Layout(w, total)
	Dim parentView As B4XView = mBase.Parent
	If parentView.IsInitialized Then
		Dim t As Object = parentView.Tag
		If t <> Null Then
			If MUNative.HasSub(t, "Relayout", 0) Then CallSub(t, "Relayout")
		End If
	End If
	Return total
End Sub

'Height in pixels for the given width.
Public Sub PreferredHeight (Width As Int) As Int
	Return TotalHeight(Width)
End Sub

Private Sub TotalHeight (Width As Int) As Int
	Dim total As Int = 0
	If mLabel <> "" Then total = LABEL_HEIGHT + LABEL_GAP
	If mControl.IsInitialized Then total = total + mControlHeight
	Dim help As String = HelpText
	If help <> "" Then
		helpView.Font = MUTheme.Font(12, 400)
		helpView.Text = help
		total = total + HELP_GAP + MUNative.MeasureHeight(helpView, Max(1dip, Width))
	End If
	Return Max(total, 1dip)
End Sub

Private Sub HelpText As String
	If mError <> "" Then Return mError
	Return mDescription
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If labelView.IsInitialized = False Then Return
	Dim y As Int = 0
	labelView.Visible = mLabel <> ""
	If mLabel <> "" Then
		labelView.SetLayoutAnimated(0, 0, 0, Width, LABEL_HEIGHT)
		y = LABEL_HEIGHT + LABEL_GAP
	End If
	If mControl.IsInitialized Then
		mControl.SetLayoutAnimated(0, 0, y, Width, mControlHeight)
		NotifyResize(mControl, Width, mControlHeight)
		y = y + mControlHeight
	End If
	Dim help As String = HelpText
	helpView.Visible = help <> ""
	If help <> "" Then
		helpView.SetLayoutAnimated(0, 0, y + HELP_GAP, Width, Max(1dip, Height - y - HELP_GAP))
	End If
End Sub

'B4A does not tell a custom view that its base panel was resized by code, so the control is told here.
Private Sub NotifyResize (Child As B4XView, Width As Int, Height As Int)
	Dim t As Object = Child.Tag
	If t = Null Then Return
	If MUNative.HasSub(t, "Base_Resize", 2) Then CallSub3(t, "Base_Resize", Width, Height)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim caption As String = mLabel
	If mRequired Then caption = caption & " *"
	labelView.Font = MUTheme.Font(14, 500)
	labelView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	labelView.Text = caption
	helpView.Font = MUTheme.Font(12, 400)
	MUNative.SetLineSpacing(helpView, 1.25)
	If mError <> "" Then
		helpView.TextColor = MUTheme.GetColor(MUTheme.DESTRUCTIVE_TEXT)
	Else
		helpView.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	End If
	helpView.Text = HelpText
	If mControl.IsInitialized Then LinkControl
End Sub

'Gives the control the label as its accessible name and marks it invalid while there is an error.
Private Sub LinkControl
	Dim t As Object = mControl.Tag
	If t = Null Then Return
	If MUNative.HasSub(t, "setInvalid", 1) Then CallSub2(t, "setInvalid", mError <> "")
	If MUNative.HasSub(t, "setContentDescription", 1) And MUNative.HasSub(t, "getContentDescription", 0) Then
		Dim current As String = CallSub(t, "getContentDescription")
		If current = "" Or current = mAutoDescription Then
			mAutoDescription = mLabel
			If mRequired Then mAutoDescription = mAutoDescription & ", " & MUTheme.GetRequiredText
			CallSub2(t, "setContentDescription", mAutoDescription)
		End If
	End If
End Sub

Public Sub setLabel (Value As String)
	mLabel = Value
	Refresh
End Sub

Public Sub getLabel As String
	Return mLabel
End Sub

Public Sub setDescription (Value As String)
	mDescription = Value
	Refresh
End Sub

Public Sub getDescription As String
	Return mDescription
End Sub

'Shows the message in red instead of the description and marks the control invalid. Empty clears it.
'TalkBack reads the message when it appears.
Public Sub setError (Value As String)
	Dim changed As Boolean = Value <> mError
	mError = Value
	Refresh
	If changed And mError <> "" And mBase.IsInitialized Then MUNative.Announce(helpView, mError)
End Sub

Public Sub getError As String
	Return mError
End Sub

Public Sub setRequired (Value As Boolean)
	mRequired = Value
	Refresh
End Sub

Public Sub getRequired As Boolean
	Return mRequired
End Sub

Private Sub Refresh
	If mBase.IsInitialized = False Then Return
	ApplyTheme
	Relayout
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
