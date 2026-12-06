B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: MoveButtons, DisplayName: Arrow buttons instead of a handle, FieldType: Boolean, DefaultValue: False
#Event: ItemMoved (FromIndex As Int, ToIndex As Int)
#Event: ItemClick (Index As Int)

'ModernUI sortable list (ReUI look): rows that the user reorders by dragging the grip at the right. The row
'follows the finger, the others step aside and the order changes when the finger is lifted (ItemMoved).
'Dragging cannot be done with a screen reader, so MoveButtons shows an up and a down arrow on every row
'instead of the grip: the same reordering with two taps. The view is as tall as its rows (PreferredHeight)
'and does not scroll by itself: put it in a page that does, and keep the row you move on the screen.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private titles, subtitles, order As List
	Private rowViews As List
	Private mMoveButtons As Boolean
	Private mDescription As String = "Reorderable list"
	Private mMoveUpText As String = "Move up"
	Private mMoveDownText As String = "Move down"
	Private mPositionText As String = "Position"
	Private mDisposed As Boolean
	Private mDragging As Boolean
	Private dragIndex, dragSlot, mDownY As Int
	Private dragStartTop As Int
	Private Const ROW_H As Int = 60dip
	Private Const GAP As Int = 8dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	InitLists
End Sub

Private Sub InitLists
	titles.Initialize
	subtitles.Initialize
	order.Initialize
	rowViews.Initialize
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
	If titles.IsInitialized = False Then InitLists
	mMoveButtons = Props.GetDefault("MoveButtons", mMoveButtons)
	mBase.Color = xui.Color_Transparent
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	If mDragging = False Then Rebuild
End Sub

'Adds a row. Subtitle can be "".
Public Sub AddItem (Title As String, Subtitle As String)
	order.Add(titles.Size)
	titles.Add(Title)
	subtitles.Add(Subtitle)
	Rebuild
End Sub

Public Sub ClearItems
	titles.Clear
	subtitles.Clear
	order.Clear
	Rebuild
End Sub

Public Sub getCount As Int
	Return order.Size
End Sub

'The title of the row that is at Position now (0 is the first).
Public Sub GetTitle (Position As Int) As String
	If Position < 0 Or Position >= order.Size Then Return ""
	Return titles.Get(order.Get(Position))
End Sub

'The titles in their current order.
Public Sub GetTitles As List
	Dim result As List
	result.Initialize
	For Each i As Int In order
		result.Add(titles.Get(i))
	Next
	Return result
End Sub

'Moves a row by code. ItemMoved is not raised.
Public Sub Move (FromIndex As Int, ToIndex As Int)
	If FromIndex < 0 Or FromIndex >= order.Size Or ToIndex < 0 Or ToIndex >= order.Size Then Return
	Dim v As Int = order.Get(FromIndex)
	order.RemoveAt(FromIndex)
	order.InsertAt(ToIndex, v)
	Rebuild
End Sub

'Height in pixels that fits every row.
Public Sub PreferredHeight As Int
	Return Max(ROW_H, order.Size * (ROW_H + GAP) - GAP)
End Sub

Private Sub SlotTop (Slot As Int) As Int
	Return Slot * (ROW_H + GAP)
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	rowViews.Clear
	Dim n As Int = order.Size
	If n = 0 Then Return
	For slot = 0 To n - 1
		BuildRow(slot)
	Next
	If mBase.Height <> PreferredHeight Then mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, mBase.Width, PreferredHeight)
	MUNative.SetContentDescription(mBase, mDescription)
End Sub

'One row for the item shown at Slot: a card with the texts and a grip or two arrows.
Private Sub BuildRow (Slot As Int)
	Dim item As Int = order.Get(Slot)
	Dim w As Int = mBase.Width
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim row As B4XView = xui.CreatePanel("")
	mBase.AddView(row, 0, SlotTop(Slot), w, ROW_H)
	row.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.ControlRadius + 2dip)
	row.Tag = item
	rowViews.Add(row)
	Dim rightPad As Int = 56dip
	If mMoveButtons Then rightPad = 96dip
	Dim sub1 As String = subtitles.Get(item)
	Dim top1 As Int = 0
	If sub1 = "" Then
		top1 = (ROW_H - 22dip) / 2
	Else
		top1 = 10dip
	End If
	Dim t As B4XView = MUKit.MakeLabel(row, titles.Get(item), 14, 600, fore, "LEFT", 16dip, top1, w - 16dip - rightPad, 22dip)
	MUNative.SetSingleLineEllipsis(t)
	MUNative.SetDecorative(t)
	If sub1 <> "" Then
		Dim s As B4XView = MUKit.MakeLabel(row, sub1, 13, 400, muted, "LEFT", 16dip, 32dip, w - 16dip - rightPad, 20dip)
		MUNative.SetSingleLineEllipsis(s)
		MUNative.SetDecorative(s)
	End If
	Dim say As String = titles.Get(item) & ", " & mPositionText & " " & (Slot + 1) & " / " & order.Size
	If mMoveButtons Then
		AddArrow(row, "up", "chevron-up", w - 92dip, Slot > 0, mMoveUpText & " " & titles.Get(item), item)
		AddArrow(row, "down", "chevron-down", w - 48dip, Slot < order.Size - 1, mMoveDownText & " " & titles.Get(item), item)
	Else
		MUKit.MakeIcon(row, "menu", 18dip, muted, 2, w - 40dip, (ROW_H - 18dip) / 2)
		Dim grip As B4XView = xui.CreatePanel("grip")
		grip.Color = xui.Color_Transparent
		grip.Tag = item
		row.AddView(grip, w - 56dip, 0, 56dip, ROW_H)
		MUNative.SetContentDescription(grip, say)
	End If
	Dim body As B4XView = xui.CreatePanel("body")
	body.Color = xui.Color_Transparent
	body.Tag = item
	row.AddView(body, 0, 0, w - rightPad, ROW_H)
	MUNative.SetRipple(body, MUTheme.WithAlpha(fore, 0.06), MUTheme.ControlRadius + 2dip, 0)
	MUNative.SetContentDescription(body, say)
End Sub

Private Sub AddArrow (Row As B4XView, EventName As String, Icon As String, X As Int, CanUse As Boolean, Description As String, Item As Int)
	Dim color As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	If CanUse = False Then color = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	MUKit.MakeIcon(Row, Icon, 18dip, color, 2, X + 13dip, (ROW_H - 18dip) / 2)
	Dim t As B4XView = xui.CreatePanel(EventName)
	t.Color = xui.Color_Transparent
	t.Tag = Item
	Row.AddView(t, X, 0, 44dip, ROW_H)
	t.Enabled = CanUse
	MUNative.SetRipple2(t, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.1), 22dip, 0, 8dip)
	MUNative.SetContentDescription(t, Description)
End Sub

Private Sub SlotOfItem (Item As Int) As Int
	Return order.IndexOf(Item)
End Sub

Private Sub up_Click
	Dim t As B4XView = Sender
	Dim item As Int = t.Tag
	Dim slot As Int = SlotOfItem(item)
	If slot > 0 Then ShiftBy(slot, slot - 1)
End Sub
#if B4J
Private Sub up_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then up_Click
End Sub
#end if

Private Sub down_Click
	Dim t As B4XView = Sender
	Dim item As Int = t.Tag
	Dim slot As Int = SlotOfItem(item)
	If slot < order.Size - 1 Then ShiftBy(slot, slot + 1)
End Sub
#if B4J
Private Sub down_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then down_Click
End Sub
#end if

Private Sub ShiftBy (FromSlot As Int, ToSlot As Int)
	Move(FromSlot, ToSlot)
	MUNative.Announce(mBase, titles.Get(order.Get(ToSlot)) & ", " & mPositionText & " " & (ToSlot + 1))
	MUKit.Raise2(mCallback, mEventName, "_ItemMoved", FromSlot, ToSlot)
End Sub

Private Sub body_Click
	Dim t As B4XView = Sender
	Dim item As Int = t.Tag
	MUKit.Raise1(mCallback, mEventName, "_ItemClick", SlotOfItem(item))
End Sub
#if B4J
Private Sub body_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then body_Click
End Sub
#end if

'The grip: the row follows the finger and the others step aside.
Private Sub grip_Touch (Action As Int, X As Float, Y As Float)
	If mDisposed Then Return
	Dim g As B4XView = Sender
	Dim item As Int = g.Tag
	Select Action
		Case 0
			mDragging = True
			dragIndex = item
			dragSlot = SlotOfItem(item)
			mDownY = Y
			Dim row As B4XView = RowOf(item)
			dragStartTop = row.Top
			MUNative.SetDisallowIntercept(mBase, True)
			row.BringToFront
			row.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.RING), MUTheme.ControlRadius + 2dip)
		Case 2
			If mDragging = False Then Return
			Dim row2 As B4XView = RowOf(dragIndex)
			Dim top As Int = row2.Top + (Y - mDownY)
			top = Max(0, Min(PreferredHeight - ROW_H, top))
			row2.Top = top
			Dim slot As Int = Max(0, Min(order.Size - 1, Round(top / (ROW_H + GAP))))
			If slot <> dragSlot Then
				dragSlot = slot
				Rearrange
			End If
		Case 1, 3
			If mDragging = False Then Return
			mDragging = False
			Dim fromSlot As Int = SlotOfItem(dragIndex)
			Dim finalSlot As Int = dragSlot
			order.RemoveAt(fromSlot)
			order.InsertAt(finalSlot, dragIndex)
			Rebuild
			If fromSlot <> finalSlot Then
				MUNative.Announce(mBase, titles.Get(dragIndex) & ", " & mPositionText & " " & (finalSlot + 1))
				MUKit.Raise2(mCallback, mEventName, "_ItemMoved", fromSlot, finalSlot)
			End If
	End Select
End Sub

Private Sub RowOf (Item As Int) As B4XView
	For Each r As B4XView In rowViews
		If r.Tag = Item Then Return r
	Next
	Return rowViews.Get(0)
End Sub

'Puts the other rows where they would be if the dragged one were dropped now.
Private Sub Rearrange
	Dim others As List
	others.Initialize
	For Each i As Int In order
		If i <> dragIndex Then others.Add(i)
	Next
	others.InsertAt(dragSlot, dragIndex)
	For slot = 0 To others.Size - 1
		Dim item As Int = others.Get(slot)
		If item <> dragIndex Then
			Dim r As B4XView = RowOf(item)
			r.SetLayoutAnimated(MUNative.Duration(120), 0, SlotTop(slot), r.Width, ROW_H)
		End If
	Next
End Sub

Public Sub ApplyTheme
	If mDragging = False Then Rebuild
End Sub

Public Sub setMoveButtons (Value As Boolean)
	mMoveButtons = Value
	Rebuild
End Sub

Public Sub getMoveButtons As Boolean
	Return mMoveButtons
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	If mBase.IsInitialized Then MUNative.SetContentDescription(mBase, Value)
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

'The words for a screen reader (translate them): "Move up", "Move down" and "Position".
Public Sub SetTexts (MoveUpText As String, MoveDownText As String, PositionText As String)
	mMoveUpText = MoveUpText
	mMoveDownText = MoveDownText
	mPositionText = PositionText
	Rebuild
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
