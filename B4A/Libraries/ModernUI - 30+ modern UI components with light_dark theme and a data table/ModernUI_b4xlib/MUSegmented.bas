B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Mode, DisplayName: Mode, FieldType: String, DefaultValue: single, List: single|multiple
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: SelectionChanged (Index As Int, Selected As Boolean)

'ModernUI segmented control (toggle group, ReUI look): connected outlined buttons. In single mode exactly
'one item is selected (like radio buttons); in multiple mode every item toggles by itself (like bold /
'italic / underline). Items can have an icon, a text or both. Use SelectedIndex in single mode and
'IsSelected / SelectedIndices in multiple mode. The base view should be at least 44dip high.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private frame As B4XView
	Private texts, icons, selected, touches, labels, iconViews, dividers, descriptions As List
	Private mMode As String = "single"
	Private mEnabled As Boolean = True
	Private mDescription As String
	Private mDisposed As Boolean
	Private Const BAR_H As Int = 36dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	InitLists
End Sub

Private Sub InitLists
	texts.Initialize
	icons.Initialize
	selected.Initialize
	touches.Initialize
	labels.Initialize
	iconViews.Initialize
	dividers.Initialize
	descriptions.Initialize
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
	If texts.IsInitialized = False Then InitLists
	mMode = NormalizeMode(Props.GetDefault("Mode", mMode))
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

'Adds an item. Text can be "" for an icon-only item (then give it a description with Text of the icon, e.g.
'use AddItem2). Icon can be "" for a text-only item.
Public Sub AddItem (Text As String, Icon As String)
	AddItem2(Text, Icon, Text)
End Sub

'Like AddItem, with the words a screen reader says for the item (needed when Text is "").
Public Sub AddItem2 (Text As String, Icon As String, Description As String)
	texts.Add(Text)
	icons.Add(Icon)
	selected.Add(False)
	descriptions.Add(Description)
	If mMode = "single" And CountSelected = 0 Then selected.Set(selected.Size - 1, True)
	Rebuild
End Sub

Public Sub ClearItems
	texts.Clear
	icons.Clear
	selected.Clear
	descriptions.Clear
	Rebuild
End Sub

Public Sub getCount As Int
	Return texts.Size
End Sub

Private Sub CountSelected As Int
	Dim n As Int = 0
	For i = 0 To selected.Size - 1
		If selected.Get(i) Then n = n + 1
	Next
	Return n
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	touches.Clear
	labels.Clear
	iconViews.Clear
	dividers.Clear
	Dim n As Int = texts.Size
	If n = 0 Then Return
	Dim top As Int = (mBase.Height - BAR_H) / 2
	frame = xui.CreatePanel("")
	mBase.AddView(frame, 0, top, mBase.Width, BAR_H)
	Dim slot As Int = mBase.Width / n
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	For i = 0 To n - 1
		Dim isOn As Boolean = selected.Get(i)
		Dim x As Int = i * slot
		Dim w As Int = slot
		If i = n - 1 Then w = mBase.Width - x
		Dim cell As B4XView = xui.CreatePanel("")
		mBase.AddView(cell, x + 1dip, top + 1dip, w - 2dip, BAR_H - 2dip)
		Dim radius As Int = MUTheme.ControlRadius - 1dip
		If isOn Then cell.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, radius) Else cell.Color = xui.Color_Transparent
		MUNative.SetDecorative(cell)
		Dim color As Int = muted
		If isOn Then color = fore
		Dim text As String = texts.Get(i)
		Dim icon As String = icons.Get(i)
		Dim contentW As Int = 0
		Dim iconW As Int = 0
		If icon <> "" Then iconW = 16dip
		Dim lbl As B4XView
		If text <> "" Then
			Dim weight As Int = 500
			If isOn Then weight = 600
			lbl = MUKit.MakeLabel(mBase, text, 13, weight, color, "CENTER", x + 4dip, top, w - 8dip, BAR_H)
			MUNative.SetSingleLineEllipsis(lbl)
			MUNative.SetDecorative(lbl)
			contentW = MUNative.MeasureText(lbl)
		End If
		Dim gap As Int = 0
		If iconW > 0 And contentW > 0 Then gap = 6dip
		Dim total As Int = iconW + gap + contentW
		Dim startX As Int = x + (w - total) / 2
		If icon <> "" Then
			Dim iv As B4XView = MUKit.MakeIcon(mBase, icon, 16dip, color, 2, startX, top + (BAR_H - 16dip) / 2)
			iconViews.Add(iv)
		End If
		If text <> "" Then
			lbl.SetLayoutAnimated(0, startX + iconW + gap, top, Max(1dip, contentW + 2dip), BAR_H)
			lbl.SetTextAlignment("CENTER", "LEFT")
		End If
		If i > 0 Then
			Dim d As B4XView = xui.CreatePanel("")
			d.Color = MUTheme.GetColor(MUTheme.BORDER)
			mBase.AddView(d, x, top + 1dip, 1dip, BAR_H - 2dip)
			MUNative.SetDecorative(d)
		End If
		Dim t As B4XView = xui.CreatePanel("item")
		t.Color = xui.Color_Transparent
		t.Tag = i
		mBase.AddView(t, x, 0, w, mBase.Height)
		MUNative.SetRipple2(t, MUTheme.WithAlpha(fore, 0.08), radius, 0, Max(0, top))
		t.Enabled = mEnabled
		MUNative.SetContentDescription(t, descriptions.Get(i))
		MUNative.SetSelected(t, isOn)
		touches.Add(t)
	Next
	frame.SetColorAndBorder(xui.Color_Transparent, 1dip, MUTheme.GetColor(MUTheme.CONTROL), MUTheme.ControlRadius)
	MUNative.SetDecorative(frame)
	frame.BringToFront
	'The frame is only a border, so it must not sit over the touch areas.
	For Each t2 As B4XView In touches
		t2.BringToFront
	Next
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
End Sub

Private Sub item_Click
	If mDisposed Or mEnabled = False Then Return
	Dim t As B4XView = Sender
	Dim index As Int = t.Tag
	If mMode = "single" Then
		If selected.Get(index) Then Return
		For i = 0 To selected.Size - 1
			selected.Set(i, i = index)
		Next
	Else
		selected.Set(index, Not(selected.Get(index)))
	End If
	Rebuild
	MUKit.Raise2(mCallback, mEventName, "_SelectionChanged", index, selected.Get(index))
End Sub
#if B4J
Private Sub item_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then item_Click
End Sub
#end if

Public Sub ApplyTheme
	Rebuild
End Sub

Private Sub NormalizeMode (Value As String) As String
	Dim v As String = Value.ToLowerCase
	If v = "single" Or v = "multiple" Then Return v
	Log("MUSegmented: unknown Mode '" & Value & "', using single.")
	Return "single"
End Sub

Public Sub setMode (Value As String)
	mMode = NormalizeMode(Value)
	If mMode = "single" Then
		Dim first As Int = -1
		For i = 0 To selected.Size - 1
			If selected.Get(i) And first < 0 Then first = i
			selected.Set(i, False)
		Next
		If first < 0 And selected.Size > 0 Then first = 0
		If first >= 0 Then selected.Set(first, True)
	End If
	Rebuild
End Sub

Public Sub getMode As String
	Return mMode
End Sub

'Single mode: the selected item, or -1 when there are no items. Setting it does not raise SelectionChanged.
Public Sub setSelectedIndex (Value As Int)
	If Value < 0 Or Value >= selected.Size Then Return
	If mMode = "single" Then
		For i = 0 To selected.Size - 1
			selected.Set(i, i = Value)
		Next
	Else
		selected.Set(Value, True)
	End If
	Rebuild
End Sub

Public Sub getSelectedIndex As Int
	For i = 0 To selected.Size - 1
		If selected.Get(i) Then Return i
	Next
	Return -1
End Sub

Public Sub IsSelected (Index As Int) As Boolean
	If Index < 0 Or Index >= selected.Size Then Return False
	Return selected.Get(Index)
End Sub

Public Sub SetSelected (Index As Int, Value As Boolean)
	If Index < 0 Or Index >= selected.Size Then Return
	If mMode = "single" Then
		If Value Then setSelectedIndex(Index)
		Return
	End If
	selected.Set(Index, Value)
	Rebuild
End Sub

'The selected items, in order.
Public Sub SelectedIndices As List
	Dim result As List
	result.Initialize
	For i = 0 To selected.Size - 1
		If selected.Get(i) Then result.Add(i)
	Next
	Return result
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
	If mBase.IsInitialized Then MUNative.SetContentDescription(mBase, Value)
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
