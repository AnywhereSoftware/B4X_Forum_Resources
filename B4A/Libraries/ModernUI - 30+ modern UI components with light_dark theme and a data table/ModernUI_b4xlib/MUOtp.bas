B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Length, DisplayName: Length, FieldType: Int, DefaultValue: 6
#DesignerProperty: Key: Numeric, DisplayName: Numbers only, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Invalid, DisplayName: Invalid, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: Changed (Value As String)
#Event: Complete (Value As String)

'ModernUI one-time code input (ReUI "input OTP"): a row of boxes, one per character. Tap it and type;
'the characters fill the boxes. Complete is raised when the last box is filled. The input is a native
'EditText laid over the boxes (invisible), so the keyboard, paste, autofill and TalkBack work as usual;
'the base view should be at least 48dip tall. Set ContentDescription to say what the code is for.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private boxes, digits As List
	Private ring, editView As B4XView
	Private edit As MUTextBox
	Private mLength As Int = 6
	Private mNumeric As Boolean = True
	Private mValue As String
	Private mInvalid As Boolean
	Private mEnabled As Boolean = True
	Private mFocused As Boolean
	Private mDescription As String = "Verification code"
	Private mDisposed As Boolean
	Private Const BOX_HEIGHT As Int = 48dip
	Private Const BOX_GAP As Int = 8dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	boxes.Initialize
	digits.Initialize
End Sub

Public Sub AddToParent (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim b As B4XView = xui.CreatePanel("")
	Parent.AddView(b, Left, Top, Width, Height)
	Dim props As Map
	props.Initialize
	DesignerCreateView(b, Null, props)
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	If boxes.IsInitialized = False Then
		boxes.Initialize
		digits.Initialize
	End If
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	mLength = Max(2, Min(8, Props.GetDefault("Length", mLength)))
	mNumeric = Props.GetDefault("Numeric", mNumeric)
	mInvalid = Props.GetDefault("Invalid", mInvalid)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	ring = xui.CreatePanel("")
	mBase.AddView(ring, 0, 0, 1dip, 1dip)
	edit.Initialize(Me, "edit", False)
	editView = edit.View
	edit.MakeTransparent
	edit.TextColor = xui.Color_Transparent
	MUNative.SetPadding(editView, 0, 0, 0, 0)
	MUNative.SetCursorVisible(editView, False)
	ConfigureInput
	MUNative.SetClipChildren(mBase, False)
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub ConfigureInput
	If mNumeric Then edit.Mode = "numbers" Else edit.Mode = "text"
End Sub

'Creates the boxes again (the length changed). The input stays on top of them.
Private Sub Rebuild
	If mBase.IsInitialized = False Then Return
	For Each v As B4XView In boxes
		v.RemoveViewFromParent
	Next
	For Each v As B4XView In digits
		v.RemoveViewFromParent
	Next
	boxes.Clear
	digits.Clear
	editView.RemoveViewFromParent
	For i = 0 To mLength - 1
		Dim box As B4XView = xui.CreatePanel("")
		Dim l As Label
		l.Initialize("")
		Dim dv As B4XView = l
		dv.SetTextAlignment("CENTER", "CENTER")
		MUNative.SetDecorative(dv)
		mBase.AddView(box, 0, 0, 1dip, 1dip)
		mBase.AddView(dv, 0, 0, 1dip, 1dip)
		boxes.Add(box)
		digits.Add(dv)
	Next
	mBase.AddView(editView, 0, 0, mBase.Width, mBase.Height)
	If mValue.Length > mLength Then mValue = mValue.SubString2(0, mLength)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Private Sub BoxWidth (Width As Double) As Int
	Return Min(48dip, (Width - (mLength - 1) * BOX_GAP) / mLength)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If ring.IsInitialized = False Or boxes.Size = 0 Then Return
	Dim bw As Int = BoxWidth(Width)
	Dim total As Int = mLength * bw + (mLength - 1) * BOX_GAP
	Dim left As Int = (Width - total) / 2
	Dim h As Int = Min(Height, BOX_HEIGHT)
	Dim top As Int = (Height - h) / 2
	For i = 0 To mLength - 1
		Dim box As B4XView = boxes.Get(i)
		Dim dv As B4XView = digits.Get(i)
		box.SetLayoutAnimated(0, left + i * (bw + BOX_GAP), top, bw, h)
		dv.SetLayoutAnimated(0, left + i * (bw + BOX_GAP), top, bw, h)
	Next
	editView.SetLayoutAnimated(0, 0, 0, Width, Height)
	PlaceRing
End Sub

'The focus ring goes around the box that receives the next character.
Private Sub PlaceRing
	If boxes.Size = 0 Then Return
	Dim index As Int = Min(mValue.Length, mLength - 1)
	Dim box As B4XView = boxes.Get(index)
	ring.SetLayoutAnimated(0, box.Left - 3dip, box.Top - 3dip, box.Width + 6dip, box.Height + 6dip)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Or boxes.Size = 0 Then Return
	Dim activeIndex As Int = Min(mValue.Length, mLength - 1)
	For i = 0 To mLength - 1
		Dim box As B4XView = boxes.Get(i)
		Dim dv As B4XView = digits.Get(i)
		Dim border As Int = MUTheme.GetColor(MUTheme.CONTROL)
		If mInvalid Then
			border = MUTheme.GetColor(MUTheme.DESTRUCTIVE)
		Else If mFocused And i = activeIndex Then
			border = MUTheme.GetColor(MUTheme.RING)
		End If
		box.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 1dip, border, MUTheme.ControlRadius)
		dv.Font = MUTheme.Font(20, 600)
		dv.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
		If i < mValue.Length Then dv.Text = mValue.SubString2(i, i + 1) Else dv.Text = ""
	Next
	Dim ringColor As Int = 0
	If mInvalid Then
		Dim alpha As Float = 0.2
		If MUTheme.IsDark Then alpha = 0.4
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.DESTRUCTIVE), alpha)
	Else If mFocused Then
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), 0.5)
	End If
	ring.Visible = ringColor <> 0
	If ringColor <> 0 Then ring.SetColorAndBorder(xui.Color_Transparent, 3dip, ringColor, MUTheme.ControlRadius + 3dip)
	editView.Enabled = mEnabled
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	MUNative.SetContentDescription(editView, mDescription & ", " & mLength)
	PlaceRing
End Sub

Private Sub edit_TextChanged (Old As String, New As String)
	If mDisposed Then Return
	Dim text As String = New
	If text.Length > mLength Then
		text = text.SubString2(0, mLength)
		edit.Text = text
		edit.SelectionStart = text.Length
	End If
	If text = mValue Then Return
	mValue = text
	ApplyTheme
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_Changed", 1) Then
		CallSub2(mCallback, mEventName & "_Changed", mValue)
	End If
	If mValue.Length = mLength And mCallback <> Null And xui.SubExists(mCallback, mEventName & "_Complete", 1) Then
		CallSub2(mCallback, mEventName & "_Complete", mValue)
	End If
End Sub

Private Sub edit_FocusChanged (HasFocus As Boolean)
	mFocused = HasFocus
	ApplyTheme
End Sub

'The characters typed so far. Setting it by code does not raise Changed or Complete.
Public Sub setValue (Text As String)
	mValue = Text
	If mValue.Length > mLength Then mValue = mValue.SubString2(0, mLength)
	If edit.IsInitialized Then
		edit.Text = mValue
		edit.SelectionStart = mValue.Length
	End If
	ApplyTheme
End Sub

Public Sub getValue As String
	Return mValue
End Sub

Public Sub Clear
	setValue("")
End Sub

'Number of characters, from 2 to 8.
Public Sub setLength (Count As Int)
	mLength = Max(2, Min(8, Count))
	Rebuild
End Sub

Public Sub getLength As Int
	Return mLength
End Sub

'True (default) shows the number keyboard; False accepts letters too.
Public Sub setNumeric (Value As Boolean)
	mNumeric = Value
	If edit.IsInitialized Then ConfigureInput
End Sub

Public Sub getNumeric As Boolean
	Return mNumeric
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

'What the code is for ("Verification code"). TalkBack adds the number of characters.
Public Sub setContentDescription (Value As String)
	mDescription = Value
	ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub RequestFocus
	If edit.IsInitialized Then edit.RequestFocus
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
