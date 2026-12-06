B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Items, DisplayName: Items (icon:Label separated by |), FieldType: String, DefaultValue: home:Home|search:Search|user:Profile
#DesignerProperty: Key: SelectedIndex, DisplayName: Selected index, FieldType: Int, DefaultValue: 0
#Event: SelectionChanged (Index As Int)

'ModernUI bottom navigation: three to five destinations at the bottom of the screen, each with an icon
'and a short label; the selected one is highlighted. Height 64dip. Items are written "icon:Label" and
'separated by |, for example "home:Home|search:Search|bell:Alerts|user:Profile". Change the screen
'in SelectionChanged. SetBadge shows a count on an item (0 hides it).
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private line, indicator As B4XView
	Private touches, icons, labels, badges, iconNames, texts, counts As List
	Private mSelected As Int
	Private mDisposed As Boolean
	Private Const ICON_SIZE As Int = 24dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	InitLists
End Sub

Private Sub InitLists
	If touches.IsInitialized Then Return
	touches.Initialize
	icons.Initialize
	labels.Initialize
	badges.Initialize
	iconNames.Initialize
	texts.Initialize
	counts.Initialize
End Sub

Public Sub AddToParent (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim b As B4XView = xui.CreatePanel("")
	Parent.AddView(b, Left, Top, Width, Height)
	Dim props As Map
	props.Initialize
	DesignerCreateView(b, Null, props)
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	InitLists
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	mSelected = Props.GetDefault("SelectedIndex", 0)
	mBase.Color = xui.Color_Transparent
	line = xui.CreatePanel("")
	indicator = xui.CreatePanel("")
	mBase.AddView(line, 0, 0, 1dip, 1dip)
	mBase.AddView(indicator, 0, 0, 1dip, 1dip)
	If iconNames.Size = 0 Then FillItems(Props.GetDefault("Items", "home:Home|search:Search|user:Profile"))
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height, 0)
End Sub

Private Sub FillItems (Text As String)
	iconNames.Clear
	texts.Clear
	counts.Clear
	For Each part As String In Regex.Split("\|", Text)
		Dim pieces() As String = Regex.Split(":", part)
		If pieces.Length >= 2 Then
			iconNames.Add(pieces(0).Trim)
			texts.Add(pieces(1).Trim)
			counts.Add(0)
		End If
	Next
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Then Return
	For Each group As List In Array As List(touches, icons, labels, badges)
		For Each v As B4XView In group
			v.RemoveViewFromParent
		Next
		group.Clear
	Next
	mSelected = Max(0, Min(mSelected, iconNames.Size - 1))
	For i = 0 To iconNames.Size - 1
		Dim iv As ImageView
		iv.Initialize("")
		Dim icon As B4XView = iv
		MUNative.SetDecorative(icon)
		Dim l As Label
		l.Initialize("")
		Dim lv As B4XView = l
		lv.SetTextAlignment("CENTER", "CENTER")
		MUNative.SetSingleLineEllipsis(lv)
		MUNative.SetDecorative(lv)
		Dim b As Label
		b.Initialize("")
		Dim bv As B4XView = b
		bv.SetTextAlignment("CENTER", "CENTER")
		MUNative.SetDecorative(bv)
		Dim touch As B4XView = xui.CreatePanel("item")
		touch.Color = xui.Color_Transparent
		touch.Tag = i
		mBase.AddView(icon, 0, 0, ICON_SIZE, ICON_SIZE)
		mBase.AddView(lv, 0, 0, 1dip, 1dip)
		mBase.AddView(bv, 0, 0, 1dip, 1dip)
		mBase.AddView(touch, 0, 0, 1dip, 1dip)
		icons.Add(icon)
		labels.Add(lv)
		badges.Add(bv)
		touches.Add(touch)
	Next
	Layout(mBase.Width, mBase.Height, 0)
	ApplyTheme
End Sub

Private Sub Layout (Width As Double, Height As Double, Duration As Int)
	If line.IsInitialized = False Or touches.Size = 0 Then Return
	Dim n As Int = touches.Size
	Dim slot As Int = Width / n
	line.SetLayoutAnimated(0, 0, 0, Width, 1dip)
	Dim top As Int = 8dip
	For i = 0 To n - 1
		Dim x As Int = i * slot
		Dim icon As B4XView = icons.Get(i)
		Dim lv As B4XView = labels.Get(i)
		Dim bv As B4XView = badges.Get(i)
		Dim touch As B4XView = touches.Get(i)
		icon.SetLayoutAnimated(0, x + (slot - ICON_SIZE) / 2, top + 2dip, ICON_SIZE, ICON_SIZE)
		lv.SetLayoutAnimated(0, x + 2dip, top + 2dip + ICON_SIZE + 4dip, slot - 4dip, 16dip)
		Dim badgeWidth As Int = Max(18dip, MUNative.MeasureText(bv) + 10dip)
		bv.SetLayoutAnimated(0, x + (slot + ICON_SIZE) / 2 - 8dip, top - 4dip, badgeWidth, 18dip)
		touch.SetLayoutAnimated(0, x, 0, slot, Height)
	Next
	'The selected item sits on a soft pill behind its icon.
	indicator.SetLayoutAnimated(Duration, mSelected * slot + (slot - 56dip) / 2, top - 2dip, 56dip, 32dip)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Or touches.Size = 0 Then Return
	mBase.Color = MUTheme.GetColor(MUTheme.BACKGROUND)
	line.Color = MUTheme.GetColor(MUTheme.BORDER)
	indicator.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, 16dip)
	For i = 0 To touches.Size - 1
		Dim selected As Boolean = i = mSelected
		Dim color As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
		If selected Then color = MUTheme.GetColor(MUTheme.FOREGROUND)
		Dim icon As B4XView = icons.Get(i)
		Dim bmp As B4XBitmap = MUIcons.Render(iconNames.Get(i), ICON_SIZE, color, 2)
		If bmp.IsInitialized Then icon.SetBitmap(bmp)
		Dim lv As B4XView = labels.Get(i)
		lv.Text = texts.Get(i)
		lv.TextColor = color
		If selected Then lv.Font = MUTheme.Font(12, 600) Else lv.Font = MUTheme.Font(12, 500)
		Dim count As Int = counts.Get(i)
		Dim bv As B4XView = badges.Get(i)
		bv.Visible = count > 0
		If count > 0 Then
			bv.Text = IIf(count > 99, "99+", count)
			bv.Font = MUTheme.Font(12, 600)
			bv.TextColor = MUTheme.GetColor(MUTheme.PRIMARY_FOREGROUND)
			bv.SetColorAndBorder(MUTheme.GetColor(MUTheme.DESTRUCTIVE), 0, 0, 9dip)
		End If
		Dim touch As B4XView = touches.Get(i)
		MUNative.SetRipple(touch, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.06), 0, 0)
		Dim description As String = texts.Get(i)
		If count > 0 Then description = description & ", " & count
		MUNative.SetContentDescription(touch, description)
		MUNative.SetSelected(touch, selected)
	Next
	Layout(mBase.Width, mBase.Height, 0)
End Sub

Private Sub item_Click
	If mDisposed Then Return
	Dim touch As B4XView = Sender
	Dim index As Int = touch.Tag
	If index = mSelected Then Return
	mSelected = index
	Layout(mBase.Width, mBase.Height, MUNative.Duration(200))
	ApplyTheme
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_SelectionChanged", 1) Then
		CallSub2(mCallback, mEventName & "_SelectionChanged", index)
	End If
End Sub
#if B4J
Private Sub item_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then item_Click
End Sub
#end if

'The destinations as "icon:Label" separated by |.
Public Sub setItems (Value As String)
	FillItems(Value)
	Rebuild
End Sub

Public Sub getItems As String
	Dim sb As StringBuilder
	sb.Initialize
	For i = 0 To iconNames.Size - 1
		If i > 0 Then sb.Append("|")
		sb.Append(iconNames.Get(i)).Append(":").Append(texts.Get(i))
	Next
	Return sb.ToString
End Sub

Public Sub getCount As Int
	Return iconNames.Size
End Sub

'Changing it by code does not raise SelectionChanged.
Public Sub setSelectedIndex (Value As Int)
	mSelected = Max(0, Min(Value, iconNames.Size - 1))
	If mBase.IsInitialized Then
		Layout(mBase.Width, mBase.Height, MUNative.Duration(200))
		ApplyTheme
	End If
End Sub

Public Sub getSelectedIndex As Int
	Return mSelected
End Sub

'Shows a count on an item (0 hides it). TalkBack adds the number to the name.
Public Sub SetBadge (Index As Int, Count As Int)
	If Index < 0 Or Index >= counts.Size Then Return
	counts.Set(Index, Max(0, Count))
	ApplyTheme
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
