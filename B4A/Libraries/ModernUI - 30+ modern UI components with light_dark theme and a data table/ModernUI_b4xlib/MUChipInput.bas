B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Hint, DisplayName: Hint, FieldType: String, DefaultValue: Add a tag
#DesignerProperty: Key: MaxTags, DisplayName: Max tags (0 = no limit), FieldType: Int, DefaultValue: 0
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: TagAdded (Text As String)
#Event: TagRemoved (Text As String)
#Event: HeightChanged (Height As Int)

'ModernUI tag input: a bordered field that holds removable chips and a text box. Enter, a comma or leaving the
'field turns the typed text into a chip; the cross on a chip removes it. The field grows with the rows of
'chips, so listen to HeightChanged (and use PreferredHeight) to move what is below it.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private ring, frame, editView As B4XView
	Private edit As MUTextBox
	Private tags, chipViews As List
	Private mHint As String = "Add a tag"
	Private mMaxTags As Int
	Private mEnabled As Boolean = True
	Private mFocused As Boolean
	Private mDescription As String = "Tags"
	Private mRemoveText As String = "Remove"
	Private mAllowDuplicates As Boolean
	Private mDisposed As Boolean
	Private mHeight As Int
	Private Const CHIP_H As Int = 28dip
	Private Const PAD As Int = 6dip
	Private Const ROW_GAP As Int = 6dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	tags.Initialize
	chipViews.Initialize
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
	If tags.IsInitialized = False Then
		tags.Initialize
		chipViews.Initialize
	End If
	mHint = Props.GetDefault("Hint", mHint)
	mMaxTags = Props.GetDefault("MaxTags", mMaxTags)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	ring = xui.CreatePanel("")
	frame = xui.CreatePanel("")
	edit.Initialize(Me, "edit", False)
	editView = edit.View
	edit.MakeTransparent
	mBase.AddView(ring, 0, 0, 1dip, 1dip)
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(editView, 0, 0, 1dip, 1dip)
	MUNative.SetClipChildren(mBase, False)
	MUNative.SetPadding(editView, 0, 0, 0, 0)
	mHeight = mBase.Height
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

Private Sub ChipWidth (Text As String) As Int
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Font = MUTheme.Font(13, 500)
	x.Text = Text
	Return MUNative.MeasureText(x) + 2dip + 12dip + 30dip
End Sub

'Where everything goes. Returns the height the field needs.
Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	For Each v As B4XView In chipViews
		v.RemoveViewFromParent
	Next
	chipViews.Clear
	Dim w As Int = mBase.Width
	Dim x As Int = PAD
	Dim y As Int = PAD
	Dim minEdit As Int = 96dip
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	For i = 0 To tags.Size - 1
		Dim text As String = tags.Get(i)
		Dim cw As Int = Min(ChipWidth(text), w - 2 * PAD)
		If x + cw > w - PAD And x > PAD Then
			x = PAD
			y = y + CHIP_H + ROW_GAP
		End If
		Dim chip As B4XView = xui.CreatePanel("")
		chip.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, CHIP_H / 2)
		mBase.AddView(chip, x, y, cw, CHIP_H)
		MUNative.SetDecorative(chip)
		Dim lbl As B4XView = MUKit.MakeLabel(chip, text, 13, 500, fore, "LEFT", 12dip, 0, Max(1dip, cw - 12dip - 30dip), CHIP_H)
		MUNative.SetSingleLineEllipsis(lbl)
		MUNative.SetDecorative(lbl)
		Dim ic As B4XView = MUKit.MakeIcon(chip, "x", 12dip, fore, 2.4, cw - 24dip, (CHIP_H - 12dip) / 2)
		Dim t As B4XView = xui.CreatePanel("remove")
		t.Color = xui.Color_Transparent
		t.Tag = i
		mBase.AddView(t, x + cw - 40dip, y - 8dip, 40dip, CHIP_H + 16dip)
		t.Enabled = mEnabled
		MUNative.SetContentDescription(t, mRemoveText & " " & text)
		MUNative.SetRipple2(t, MUTheme.WithAlpha(fore, 0.12), CHIP_H / 2, 4dip, 8dip)
		chipViews.Add(chip)
		chipViews.Add(t)
		x = x + cw + 6dip
	Next
	If x + minEdit > w - PAD And x > PAD Then
		x = PAD
		y = y + CHIP_H + ROW_GAP
	End If
	editView.SetLayoutAnimated(0, x + 4dip, y, Max(1dip, w - x - PAD - 4dip), CHIP_H)
	Dim h As Int = Max(44dip, y + CHIP_H + PAD)
	frame.SetLayoutAnimated(0, 0, 0, w, h)
	ring.SetLayoutAnimated(0, -3dip, -3dip, w + 6dip, h + 6dip)
	editView.BringToFront
	For Each c As B4XView In chipViews
		If c.Tag <> Null Then c.BringToFront
	Next
	Dim changed As Boolean = (h <> mHeight)
	mHeight = h
	If changed Then
		mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, w, h)
	End If
	ApplyColors
	If changed Then MUKit.Raise1(mCallback, mEventName, "_HeightChanged", h)
End Sub

Private Sub ApplyColors
	Dim borderColor As Int = MUTheme.GetColor(MUTheme.CONTROL)
	If mFocused Then
		borderColor = MUTheme.GetColor(MUTheme.RING)
		ring.SetColorAndBorder(xui.Color_Transparent, 3dip, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), 0.5), MUTheme.ControlRadius + 3dip)
		ring.Visible = True
	Else
		ring.Visible = False
	End If
	frame.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 1dip, borderColor, MUTheme.ControlRadius)
	edit.Font = MUTheme.Font(14, 400)
	edit.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	edit.HintColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	edit.Hint = mHint
	editView.Enabled = mEnabled And (mMaxTags <= 0 Or tags.Size < mMaxTags)
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	MUNative.SetContentDescription(editView, mDescription)
End Sub

Public Sub ApplyTheme
	Rebuild
End Sub

'Height in pixels the field needs now.
Public Sub PreferredHeight As Int
	Return mHeight
End Sub

'Adds a chip. Returns False when the text is empty, repeated (unless duplicates are allowed) or MaxTags is reached.
Public Sub AddTag (Text As String) As Boolean
	Dim v As String = Text.Trim
	If v = "" Then Return False
	If mMaxTags > 0 And tags.Size >= mMaxTags Then Return False
	If mAllowDuplicates = False Then
		For Each existing As String In tags
			If existing.ToLowerCase = v.ToLowerCase Then Return False
		Next
	End If
	tags.Add(v)
	Rebuild
	MUNative.Announce(editView, v)
	MUKit.Raise1(mCallback, mEventName, "_TagAdded", v)
	Return True
End Sub

Public Sub RemoveTag (Text As String)
	For i = 0 To tags.Size - 1
		If tags.Get(i) = Text Then
			RemoveAt(i)
			Return
		End If
	Next
End Sub

Private Sub RemoveAt (Index As Int)
	Dim v As String = tags.Get(Index)
	tags.RemoveAt(Index)
	Rebuild
	MUNative.Announce(editView, mRemoveText & " " & v)
	MUKit.Raise1(mCallback, mEventName, "_TagRemoved", v)
End Sub

Private Sub remove_Click
	If mDisposed Or mEnabled = False Then Return
	Dim t As B4XView = Sender
	Dim index As Int = t.Tag
	If index >= 0 And index < tags.Size Then RemoveAt(index)
End Sub
#if B4J
Private Sub remove_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then remove_Click
End Sub
#end if

'The chips, in order, as a new list of strings.
Public Sub TagList As List
	Dim result As List
	result.Initialize
	result.AddAll(tags)
	Return result
End Sub

'Replaces every chip. It raises no events.
Public Sub SetTags (Values As List)
	tags.Clear
	For Each s As String In Values
		If s.Trim <> "" Then tags.Add(s.Trim)
	Next
	Rebuild
End Sub

Public Sub ClearTags
	tags.Clear
	Rebuild
End Sub

Private Sub CommitText
	Dim raw As String = edit.Text.Replace(",", "").Trim
	If raw = "" Then
		edit.Text = ""
		Return
	End If
	If AddTag(raw) Then
		edit.Text = ""
	Else If mMaxTags > 0 And tags.Size >= mMaxTags Then
		edit.Text = ""
	End If
End Sub

Private Sub edit_TextChanged (Old As String, New As String)
	If mDisposed Then Return
	If New.EndsWith(",") Then CommitText
End Sub

Private Sub edit_EnterPressed
	CommitText
End Sub

Private Sub edit_FocusChanged (HasFocus As Boolean)
	mFocused = HasFocus
	If HasFocus = False Then CommitText
	ApplyColors
End Sub

Public Sub setHint (Value As String)
	mHint = Value
	If edit.IsInitialized Then ApplyColors
End Sub

Public Sub getHint As String
	Return mHint
End Sub

Public Sub setMaxTags (Value As Int)
	mMaxTags = Max(0, Value)
	If edit.IsInitialized Then ApplyColors
End Sub

Public Sub getMaxTags As Int
	Return mMaxTags
End Sub

Public Sub setAllowDuplicates (Value As Boolean)
	mAllowDuplicates = Value
End Sub

Public Sub getAllowDuplicates As Boolean
	Return mAllowDuplicates
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	Rebuild
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	If edit.IsInitialized Then ApplyColors
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

'The word before the name on each remove button ("Remove Design"), to translate the control.
Public Sub setRemoveText (Value As String)
	mRemoveText = Value
	Rebuild
End Sub

Public Sub getRemoveText As String
	Return mRemoveText
End Sub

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

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If editView.IsInitialized Then editView.Enabled = False
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
