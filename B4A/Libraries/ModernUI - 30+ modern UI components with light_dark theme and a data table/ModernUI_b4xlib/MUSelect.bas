B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Items, DisplayName: Items (separated by |), FieldType: String, DefaultValue: One|Two|Three
#DesignerProperty: Key: Placeholder, DisplayName: Placeholder, FieldType: String, DefaultValue: Select...
#DesignerProperty: Key: SelectedIndex, DisplayName: Selected index (-1 for none), FieldType: Int, DefaultValue: -1
#DesignerProperty: Key: Invalid, DisplayName: Invalid, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: SelectionChanged (Index As Int, Value As String)

'ModernUI select (ReUI look): a field that opens a list of choices below it (above it when there is no
'room). The list is drawn over the page, so it is never clipped by a card or a scroll view, and it
'scrolls when there are more than six items. Tapping outside closes it; call HandleBack from
'Activity_KeyPress so the back button closes it too.
'The list is added to the top-most layout above the field; set OverlayRoot to use another one.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private ring, frame, textView, chevronView, touch As B4XView
	Private mItems As List
	Private mSelected As Int = -1
	Private mPlaceholder As String = "Select..."
	Private mInvalid As Boolean
	Private mEnabled As Boolean = True
	Private mDescription As String
	Private mOpen, mDisposed As Boolean
	Private mOverlayRoot, scrim As B4XView
	Private Const ITEM_HEIGHT As Int = 44dip
	Private Const MAX_VISIBLE As Int = 6
	Private Const POPUP_PAD As Int = 4dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	mItems.Initialize
End Sub

Public Sub AddToParent (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim b As B4XView = xui.CreatePanel("")
	Parent.AddView(b, Left, Top, Width, Height)
	Dim props As Map
	props.Initialize
	DesignerCreateView(b, Null, props)
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	If mItems.IsInitialized = False Then mItems.Initialize
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	mPlaceholder = Props.GetDefault("Placeholder", mPlaceholder)
	mInvalid = Props.GetDefault("Invalid", mInvalid)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mSelected = Props.GetDefault("SelectedIndex", mSelected)
	If mItems.Size = 0 Then FillItems(Props.GetDefault("Items", "One|Two|Three"))
	If mSelected >= mItems.Size Then mSelected = -1
	mBase.Color = xui.Color_Transparent
	ring = xui.CreatePanel("")
	frame = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	textView = l
	textView.SetTextAlignment("CENTER", "LEFT")
	MUNative.SetSingleLineEllipsis(textView)
	MUNative.SetDecorative(textView)
	Dim iv As ImageView
	iv.Initialize("")
	chevronView = iv
	MUNative.SetDecorative(chevronView)
	touch = xui.CreatePanel("touch")
	touch.Color = xui.Color_Transparent
	mBase.AddView(ring, 0, 0, 1dip, 1dip)
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(textView, 0, 0, 1dip, 1dip)
	mBase.AddView(chevronView, 0, 0, 1dip, 1dip)
	mBase.AddView(touch, 0, 0, 1dip, 1dip)
	MUNative.SetClipChildren(mBase, False)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub FillItems (Text As String)
	mItems.Clear
	For Each part As String In Regex.Split("\|", Text)
		If part.Trim <> "" Then mItems.Add(part.Trim)
	Next
End Sub

Private Sub FrameHeight As Int
	Return 36dip
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If frame.IsInitialized = False Then Return
	Dim ringSize As Int = 3dip
	Dim h As Int = Min(Height, FrameHeight)
	Dim top As Int = (Height - h) / 2
	frame.SetLayoutAnimated(0, 0, top, Width, h)
	ring.SetLayoutAnimated(0, -ringSize, top - ringSize, Width + 2 * ringSize, h + 2 * ringSize)
	textView.SetLayoutAnimated(0, 12dip, top, Max(1dip, Width - 12dip - 36dip), h)
	chevronView.SetLayoutAnimated(0, Width - 12dip - 16dip, top + (h - 16dip) / 2, 16dip, 16dip)
	touch.SetLayoutAnimated(0, 0, 0, Width, Height)
	MUNative.SetRipple2(touch, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.06), MUTheme.ControlRadius, 0, top)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim borderColor As Int = MUTheme.GetColor(MUTheme.CONTROL)
	Dim ringColor As Int = 0
	If mInvalid Then
		borderColor = MUTheme.GetColor(MUTheme.DESTRUCTIVE)
		Dim alpha As Float = 0.2
		If MUTheme.IsDark Then alpha = 0.4
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.DESTRUCTIVE), alpha)
	Else If mOpen Then
		borderColor = MUTheme.GetColor(MUTheme.RING)
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), 0.5)
	End If
	frame.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 1dip, borderColor, MUTheme.ControlRadius)
	If ringColor <> 0 Then
		ring.SetColorAndBorder(xui.Color_Transparent, 3dip, ringColor, MUTheme.ControlRadius + 3dip)
		ring.Visible = True
	Else
		ring.Visible = False
	End If
	textView.Font = MUTheme.Font(14, 400)
	Dim shown As String = mPlaceholder
	If mSelected >= 0 And mSelected < mItems.Size Then shown = mItems.Get(mSelected)
	textView.Text = shown
	If mSelected >= 0 Then textView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND) Else textView.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim iconName As String = "chevron-down"
	If mOpen Then iconName = "chevron-up"
	Dim bmp As B4XBitmap = MUIcons.Render(iconName, 16dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 2)
	If bmp.IsInitialized Then chevronView.SetBitmap(bmp)
	touch.Enabled = mEnabled
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	Dim word As String = MUTheme.GetCollapsedText
	If mOpen Then word = MUTheme.GetExpandedText
	Dim description As String = shown & ", " & word
	If mDescription <> "" Then description = mDescription & ", " & description
	MUNative.SetContentDescription(touch, description)
End Sub

Private Sub touch_Click
	If mDisposed Or mEnabled = False Then Return
	If mOpen Then Close Else Open
End Sub
#if B4J
Private Sub touch_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then touch_Click
End Sub
#end if

'Opens the list. The user does it by tapping the field.
Public Sub Open
	If mOpen Or mDisposed Or mEnabled = False Or mItems.Size = 0 Then Return
	Dim root As B4XView = mOverlayRoot
	If root.IsInitialized = False Then root = MUOverlay.FindRoot(mBase)
	mOpen = True
	scrim = xui.CreatePanel("scrim")
	scrim.Color = xui.Color_Transparent
	root.AddView(scrim, 0, 0, root.Width, root.Height)
	Dim pos() As Int = MUOverlay.PositionIn(root, mBase)
	Dim count As Int = mItems.Size
	Dim visible As Int = Min(count, MAX_VISIBLE)
	Dim w As Int = Min(Max(mBase.Width, 160dip), root.Width - 16dip)
	Dim h As Int = visible * ITEM_HEIGHT + 2 * POPUP_PAD
	Dim frameTop As Int = pos(1) + (mBase.Height - FrameHeight) / 2
	Dim left As Int = Max(8dip, Min(pos(0), root.Width - w - 8dip))
	Dim top As Int = MUOverlay.PopupTop(frameTop, frameTop + FrameHeight, h, root.Height)
	Dim popup As B4XView = xui.CreatePanel("")
	scrim.AddView(popup, left, top, w, h)
	popup.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.ControlRadius)
	MUNative.SetClickable(popup, True)
	Dim rows As B4XView = popup
	If count > MAX_VISIBLE Then
		Dim scroller As MUScrollBox
		scroller.Initialize(count * ITEM_HEIGHT, False)
		popup.AddView(scroller.View, POPUP_PAD, POPUP_PAD, w - 2 * POPUP_PAD, visible * ITEM_HEIGHT)
		rows = scroller.Panel
		rows.Color = xui.Color_Transparent
	End If
	Dim rowLeft As Int = 0
	Dim rowTop As Int = 0
	Dim rowWidth As Int = w - 2 * POPUP_PAD
	If count <= MAX_VISIBLE Then
		rowLeft = POPUP_PAD
		rowTop = POPUP_PAD
	End If
	For i = 0 To count - 1
		AddRow(rows, i, rowLeft, rowTop + i * ITEM_HEIGHT, rowWidth)
	Next
	MUNative.SetPaneTitle(popup, mPlaceholder)
	popup.Alpha = 0
	popup.SetAlphaAnimated(MUNative.Duration(120), 1)
	ApplyTheme
End Sub

Private Sub AddRow (Parent As B4XView, Index As Int, Left As Int, Top As Int, Width As Int)
	Dim row As B4XView = xui.CreatePanel("row")
	row.Color = xui.Color_Transparent
	row.Tag = Index
	Parent.AddView(row, Left, Top, Width, ITEM_HEIGHT)
	Dim l As Label
	l.Initialize("")
	Dim lv As B4XView = l
	lv.SetTextAlignment("CENTER", "LEFT")
	MUNative.SetSingleLineEllipsis(lv)
	MUNative.SetDecorative(lv)
	Dim isChosen As Boolean = Index = mSelected
	lv.Text = mItems.Get(Index)
	lv.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	If isChosen Then lv.Font = MUTheme.Font(14, 500) Else lv.Font = MUTheme.Font(14, 400)
	row.AddView(lv, 8dip, 0, Width - 16dip - 24dip, ITEM_HEIGHT)
	If isChosen Then
		Dim iv As ImageView
		iv.Initialize("")
		Dim check As B4XView = iv
		MUNative.SetDecorative(check)
		row.AddView(check, Width - 8dip - 16dip, (ITEM_HEIGHT - 16dip) / 2, 16dip, 16dip)
		Dim bmp As B4XBitmap = MUIcons.Render("check", 16dip, MUTheme.GetColor(MUTheme.FOREGROUND), 2)
		If bmp.IsInitialized Then check.SetBitmap(bmp)
	End If
	MUNative.SetRipple(row, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.08), MUTheme.ControlRadius - 2dip, 0)
	MUNative.SetContentDescription(row, mItems.Get(Index))
	MUNative.SetSelected(row, isChosen)
End Sub

Private Sub row_Click
	Dim row As B4XView = Sender
	Dim index As Int = row.Tag
	mSelected = index
	Close
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_SelectionChanged", 2) Then
		CallSub3(mCallback, mEventName & "_SelectionChanged", index, mItems.Get(index))
	End If
End Sub
#if B4J
Private Sub row_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then row_Click
End Sub
#end if

Private Sub scrim_Click
	Close
End Sub
#if B4J
Private Sub scrim_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then scrim_Click
End Sub
#end if

'Closes the list without changing the selection.
Public Sub Close
	If mOpen = False Then Return
	mOpen = False
	If scrim.IsInitialized Then scrim.RemoveViewFromParent
	ApplyTheme
End Sub

Public Sub IsOpen As Boolean
	Return mOpen
End Sub

'Call it from Activity_KeyPress: closes the list and returns True when the back button was used on it.
Public Sub HandleBack As Boolean
	If mOpen Then
		Close
		Return True
	End If
	Return False
End Sub

'The layout that receives the list. By default the top-most layout above the field is used.
Public Sub setOverlayRoot (Value As B4XView)
	mOverlayRoot = Value
End Sub

'The choices separated by |, for example "Spain|Mexico|Chile".
Public Sub setItems (Value As String)
	FillItems(Value)
	If mSelected >= mItems.Size Then mSelected = -1
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getItems As String
	Dim sb As StringBuilder
	sb.Initialize
	For i = 0 To mItems.Size - 1
		If i > 0 Then sb.Append("|")
		sb.Append(mItems.Get(i))
	Next
	Return sb.ToString
End Sub

'The same with a list of strings (choices that contain | need this one).
Public Sub SetItems2 (Choices As List)
	mItems.Clear
	For Each c As String In Choices
		mItems.Add(c)
	Next
	If mSelected >= mItems.Size Then mSelected = -1
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getCount As Int
	Return mItems.Size
End Sub

'-1 means nothing chosen (the placeholder is shown). Changing it by code does not raise SelectionChanged.
Public Sub setSelectedIndex (Value As Int)
	If Value < 0 Or Value >= mItems.Size Then mSelected = -1 Else mSelected = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getSelectedIndex As Int
	Return mSelected
End Sub

'The chosen text, or an empty string.
Public Sub getValue As String
	If mSelected < 0 Or mSelected >= mItems.Size Then Return ""
	Return mItems.Get(mSelected)
End Sub

Public Sub setPlaceholder (Value As String)
	mPlaceholder = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getPlaceholder As String
	Return mPlaceholder
End Sub

Public Sub setInvalid (Value As Boolean)
	mInvalid = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getInvalid As Boolean
	Return mInvalid
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

'What the field is for ("Country"). TalkBack reads it before the chosen value.
Public Sub setContentDescription (Value As String)
	mDescription = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	Close
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
