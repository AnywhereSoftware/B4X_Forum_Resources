B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: ItemClick (Index As Int, Text As String)

'ModernUI menu (ReUI "dropdown menu"): a list of actions that opens next to a button.
'
'    Dim menu As MUMenu
'    menu.Initialize(Me, "menu")
'    menu.AddItem2("Edit", "pencil", False, True)
'    menu.AddItem("Duplicate")
'    menu.AddSeparator
'    menu.AddItem2("Delete", "trash", True, True)     'destructive: red
'    ...
'    Sub more_Click
'        menu.Show(moreButton.mBase)
'    End Sub
'    Sub menu_ItemClick (Index As Int, Text As String)   'Index counts the items, not the separators
'
'Tapping outside closes it; call HandleBack from Activity_KeyPress for the back button.
Sub Class_Globals
	Private xui As XUI
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private pop As MUPopover
	Private items As List
	Private mWidth As Int = 200dip
	Private Const ROW_HEIGHT As Int = 44dip
	Private Const SEPARATOR_HEIGHT As Int = 9dip
	Private Const PAD As Int = 4dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	items.Initialize
	pop.Initialize(Me, "pop")
	pop.Align = "end"
End Sub

Public Sub AddItem (Text As String)
	AddItem2(Text, "", False, True)
End Sub

'An item with an icon name (empty for none), a destructive look and an enabled flag.
Public Sub AddItem2 (Text As String, IconName As String, Destructive As Boolean, Enabled As Boolean)
	Dim m As Map
	m.Initialize
	m.Put("separator", False)
	m.Put("text", Text)
	m.Put("icon", IconName)
	m.Put("destructive", Destructive)
	m.Put("enabled", Enabled)
	items.Add(m)
End Sub

Public Sub AddSeparator
	Dim m As Map
	m.Initialize
	m.Put("separator", True)
	items.Add(m)
End Sub

Public Sub Clear
	items.Clear
End Sub

'Opens the menu next to Anchor (below it when it fits).
Public Sub Show (Anchor As B4XView)
	If items.Size = 0 Then Return
	Dim h As Int = 2 * PAD
	Dim anyIcon As Boolean = False
	For Each m As Map In items
		Dim isSeparator As Boolean = m.Get("separator")
		If isSeparator Then
			h = h + SEPARATOR_HEIGHT
		Else
			h = h + ROW_HEIGHT
			If m.Get("icon") <> "" Then anyIcon = True
		End If
	Next
	Dim card As B4XView = pop.Show(Anchor, mWidth, h)
	Dim y As Int = PAD
	Dim index As Int = 0
	For Each m As Map In items
		Dim isSeparator As Boolean = m.Get("separator")
		If isSeparator Then
			Dim line As B4XView = xui.CreatePanel("")
			card.AddView(line, 0, y + SEPARATOR_HEIGHT / 2, card.Width, 1dip)
			line.Color = MUTheme.GetColor(MUTheme.BORDER)
			MUNative.SetDecorative(line)
			y = y + SEPARATOR_HEIGHT
		Else
			AddRow(card, m, index, y, anyIcon)
			index = index + 1
			y = y + ROW_HEIGHT
		End If
	Next
	MUNative.SetPaneTitle(card, "Menu")
End Sub

Private Sub AddRow (Card As B4XView, Item As Map, Index As Int, Top As Int, AnyIcon As Boolean)
	Dim row As B4XView = xui.CreatePanel("row")
	row.Color = xui.Color_Transparent
	row.Tag = Index
	Card.AddView(row, PAD, Top, Card.Width - 2 * PAD, ROW_HEIGHT)
	Dim destructive As Boolean = Item.Get("destructive")
	Dim enabled As Boolean = Item.Get("enabled")
	Dim color As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	If destructive Then color = MUTheme.GetColor(MUTheme.DESTRUCTIVE_TEXT)
	Dim x As Int = 8dip
	Dim iconName As String = Item.Get("icon")
	If iconName <> "" Then
		Dim iv As ImageView
		iv.Initialize("")
		Dim iconView As B4XView = iv
		MUNative.SetDecorative(iconView)
		row.AddView(iconView, x, (ROW_HEIGHT - 16dip) / 2, 16dip, 16dip)
		Dim bmp As B4XBitmap = MUIcons.Render(iconName, 16dip, color, 2)
		If bmp.IsInitialized Then iconView.SetBitmap(bmp)
	End If
	If AnyIcon Then x = x + 16dip + 8dip
	Dim l As Label
	l.Initialize("")
	Dim textView As B4XView = l
	textView.Text = Item.Get("text")
	textView.Font = MUTheme.Font(14, 400)
	textView.TextColor = color
	textView.SetTextAlignment("CENTER", "LEFT")
	MUNative.SetSingleLineEllipsis(textView)
	MUNative.SetDecorative(textView)
	row.AddView(textView, x, 0, row.Width - x - 8dip, ROW_HEIGHT)
	MUNative.SetRipple(row, MUTheme.WithAlpha(color, 0.1), MUTheme.ControlRadius, 0)
	MUNative.SetContentDescription(row, Item.Get("text"))
	row.Enabled = enabled
	If enabled = False Then row.Alpha = 0.5
End Sub

Private Sub row_Click
	Dim row As B4XView = Sender
	Dim index As Int = row.Tag
	Dim text As String = ""
	Dim count As Int = 0
	For Each m As Map In items
		Dim isSeparator As Boolean = m.Get("separator")
		If isSeparator = False Then
			If count = index Then text = m.Get("text")
			count = count + 1
		End If
	Next
	pop.Close
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_ItemClick", 2) Then
		CallSub3(mCallback, mEventName & "_ItemClick", index, text)
	End If
End Sub
#if B4J
Private Sub row_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then row_Click
End Sub
#end if

Public Sub Close
	pop.Close
End Sub

Public Sub IsOpen As Boolean
	Return pop.IsOpen
End Sub

'Call it from Activity_KeyPress: closes the menu and returns True when the back button was used on it.
Public Sub HandleBack As Boolean
	Return pop.HandleBack
End Sub

'Width of the menu in pixels (use dip). Default 200dip.
Public Sub setWidth (Value As Int)
	mWidth = Max(120dip, Value)
End Sub

Public Sub getWidth As Int
	Return mWidth
End Sub

'start lines the left edge of the menu up with the button, end (default) the right edge.
Public Sub setAlign (Value As String)
	pop.Align = Value
End Sub

Public Sub getAlign As String
	Return pop.Align
End Sub

Public Sub Dispose
	pop.Dispose
End Sub
