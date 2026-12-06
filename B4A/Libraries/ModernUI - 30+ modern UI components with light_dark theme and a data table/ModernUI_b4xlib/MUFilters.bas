B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: FiltersChanged
#Event: HeightChanged (Height As Int)

'ModernUI filters (ReUI look): a row of removable filter chips ("Status: Active") and a button that adds a
'new one. Define what can be filtered with AddField (a key, a label and the values to choose from). The user
'taps "Filter" to pick a field and then a value; tapping a chip changes its value and its cross removes
'it. Read Filters (a Map of key to value) when FiltersChanged is raised. The view grows with the rows of
'chips: listen to HeightChanged or read PreferredHeight to move what is below it.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private fields As List
	Private active As List
	Private pop As MUPopover
	Private mAddText As String = "Filter"
	Private mRemoveText As String = "Remove filter"
	Private mDescription As String = "Filters"
	Private mHeight As Int
	Private mDisposed As Boolean
	Private Const CHIP_H As Int = 32dip
	Private Const ROW_GAP As Int = 8dip
	Private Const ROW_H As Int = 44dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	InitLists
	pop.Initialize(Me, "pop")
End Sub

Private Sub InitLists
	fields.Initialize
	active.Initialize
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
	If fields.IsInitialized = False Then
		InitLists
		pop.Initialize(Me, "pop")
	End If
	mBase.Color = xui.Color_Transparent
	mHeight = mBase.Height
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

'Defines something that can be filtered. Options are the values to choose from (strings).
Public Sub AddField (Key As String, Label As String, Options As List)
	Dim m As Map
	m.Initialize
	m.Put("key", Key)
	m.Put("label", Label)
	Dim copy As List
	copy.Initialize
	For Each o As String In Options
		copy.Add(o)
	Next
	m.Put("options", copy)
	fields.Add(m)
	Rebuild
End Sub

Private Sub FieldOf (Key As String) As Map
	For Each m As Map In fields
		If m.Get("key") = Key Then Return m
	Next
	Dim none As Map
	Return none
End Sub

Private Sub ActiveIndex (Key As String) As Int
	For i = 0 To active.Size - 1
		Dim m As Map = active.Get(i)
		If m.Get("key") = Key Then Return i
	Next
	Return -1
End Sub

'The active filters as a Map of key to value.
Public Sub getFilters As Map
	Dim result As Map
	result.Initialize
	For Each m As Map In active
		result.Put(m.Get("key"), m.Get("value"))
	Next
	Return result
End Sub

'Sets or changes a filter by code. FiltersChanged is not raised.
Public Sub SetFilter (Key As String, Value As String)
	If FieldOf(Key).IsInitialized = False Then Return
	Dim index As Int = ActiveIndex(Key)
	If index >= 0 Then
		Dim m As Map = active.Get(index)
		m.Put("value", Value)
	Else
		Dim n As Map
		n.Initialize
		n.Put("key", Key)
		n.Put("value", Value)
		active.Add(n)
	End If
	Rebuild
End Sub

Public Sub ClearFilters
	active.Clear
	Rebuild
End Sub

Public Sub getCount As Int
	Return active.Size
End Sub

'Height in pixels the view needs now.
Public Sub PreferredHeight As Int
	Return mHeight
End Sub

Private Sub Measure (Text As String, Weight As Int) As Int
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Font = MUTheme.Font(13, Weight)
	x.Text = Text
	Return MUNative.MeasureText(x) + 2dip
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	Dim w As Int = mBase.Width
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim x As Int = 0
	Dim y As Int = 0
	For i = 0 To active.Size - 1
		Dim a As Map = active.Get(i)
		Dim field As Map = FieldOf(a.Get("key"))
		Dim labelText As String = field.Get("label") & ":"
		Dim valueText As String = a.Get("value")
		Dim lw As Int = Measure(labelText, 400)
		Dim vw As Int = Measure(valueText, 600)
		Dim cw As Int = Min(w, 12dip + lw + 6dip + vw + 8dip + 28dip)
		If x + cw > w And x > 0 Then
			x = 0
			y = y + CHIP_H + ROW_GAP
		End If
		Dim chip As B4XView = xui.CreatePanel("")
		mBase.AddView(chip, x, y, cw, CHIP_H)
		chip.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 1dip, MUTheme.GetColor(MUTheme.CONTROL), CHIP_H / 2)
		MUNative.SetDecorative(chip)
		Dim l1 As B4XView = MUKit.MakeLabel(mBase, labelText, 13, 400, muted, "LEFT", x + 12dip, y, lw, CHIP_H)
		MUNative.SetDecorative(l1)
		Dim l2 As B4XView = MUKit.MakeLabel(mBase, valueText, 13, 600, fore, "LEFT", x + 12dip + lw + 6dip, y, Max(1dip, cw - 12dip - lw - 6dip - 36dip), CHIP_H)
		MUNative.SetSingleLineEllipsis(l2)
		MUNative.SetDecorative(l2)
		MUKit.MakeIcon(mBase, "x", 12dip, muted, 2.4, x + cw - 24dip, y + (CHIP_H - 12dip) / 2)
		Dim edit As B4XView = xui.CreatePanel("edit")
		edit.Color = xui.Color_Transparent
		edit.Tag = a.Get("key")
		mBase.AddView(edit, x, y - 6dip, cw - 32dip, CHIP_H + 12dip)
		MUNative.SetRipple2(edit, MUTheme.WithAlpha(fore, 0.08), CHIP_H / 2, 0, 6dip)
		MUNative.SetContentDescription(edit, field.Get("label") & ": " & valueText)
		Dim rm As B4XView = xui.CreatePanel("remove")
		rm.Color = xui.Color_Transparent
		rm.Tag = a.Get("key")
		mBase.AddView(rm, x + cw - 40dip, y - 6dip, 40dip, CHIP_H + 12dip)
		MUNative.SetRipple2(rm, MUTheme.WithAlpha(fore, 0.12), CHIP_H / 2, 4dip, 6dip)
		MUNative.SetContentDescription(rm, mRemoveText & " " & field.Get("label"))
		x = x + cw + 8dip
	Next
	'The add button, only while some field is still unused.
	If AvailableFields.Size > 0 Then
		Dim aw As Int = 12dip + 16dip + 6dip + Measure(mAddText, 500) + 14dip
		If x + aw > w And x > 0 Then
			x = 0
			y = y + CHIP_H + ROW_GAP
		End If
		Dim add As B4XView = xui.CreatePanel("add")
		add.Color = xui.Color_Transparent
		mBase.AddView(add, x, y - 6dip, aw, CHIP_H + 12dip)
		Dim body As B4XView = xui.CreatePanel("")
		mBase.AddView(body, x, y, aw, CHIP_H)
		body.SetColorAndBorder(xui.Color_Transparent, 1dip, MUTheme.GetColor(MUTheme.CONTROL), CHIP_H / 2)
		MUNative.SetDecorative(body)
		MUKit.MakeIcon(mBase, "plus", 16dip, fore, 2, x + 10dip, y + (CHIP_H - 16dip) / 2)
		Dim al As B4XView = MUKit.MakeLabel(mBase, mAddText, 13, 500, fore, "LEFT", x + 32dip, y, aw - 36dip, CHIP_H)
		MUNative.SetDecorative(al)
		add.BringToFront
		MUNative.SetRipple2(add, MUTheme.WithAlpha(fore, 0.08), CHIP_H / 2, 0, 6dip)
		MUNative.SetContentDescription(add, mAddText)
	End If
	Dim h As Int = Max(CHIP_H, y + CHIP_H)
	Dim changed As Boolean = (h <> mHeight)
	mHeight = h
	If changed Then mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, w, h)
	MUNative.SetContentDescription(mBase, mDescription)
	If changed Then MUKit.Raise1(mCallback, mEventName, "_HeightChanged", h)
End Sub

'The fields that do not have a filter yet.
Private Sub AvailableFields As List
	Dim result As List
	result.Initialize
	For Each m As Map In fields
		If ActiveIndex(m.Get("key")) < 0 Then result.Add(m)
	Next
	Return result
End Sub

Private Sub add_Click
	If mDisposed Then Return
	Dim anchor As B4XView = Sender
	Dim list As List = AvailableFields
	If list.Size = 0 Then Return
	Dim card As B4XView = pop.Show(anchor, 220dip, list.Size * ROW_H + 8dip)
	MUNative.SetPaneTitle(card, mAddText)
	For i = 0 To list.Size - 1
		Dim m As Map = list.Get(i)
		AddRow(card, i, m.Get("label"), m.Get("key"), "pick", False)
	Next
End Sub
#if B4J
Private Sub add_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then add_Click
End Sub
#end if

Private Sub edit_Click
	If mDisposed Then Return
	Dim anchor As B4XView = Sender
	ShowValues(anchor, anchor.Tag)
End Sub
#if B4J
Private Sub edit_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then edit_Click
End Sub
#end if

Private Sub ShowValues (Anchor As B4XView, Key As String)
	Dim field As Map = FieldOf(Key)
	If field.IsInitialized = False Then Return
	Dim options As List = field.Get("options")
	Dim current As String = ""
	Dim index As Int = ActiveIndex(Key)
	If index >= 0 Then
		Dim a As Map = active.Get(index)
		current = a.Get("value")
	End If
	Dim rows As Int = Min(options.Size, 7)
	Dim h As Int = rows * ROW_H + 8dip
	Dim card As B4XView = pop.Show(Anchor, 220dip, h)
	MUNative.SetPaneTitle(card, field.Get("label"))
	Dim target As B4XView = card
	If options.Size > 7 Then
		Dim sv As MUScrollBox
		sv.Initialize(options.Size * ROW_H + 8dip, False)
		card.AddView(sv.View, 0, 0, 220dip, h)
		target = sv.Panel
	End If
	For i = 0 To options.Size - 1
		Dim text As String = options.Get(i)
		AddRow(target, i, text, Key & "|" & text, "value", text = current)
	Next
End Sub

Private Sub AddRow (Parent As B4XView, Index As Int, Text As String, Tag2 As String, EventName As String, Checked As Boolean)
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim row As B4XView = xui.CreatePanel(EventName)
	row.Color = xui.Color_Transparent
	row.Tag = Tag2
	Parent.AddView(row, 4dip, 4dip + Index * ROW_H, 212dip, ROW_H)
	Dim lbl As B4XView = MUKit.MakeLabel(row, Text, 14, 400, fore, "LEFT", 10dip, 0, 170dip, ROW_H)
	MUNative.SetSingleLineEllipsis(lbl)
	MUNative.SetDecorative(lbl)
	If Checked Then MUKit.MakeIcon(row, "check", 16dip, fore, 2.4, 212dip - 28dip, (ROW_H - 16dip) / 2)
	MUNative.SetRipple2(row, MUTheme.WithAlpha(fore, 0.08), MUTheme.ControlRadius, 0, 2dip)
	MUNative.SetContentDescription(row, Text)
	MUNative.SetSelected(row, Checked)
End Sub

'A field was chosen to add: show its values.
Private Sub pick_Click
	Dim row As B4XView = Sender
	Dim key As String = row.Tag
	Dim anchorBase As B4XView = mBase
	ShowValues(anchorBase, key)
End Sub
#if B4J
Private Sub pick_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then pick_Click
End Sub
#end if

Private Sub value_Click
	Dim row As B4XView = Sender
	Dim parts() As String = Regex.Split("\|", row.Tag)
	Dim key As String = parts(0)
	Dim value As String = row.Tag.As(String).SubString(key.Length + 1)
	pop.Close
	SetFilter(key, value)
	MUKit.Raise0(mCallback, mEventName, "_FiltersChanged")
End Sub
#if B4J
Private Sub value_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then value_Click
End Sub
#end if

Private Sub remove_Click
	If mDisposed Then Return
	Dim v As B4XView = Sender
	Dim key As String = v.Tag
	Dim index As Int = ActiveIndex(key)
	If index < 0 Then Return
	active.RemoveAt(index)
	Rebuild
	MUKit.Raise0(mCallback, mEventName, "_FiltersChanged")
End Sub
#if B4J
Private Sub remove_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then remove_Click
End Sub
#end if

Private Sub pop_Closed
End Sub

'Call it from Activity_KeyPress: closes the list and returns True when the back button was used on it.
Public Sub HandleBack As Boolean
	Return pop.HandleBack
End Sub

Public Sub ApplyTheme
	Rebuild
End Sub

'The words of the control (translate them): the add button and what a screen reader says for a chip's cross.
Public Sub SetTexts (AddText As String, RemoveText As String)
	mAddText = AddText
	mRemoveText = RemoveText
	Rebuild
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	If mBase.IsInitialized Then MUNative.SetContentDescription(mBase, Value)
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	pop.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
