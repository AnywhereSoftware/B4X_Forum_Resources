B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: Toggle (Index As Int)

'Internal legend of the ModernUI charts (not a public component): a centered, wrapping row of colored dots and
'names. Every item is a toggle (44 dip tall) that tells a screen reader whether the series is on or off, and
'raises EventName_Toggle with its index.
Sub Class_Globals
	Private xui As XUI
	Private mCallback As Object
	Private mEvent As String
	Private layer As B4XView
	Private dots, labels, items As List
	Private Const ROW_HEIGHT As Int = 44dip
	Private mNames As List
	Private mHeight As Int
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
	dots.Initialize
	labels.Initialize
	items.Initialize
End Sub

Public Sub getHeight As Int
	Return mHeight
End Sub

'Builds the legend at the bottom of Parent (a panel of Width by Height). Measure gives the width of the names.
'Returns its height, 0 when there is nothing to show (fewer than two items).
Public Sub Build (Parent As B4XView, Width As Int, Height As Int, Names As List, Measure As MUCanvas) As Int
	Remove
	mNames = Names
	mHeight = 0
	If Names.Size < 2 Then Return 0
	Dim fontSize As Float = MUChartKit.Sp(12)
	Dim widths As List
	widths.Initialize
	For Each nm As String In Names
		widths.Add(Measure.TextWidth(nm, fontSize, 400) + MUChartKit.Dp(8 + 6 + 20))
	Next
	Dim rows As List
	rows.Initialize
	Dim current As List
	current.Initialize
	Dim used As Float = 0
	For i = 0 To Names.Size - 1
		Dim wi As Float = widths.Get(i)
		If current.Size > 0 And used + wi > Width Then
			rows.Add(current)
			current.Initialize
			used = 0
		End If
		current.Add(i)
		used = used + wi
	Next
	rows.Add(current)
	mHeight = rows.Size * ROW_HEIGHT
	layer = xui.CreatePanel("")
	layer.Color = xui.Color_Transparent
	Parent.AddView(layer, 0, Height - mHeight, Width, mHeight)
	Dim dotSize As Int = 8dip
	For r = 0 To rows.Size - 1
		Dim members As List = rows.Get(r)
		Dim total As Float = 0
		For Each ia As Int In members
			Dim wa As Float = widths.Get(ia)
			total = total + wa
		Next
		Dim x As Float = (Width - total) / 2
		For Each ib As Int In members
			Dim wb As Float = widths.Get(ib)
			Dim item As B4XView = xui.CreatePanel("legend")
			item.Color = xui.Color_Transparent
			item.Tag = ib
			layer.AddView(item, x, r * ROW_HEIGHT, wb, ROW_HEIGHT)
			Dim dot As B4XView = xui.CreatePanel("")
			item.AddView(dot, 10dip, (ROW_HEIGHT - dotSize) / 2, dotSize, dotSize)
			Dim l As Label
			l.Initialize("")
			Dim lbl As B4XView = l
			lbl.Font = MUTheme.Font(12, 400)
			lbl.SetTextAlignment("CENTER", "LEFT")
			lbl.Text = Names.Get(ib)
			item.AddView(lbl, 10dip + dotSize + 6dip, 0, wb - 10dip - dotSize - 6dip, ROW_HEIGHT)
			dots.Add(dot)
			labels.Add(lbl)
			items.Add(item)
			MUNative.SetDecorative(dot)
			MUNative.SetDecorative(lbl)
			x = x + wb
		Next
	Next
	Return mHeight
End Sub

'Tints is a list of Ints and Shown a list of Booleans, one per item. A hidden item is drawn as a ring.
Public Sub Restyle (Tints As List, Shown As List)
	Dim text As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	For i = 0 To Min(items.Size, Tints.Size) - 1
		Dim dot As B4XView = dots.Get(i)
		Dim lbl As B4XView = labels.Get(i)
		Dim item As B4XView = items.Get(i)
		Dim c As Int = Tints.Get(i)
		Dim isOn As Boolean = Shown.Get(i)
		If isOn Then
			dot.SetColorAndBorder(c, 0, 0, 4dip)
			lbl.TextColor = text
		Else
			dot.SetColorAndBorder(xui.Color_Transparent, 2dip, c, 4dip)
			lbl.TextColor = muted
		End If
		Dim state As String = MUTheme.GetOffText
		If isOn Then state = MUTheme.GetOnText
		MUNative.SetContentDescription(item, mNames.Get(i) & ", " & state)
		MUNative.SetRipple(item, MUTheme.WithAlpha(text, 0.08), MUTheme.ControlRadius, 0)
	Next
End Sub

Public Sub Remove
	If layer.IsInitialized Then layer.RemoveViewFromParent
	dots.Clear
	labels.Clear
	items.Clear
End Sub

Private Sub legend_Click
	Dim item As B4XView = Sender
	Dim idx As Int = item.Tag
	If MUNative.HasSub(mCallback, mEvent & "_Toggle", 1) Then CallSub2(mCallback, mEvent & "_Toggle", idx)
End Sub
#if B4J
Private Sub legend_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then legend_Click
End Sub
#end if
