B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Text, DisplayName: Text, FieldType: String, DefaultValue:
#DesignerProperty: Key: Hint, DisplayName: Hint, FieldType: String, DefaultValue: Type here
#DesignerProperty: Key: LeadingIcon, DisplayName: Leading icon (name from MUIcons), FieldType: String, DefaultValue:
#DesignerProperty: Key: Invalid, DisplayName: Invalid, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: TextChanged (Old As String, New As String)
#Event: EnterPressed
#Event: FocusChanged (HasFocus As Boolean)

'ModernUI input (ReUI look): 36dip field with a 1dip control border and a 3dip focus ring.
'The ring is drawn just outside the base view, so keep 3dip of free space around it if you can.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private ring, frame, editView, leadingView As B4XView
	Private mLeadingIcon As String
	Private edit As MUTextBox
	Private mText As String
	Private mHint As String = "Type here"
	Private mInvalid As Boolean
	Private mEnabled As Boolean = True
	Private mFocused As Boolean
	Private mDescription As String
	Private mDisposed As Boolean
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
	mHint = Props.GetDefault("Hint", mHint)
	mLeadingIcon = Props.GetDefault("LeadingIcon", mLeadingIcon)
	mInvalid = Props.GetDefault("Invalid", mInvalid)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	ring = xui.CreatePanel("")
	frame = xui.CreatePanel("")
	Dim iv As ImageView
	iv.Initialize("")
	leadingView = iv
	edit.Initialize(Me, "edit", False)
	editView = edit.View
	edit.MakeTransparent
	mBase.AddView(ring, 0, 0, 1dip, 1dip)
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(leadingView, 0, 0, 1dip, 1dip)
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
	Dim h As Int = Min(Height, 36dip)
	Dim top As Int = (Height - h) / 2
	frame.SetLayoutAnimated(0, 0, top, Width, h)
	'The ring is drawn outside the base view (clip children is off), so the field has the full width.
	ring.SetLayoutAnimated(0, -ringSize, top - ringSize, Width + 2 * ringSize, h + 2 * ringSize)
	If mLeadingIcon <> "" Then
		leadingView.Visible = True
		leadingView.SetLayoutAnimated(0, 12dip, top + (h - 16dip) / 2, 16dip, 16dip)
		editView.SetLayoutAnimated(0, 34dip, top, Max(1dip, Width - 44dip), h)
	Else
		leadingView.Visible = False
		editView.SetLayoutAnimated(0, 10dip, top, Max(1dip, Width - 20dip), h)
	End If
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
	If mLeadingIcon <> "" Then
		Dim bmp As B4XBitmap = MUIcons.Render(mLeadingIcon, 16dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 2)
		If bmp.IsInitialized Then leadingView.SetBitmap(bmp)
		MUNative.SetDecorative(leadingView)
	End If
	Layout(mBase.Width, mBase.Height)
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

Private Sub edit_EnterPressed
	If mDisposed Then Return
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_EnterPressed", 0) Then
		CallSub(mCallback, mEventName & "_EnterPressed")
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

'Name of an MUIcons icon drawn inside the field, before the text (a magnifier for a search field).
Public Sub setLeadingIcon (Value As String)
	mLeadingIcon = Value
	ApplyTheme
End Sub

Public Sub getLeadingIcon As String
	Return mLeadingIcon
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

'The native EditText, for input type, max length and so on.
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

'A number keyboard: Signed allows a minus sign and Decimals a decimal separator.
Public Sub SetNumberKind (Signed As Boolean, Decimals As Boolean)
	If edit.IsInitialized Then edit.SetNumberKind(Signed, Decimals)
End Sub

Public Sub RequestFocus
	If edit.IsInitialized Then edit.RequestFocus
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
