B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: ColumnWidth, DisplayName: Column width (dip), FieldType: Int, DefaultValue: 252
#DesignerProperty: Key: MoveMenu, DisplayName: Tap opens a "move to" list, FieldType: Boolean, DefaultValue: True
#Event: CardMoved (CardId As String, FromColumn As String)
#Event: CardClick (CardId As String)
#Event: HeightChanged (Height As Int)

'ModernUI kanban board (ReUI look): columns side by side that scroll sideways, with cards the user moves
'between them. Press a card for a moment and drag it: the card follows the finger, a line shows where it will
'land and the board scrolls when the finger reaches an edge. Dragging cannot be done with a screen reader, so a
'tap on a card opens a list "Move to ..." with the other columns (MoveMenu). The board is as tall as its tallest
'column (PreferredHeight): listen to HeightChanged to move what is below it.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private hsv As MUScrollBox
	Private columns As List
	Private cardViews As List
	Private pop As MUPopover
	Private mColWidth As Int = 252
	Private mMoveMenu As Boolean = True
	Private mDescription As String = "Board"
	Private mMoveToText As String = "Move to"
	Private mCardsWord As String = "cards"
	Private mHeight As Int
	Private mDisposed As Boolean
	'Dragging.
	Private mPressToken As Int
	Private mPressing, mDragging As Boolean
	Private pressId As String
	Private downX, downY As Float
	Private ghost, marker As B4XView
	Private dropCol, dropIndex As Int
	Private lastTapTime As Long
	Private Const COL_PAD As Int = 10dip
	Private Const GAP As Int = 12dip
	Private Const HEADER As Int = 40dip
	Private Const CARD_GAP As Int = 8dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	columns.Initialize
	cardViews.Initialize
	pop.Initialize(Me, "pop")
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
	If columns.IsInitialized = False Then
		columns.Initialize
		cardViews.Initialize
		pop.Initialize(Me, "pop")
	End If
	mColWidth = Props.GetDefault("ColumnWidth", mColWidth)
	mMoveMenu = Props.GetDefault("MoveMenu", mMoveMenu)
	mBase.Color = xui.Color_Transparent
	mHeight = mBase.Height
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	If mDragging = False Then Rebuild
End Sub

'---------------------------------------------------------------------- data

Public Sub AddColumn (Id As String, Title As String)
	Dim m As Map
	m.Initialize
	m.Put("id", Id)
	m.Put("title", Title)
	Dim cards As List
	cards.Initialize
	m.Put("cards", cards)
	columns.Add(m)
	Rebuild
End Sub

'Adds a card at the end of a column. Subtitle can be "".
Public Sub AddCard (ColumnId As String, CardId As String, Title As String, Subtitle As String)
	Dim col As Map = ColumnById(ColumnId)
	If col.IsInitialized = False Then
		Log("MUKanban: unknown column '" & ColumnId & "'.")
		Return
	End If
	Dim c As Map
	c.Initialize
	c.Put("id", CardId)
	c.Put("title", Title)
	c.Put("sub", Subtitle)
	Dim cards As List = col.Get("cards")
	cards.Add(c)
	Rebuild
End Sub

Public Sub ClearAll
	columns.Clear
	Rebuild
End Sub

Private Sub ColumnById (Id As String) As Map
	For Each m As Map In columns
		If m.Get("id") = Id Then Return m
	Next
	Dim none As Map
	Return none
End Sub

Private Sub ColumnIndex (Id As String) As Int
	For i = 0 To columns.Size - 1
		Dim m As Map = columns.Get(i)
		If m.Get("id") = Id Then Return i
	Next
	Return -1
End Sub

'Where a card is: Array(column index, position in the column), or Array(-1, -1).
Private Sub Locate (CardId As String) As Int()
	For i = 0 To columns.Size - 1
		Dim col As Map = columns.Get(i)
		Dim cards As List = col.Get("cards")
		For j = 0 To cards.Size - 1
			Dim c As Map = cards.Get(j)
			If c.Get("id") = CardId Then Return Array As Int(i, j)
		Next
	Next
	Return Array As Int(-1, -1)
End Sub

'The id of the column that holds a card, or "" when there is no such card.
Public Sub ColumnOf (CardId As String) As String
	Dim at() As Int = Locate(CardId)
	If at(0) < 0 Then Return ""
	Dim col As Map = columns.Get(at(0))
	Return col.Get("id")
End Sub

'The card ids of a column, in order.
Public Sub CardsOf (ColumnId As String) As List
	Dim result As List
	result.Initialize
	Dim col As Map = ColumnById(ColumnId)
	If col.IsInitialized Then
		Dim list As List = col.Get("cards")
		For Each c As Map In list
			result.Add(c.Get("id"))
		Next
	End If
	Return result
End Sub

'Moves a card by code (Index 0 is the top of the column, a big number is the end). CardMoved is not raised.
Public Sub MoveCard (CardId As String, ToColumnId As String, Index As Int)
	DoMove(CardId, ToColumnId, Index)
End Sub

'Position of a card in its column (0 is the top), or -1.
Public Sub IndexInColumn (CardId As String) As Int
	Dim at() As Int = Locate(CardId)
	Return at(1)
End Sub

Private Sub DoMove (CardId As String, ToColumnId As String, Index As Int)
	Dim at() As Int = Locate(CardId)
	Dim toIndex As Int = ColumnIndex(ToColumnId)
	If at(0) < 0 Or toIndex < 0 Then Return
	Dim fromCol As Map = columns.Get(at(0))
	Dim fromCards As List = fromCol.Get("cards")
	Dim card As Map = fromCards.Get(at(1))
	fromCards.RemoveAt(at(1))
	Dim toCol As Map = columns.Get(toIndex)
	Dim toCards As List = toCol.Get("cards")
	Dim position As Int = Max(0, Min(toCards.Size, Index))
	toCards.InsertAt(position, card)
	Rebuild
	MUNative.Announce(mBase, card.Get("title") & ", " & toCol.Get("title"))
End Sub

'---------------------------------------------------------------------- layout

Private Sub CardHeight (Card As Map) As Int
	If Card.Get("sub") = "" Then Return 48dip
	Return 68dip
End Sub

Private Sub ColumnHeight (Col As Map) As Int
	Dim h As Int = HEADER + COL_PAD
	Dim list As List = Col.Get("cards")
	For Each c As Map In list
		h = h + CardHeight(c) + CARD_GAP
	Next
	Return Max(h + COL_PAD - CARD_GAP, HEADER + 70dip)
End Sub

'Height in pixels of the tallest column.
Public Sub PreferredHeight As Int
	Dim h As Int = 120dip
	For Each col As Map In columns
		h = Max(h, ColumnHeight(col))
	Next
	Return h
End Sub

Private Sub ColWidthPx As Int
	Return mColWidth * 1dip
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	cardViews.Clear
	Dim n As Int = columns.Size
	If n = 0 Then Return
	Dim cw As Int = ColWidthPx
	'With one column, or when they all fit, the columns share the width.
	If n * cw + (n - 1) * GAP <= mBase.Width Then cw = (mBase.Width - (n - 1) * GAP) / n
	Dim total As Int = n * cw + (n - 1) * GAP
	Dim h As Int = PreferredHeight
	hsv.Initialize(Max(total, mBase.Width), True)
	mBase.AddView(hsv.View, 0, 0, mBase.Width, h)
	Dim panel As B4XView = hsv.Panel
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	For i = 0 To n - 1
		Dim col As Map = columns.Get(i)
		Dim cards As List = col.Get("cards")
		Dim x As Int = i * (cw + GAP)
		Dim colView As B4XView = xui.CreatePanel("")
		panel.AddView(colView, x, 0, cw, h)
		colView.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, MUTheme.CardRadius)
		MUNative.SetDecorative(colView)
		Dim title As B4XView = MUKit.MakeLabel(panel, col.Get("title"), 14, 600, fore, "LEFT", x + COL_PAD + 4dip, 0, cw - 2 * COL_PAD - 40dip, HEADER)
		MUNative.SetSingleLineEllipsis(title)
		MUNative.SetHeading(title, True)
		MUNative.SetContentDescription(title, col.Get("title") & ", " & cards.Size & " " & mCardsWord)
		Dim count As B4XView = MUKit.MakeLabel(panel, "" & cards.Size, 12, 500, muted, "RIGHT", x + cw - COL_PAD - 36dip, 0, 32dip, HEADER)
		MUNative.SetDecorative(count)
		Dim y As Int = HEADER + COL_PAD - 4dip
		For j = 0 To cards.Size - 1
			Dim c As Map = cards.Get(j)
			Dim ch As Int = CardHeight(c)
			Dim holder As B4XView = xui.CreatePanel("")
			panel.AddView(holder, x + COL_PAD, y, cw - 2 * COL_PAD, ch)
			Dim face As B4XView = xui.CreatePanel("")
			holder.AddView(face, 0, 0, cw - 2 * COL_PAD, ch)
			face.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.ControlRadius + 2dip)
			MUNative.SetDecorative(face)
			Dim ty As Int = (ch - 22dip) / 2
			If c.Get("sub") <> "" Then ty = 10dip
			Dim tl As B4XView = MUKit.MakeLabel(holder, c.Get("title"), 14, 500, fore, "LEFT", 12dip, ty, cw - 2 * COL_PAD - 24dip, 22dip)
			MUNative.SetSingleLineEllipsis(tl)
			MUNative.SetDecorative(tl)
			If c.Get("sub") <> "" Then
				Dim sl As B4XView = MUKit.MakeLabel(holder, c.Get("sub"), 12, 400, muted, "LEFT", 12dip, 34dip, cw - 2 * COL_PAD - 24dip, 20dip)
				MUNative.SetSingleLineEllipsis(sl)
				MUNative.SetDecorative(sl)
			End If
			Dim cv As B4XView = xui.CreatePanel("card")
			cv.Color = xui.Color_Transparent
			cv.Tag = c.Get("id")
			holder.AddView(cv, 0, 0, cw - 2 * COL_PAD, ch)
			MUNative.SetRipple(cv, MUTheme.WithAlpha(fore, 0.06), MUTheme.ControlRadius + 2dip, 0)
			Dim say As String = c.Get("title")
			If c.Get("sub") <> "" Then say = say & ", " & c.Get("sub")
			MUNative.SetContentDescription(cv, say & ", " & col.Get("title"))
			cardViews.Add(cv)
			y = y + ch + CARD_GAP
		Next
	Next
	Dim changed As Boolean = (h <> mHeight)
	mHeight = h
	If mBase.Height <> h Then mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, mBase.Width, h)
	MUNative.SetContentDescription(mBase, mDescription)
	If changed Then MUKit.Raise1(mCallback, mEventName, "_HeightChanged", h)
End Sub

'---------------------------------------------------------------------- touch

Private Sub card_Touch (Action As Int, X As Float, Y As Float)
	If mDisposed Then Return
	Dim v As B4XView = Sender
	Select Action
		Case 0
			mPressing = True
			mDragging = False
			pressId = v.Tag
			downX = X
			downY = Y
			mPressToken = mPressToken + 1
			StartLongPress(mPressToken, v)
		Case 2
			If mDragging Then
				MoveDrag(v, X, Y)
			Else If mPressing And (Abs(X - downX) > 12dip Or Abs(Y - downY) > 12dip) Then
				mPressing = False
				mPressToken = mPressToken + 1
			End If
		Case 1
			Dim wasDragging As Boolean = mDragging
			Dim wasPressing As Boolean = mPressing
			mPressing = False
			mPressToken = mPressToken + 1
			If wasDragging Then
				EndDrag
			Else If wasPressing Then
				lastTapTime = DateTime.Now
				Tap(pressId, v)
			End If
		Case 3
			mPressing = False
			mPressToken = mPressToken + 1
			If mDragging Then CancelDrag
	End Select
End Sub

'The screen reader activates a card with a click (there is no touch for it).
Private Sub card_Click
	If mDisposed Then Return
	If DateTime.Now - lastTapTime < 500 Then Return
	Dim v As B4XView = Sender
	Tap(v.Tag, v)
End Sub
#if B4J
Private Sub card_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then card_Click
End Sub
#end if

Private Sub Tap (CardId As String, View As B4XView)
	MUKit.Raise1(mCallback, mEventName, "_CardClick", CardId)
	If mMoveMenu And columns.Size > 1 Then ShowMoveMenu(CardId, View)
End Sub

Private Sub ShowMoveMenu (CardId As String, Anchor As B4XView)
	Dim at() As Int = Locate(CardId)
	If at(0) < 0 Then Return
	Dim others As List
	others.Initialize
	For i = 0 To columns.Size - 1
		If i <> at(0) Then others.Add(i)
	Next
	Dim rowH As Int = 44dip
	Dim card As B4XView = pop.Show(Anchor, 220dip, others.Size * rowH + 40dip)
	MUNative.SetPaneTitle(card, mMoveToText)
	MUKit.MakeLabel(card, mMoveToText, 12, 500, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), "LEFT", 14dip, 6dip, 190dip, 24dip)
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	For k = 0 To others.Size - 1
		Dim ci As Int = others.Get(k)
		Dim col As Map = columns.Get(ci)
		Dim row As B4XView = xui.CreatePanel("moveto")
		row.Color = xui.Color_Transparent
		row.Tag = CardId & "|" & col.Get("id")
		card.AddView(row, 4dip, 32dip + k * rowH, 212dip, rowH)
		Dim lbl As B4XView = MUKit.MakeLabel(row, col.Get("title"), 14, 400, fore, "LEFT", 10dip, 0, 190dip, rowH)
		MUNative.SetDecorative(lbl)
		MUNative.SetRipple2(row, MUTheme.WithAlpha(fore, 0.08), MUTheme.ControlRadius, 0, 2dip)
		MUNative.SetContentDescription(row, mMoveToText & " " & col.Get("title"))
	Next
End Sub

Private Sub moveto_Click
	Dim row As B4XView = Sender
	Dim tagText As String = row.Tag
	Dim bar As Int = tagText.LastIndexOf("|")
	Dim cardId As String = tagText.SubString2(0, bar)
	Dim toId As String = tagText.SubString(bar + 1)
	Dim fromId As String = ColumnOf(cardId)
	pop.Close
	DoMove(cardId, toId, 100000)
	NotifyMoved(cardId, fromId, toId)
End Sub
#if B4J
Private Sub moveto_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then moveto_Click
End Sub
#end if

Private Sub NotifyMoved (CardId As String, FromId As String, ToId As String)
	If mCallback = Null Then Return
	'The new column is not passed (an event cannot carry three arguments): read it with ColumnOf(CardId).
	If xui.SubExists(mCallback, mEventName & "_CardMoved", 2) Then
		CallSub3(mCallback, mEventName & "_CardMoved", CardId, FromId)
	End If
End Sub

Private Sub StartLongPress (Token As Int, V As B4XView)
	Sleep(380)
	If Token <> mPressToken Or mPressing = False Or mDisposed Then Return
	mDragging = True
	MUNative.SetDisallowIntercept(V, True)
	BeginDrag(V)
End Sub

'Position of a card inside the board (not scrolled).
Private Sub CardPosInBase (V As B4XView) As Int()
	Dim holder As B4XView = V.Parent
	Return Array As Int(holder.Left - hsv.ScrollPosition, holder.Top)
End Sub

Private Sub BeginDrag (V As B4XView)
	Dim pos() As Int = CardPosInBase(V)
	ghost = xui.CreatePanel("")
	Dim holderView As B4XView = V.Parent
	mBase.AddView(ghost, pos(0), pos(1), holderView.Width, holderView.Height)
	ghost.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 2dip, MUTheme.GetColor(MUTheme.RING), MUTheme.ControlRadius + 2dip)
	Dim at() As Int = Locate(pressId)
	Dim col As Map = columns.Get(at(0))
	Dim cards As List = col.Get("cards")
	Dim c As Map = cards.Get(at(1))
	Dim t As B4XView = MUKit.MakeLabel(ghost, c.Get("title"), 14, 600, MUTheme.GetColor(MUTheme.FOREGROUND), "LEFT", 12dip, 0, V.Width - 24dip, V.Height)
	MUNative.SetSingleLineEllipsis(t)
	MUNative.SetDecorative(ghost)
	ghost.SetAlphaAnimated(0, 0.96)
	Dim dimmed As B4XView = V.Parent
	dimmed.Alpha = 0.35
	marker = xui.CreatePanel("")
	hsv.Panel.AddView(marker, 0, 0, 1dip, 3dip)
	marker.SetColorAndBorder(MUTheme.GetColor(MUTheme.PRIMARY), 0, 0, 2dip)
	MUNative.SetDecorative(marker)
	dropCol = at(0)
	dropIndex = at(1)
	MUNative.Announce(mBase, c.Get("title"))
End Sub

Private Sub MoveDrag (V As B4XView, X As Float, Y As Float)
	If ghost.IsInitialized = False Then Return
	Dim pos() As Int = CardPosInBase(V)
	Dim fx As Float = pos(0) + X
	Dim fy As Float = pos(1) + Y
	ghost.Left = pos(0) + (X - downX)
	ghost.Top = pos(1) + (Y - downY)
	'The board scrolls when the finger is near a side.
	Dim edge As Int = 48dip
	If fx < edge Then
		hsv.ScrollPosition = Max(0, hsv.ScrollPosition - 14dip)
	Else If fx > mBase.Width - edge Then
		hsv.ScrollPosition = hsv.ScrollPosition + 14dip
	End If
	FindDrop(fx, fy)
End Sub

'Which column and which place in it is under the finger; shows the line.
Private Sub FindDrop (Fx As Float, Fy As Float)
	Dim cw As Int = ColumnPixelWidth
	Dim px As Float = Fx + hsv.ScrollPosition
	dropCol = Max(0, Min(columns.Size - 1, Floor(px / (cw + GAP))))
	Dim col As Map = columns.Get(dropCol)
	Dim cards As List = col.Get("cards")
	Dim y As Int = HEADER + COL_PAD - 4dip
	Dim idx As Int = 0
	Dim markY As Int = y
	For Each c As Map In cards
		If c.Get("id") <> pressId Then
			Dim h As Int = CardHeight(c)
			If Fy > y + h / 2 Then
				idx = idx + 1
				markY = y + h + CARD_GAP
			End If
			y = y + h + CARD_GAP
		End If
	Next
	dropIndex = idx
	marker.SetLayoutAnimated(0, dropCol * (cw + GAP) + COL_PAD, markY - CARD_GAP / 2 - 1dip, cw - 2 * COL_PAD, 3dip)
End Sub

Private Sub ColumnPixelWidth As Int
	Dim n As Int = columns.Size
	Dim cw As Int = ColWidthPx
	If n * cw + (n - 1) * GAP <= mBase.Width Then cw = (mBase.Width - (n - 1) * GAP) / n
	Return cw
End Sub

Private Sub EndDrag
	mDragging = False
	CleanGhost
	Dim fromId As String = ColumnOf(pressId)
	Dim toCol As Map = columns.Get(dropCol)
	Dim toId As String = toCol.Get("id")
	Dim at() As Int = Locate(pressId)
	Dim same As Boolean = (at(0) = dropCol And at(1) = dropIndex)
	If same Then
		Rebuild
		Return
	End If
	DoMove(pressId, toId, dropIndex)
	NotifyMoved(pressId, fromId, toId)
End Sub

Private Sub CancelDrag
	mDragging = False
	CleanGhost
	Rebuild
End Sub

Private Sub CleanGhost
	If ghost.IsInitialized Then ghost.RemoveViewFromParent
	If marker.IsInitialized Then marker.RemoveViewFromParent
End Sub

Public Sub ApplyTheme
	If mDragging = False Then Rebuild
End Sub

Private Sub pop_Closed
End Sub

'Call it from Activity_KeyPress: closes the "move to" list and returns True when the back button was used on it.
Public Sub HandleBack As Boolean
	Return pop.HandleBack
End Sub

Public Sub setColumnWidth (Value As Int)
	mColWidth = Max(120, Value)
	Rebuild
End Sub

Public Sub getColumnWidth As Int
	Return mColWidth
End Sub

Public Sub setMoveMenu (Value As Boolean)
	mMoveMenu = Value
End Sub

Public Sub getMoveMenu As Boolean
	Return mMoveMenu
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	If mBase.IsInitialized Then MUNative.SetContentDescription(mBase, Value)
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

'The words for a screen reader (translate them): "Move to" and "cards".
Public Sub SetTexts (MoveToText As String, CardsWord As String)
	mMoveToText = MoveToText
	mCardsWord = CardsWord
	Rebuild
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	pop.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
