B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Text, DisplayName: Text, FieldType: String, DefaultValue:
#DesignerProperty: Key: Hint, DisplayName: Hint, FieldType: String, DefaultValue: Type here
#DesignerProperty: Key: Rows, DisplayName: Rows, FieldType: Int, DefaultValue: 3
#DesignerProperty: Key: Invalid, DisplayName: Invalid, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: TextChanged (Old As String, New As String)
#Event: FocusChanged (HasFocus As Boolean)

'ModernUI text area (ReUI look): a multi-line field with the same border, focus ring and invalid
'state as MUInput. Enter adds a new line. Use PreferredHeight or AddToParentAuto to get a height
'that fits Rows lines (at least 64dip). The focus ring is drawn outside the base view.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private ring, frame, editView As B4XView
	Private edit As MUTextBox
	Private mText As String
	Private mHint As String = "Type here"
	Private mRows As Int = 3
	Private mInvalid As Boolean
	Private mEnabled As Boolean = True
	Private mFocused As Boolean
	Private mDescription As String
	Private mDisposed As Boolean
	Private Const LINE_HEIGHT As Int = 20dip
	Private Const PAD_V As Int = 8dip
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

'Creates the text area with the height that fits Rows lines and returns that height.
Public Sub AddToParentAuto (Parent As B4XView, Left As Int, Top As Int, Width As Int) As Int
	Dim h As Int = PreferredHeight
	AddToParent(Parent, Left, Top, Width, h)
	Return h
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	mText = Props.GetDefault("Text", mText)
	mHint = Props.GetDefault("Hint", mHint)
	mRows = Max(1, Props.GetDefault("Rows", mRows))
	mInvalid = Props.GetDefault("Invalid", mInvalid)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	ring = xui.CreatePanel("")
	frame = xui.CreatePanel("")
	edit.Initialize(Me, "edit", True)
	'Text class with the multi-line flag.
	edit.Mode = "multiline"
	edit.Align = "topleft"
	editView = edit.View
	edit.MakeTransparent
	mBase.AddView(ring, 0, 0, 1dip, 1dip)
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(editView, 0, 0, 1dip, 1dip)
	MUNative.SetClipChildren(mBase, False)
	MUNative.SetPadding(editView, 0, 0, 0, 0)
	edit.Text = mText
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If frame.IsInitialized = False Then Return
	Dim ringSize As Int = 3dip
	frame.SetLayoutAnimated(0, 0, 0, Width, Height)
	ring.SetLayoutAnimated(0, -ringSize, -ringSize, Width + 2 * ringSize, Height + 2 * ringSize)
	editView.SetLayoutAnimated(0, 10dip, PAD_V, Max(1dip, Width - 20dip), Max(1dip, Height - 2 * PAD_V))
End Sub

'Height in pixels that fits Rows lines of text (never less than 64dip).
Public Sub PreferredHeight As Int
	Return Max(64dip, mRows * LINE_HEIGHT + 2 * PAD_V + 2dip)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim borderColor As Int = MUTheme.GetColor(MUTheme.CONTROL)
	Dim ringColor As Int = 0
	Dim ringAlpha As Float = 0.5
	If mInvalid Then
		borderColor = MUTheme.GetColor(MUTheme.DESTRUCTIVE)
		ringAlpha = 0.2
		If MUTheme.IsDark Then ringAlpha = 0.4
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.DESTRUCTIVE), ringAlpha)
	Else If mFocused Then
		borderColor = MUTheme.GetColor(MUTheme.RING)
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), ringAlpha)
	End If
	frame.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 1dip, borderColor, MUTheme.ControlRadius)
	If ringColor <> 0 Then
		ring.SetColorAndBorder(xui.Color_Transparent, 3dip, ringColor, MUTheme.ControlRadius + 3dip)
		ring.Visible = True
	Else
		ring.Visible = False
	End If
	edit.Font = MUTheme.Font(14, 400)
	edit.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	edit.HintColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	edit.Hint = mHint
	editView.Enabled = mEnabled
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	If mDescription <> "" Then MUNative.SetContentDescription(editView, mDescription)
End Sub

Private Sub edit_TextChanged (Old As String, New As String)
	mText = New
	If mDisposed Then Return
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_TextChanged", 2) Then
		CallSub3(mCallback, mEventName & "_TextChanged", Old, New)
	End If
End Sub

Private Sub edit_FocusChanged (HasFocus As Boolean)
	mFocused = HasFocus
	ApplyTheme
	If mDisposed Then Return
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_FocusChanged", 1) Then
		CallSub2(mCallback, mEventName & "_FocusChanged", HasFocus)
	End If
End Sub

Public Sub setText (Value As String)
	mText = Value
	If edit.IsInitialized Then edit.Text = Value
End Sub

Public Sub getText As String
	If edit.IsInitialized Then Return edit.Text
	Return mText
End Sub

Public Sub setHint (Value As String)
	mHint = Value
	ApplyTheme
End Sub

Public Sub getHint As String
	Return mHint
End Sub

'Number of text lines the area is sized for by PreferredHeight (the field itself scrolls beyond that).
Public Sub setRows (Value As Int)
	mRows = Max(1, Value)
End Sub

Public Sub getRows As Int
	Return mRows
End Sub

Public Sub setInvalid (Value As Boolean)
	mInvalid = Value
	ApplyTheme
End Sub

Public Sub getInvalid As Boolean
	Return mInvalid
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

'The native EditText, for max length, input filters and so on.
#if B4A
Public Sub getEditText As EditText
	Dim e As EditText = edit.Native
	Return e
End Sub
#else if B4J
Public Sub getEditText As Object
	Return edit.Native
End Sub
#end if

Public Sub RequestFocus
	If edit.IsInitialized Then edit.RequestFocus
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
