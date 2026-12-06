B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: ItemClick (Index As Int)

'ModernUI breadcrumb (ReUI look): the path to the current page ("Home / Projects / Alpha"). Every item but the
'last one is a link that raises ItemClick; the last one is the current page, in bold. A trail longer than
'the width scrolls sideways and starts at the end, so the current page is always visible.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private hsv As MUScrollBox
	Private items As List
	Private mDescription As String = "Breadcrumb"
	Private mDisposed As Boolean
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	items.Initialize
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
	If items.IsInitialized = False Then items.Initialize
	mBase.Color = xui.Color_Transparent
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

Public Sub AddItem (Text As String)
	items.Add(Text)
	Rebuild
End Sub

Public Sub SetItems (Values As List)
	items.Clear
	For Each s As String In Values
		items.Add(s)
	Next
	Rebuild
End Sub

Public Sub ClearItems
	items.Clear
	Rebuild
End Sub

Public Sub getCount As Int
	Return items.Size
End Sub

Private Sub Measure (Text As String, Weight As Int) As Int
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Font = MUTheme.Font(14, Weight)
	x.Text = Text
	Return MUNative.MeasureText(x) + 2dip
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	Dim n As Int = items.Size
	If n = 0 Then Return
	Dim total As Int = 0
	Dim widths As List
	widths.Initialize
	For i = 0 To n - 1
		Dim weight As Int = 500
		If i = n - 1 Then weight = 600
		Dim w As Int = Measure(items.Get(i), weight) + 16dip
		widths.Add(w)
		total = total + w
		If i < n - 1 Then total = total + 20dip
	Next
	hsv.Initialize(Max(total, mBase.Width), True)
	mBase.AddView(hsv.View, 0, 0, mBase.Width, mBase.Height)
	Dim panel As B4XView = hsv.Panel
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim x As Int = 0
	Dim summary As StringBuilder
	summary.Initialize
	For i = 0 To n - 1
		Dim isLast As Boolean = (i = n - 1)
		Dim w2 As Int = widths.Get(i)
		Dim color As Int = muted
		Dim weight2 As Int = 500
		If isLast Then
			color = fore
			weight2 = 600
		End If
		Dim lbl As B4XView = MUKit.MakeLabel(panel, items.Get(i), 14, weight2, color, "CENTER", x + 8dip, 0, w2 - 16dip, mBase.Height)
		MUNative.SetDecorative(lbl)
		Dim t As B4XView = xui.CreatePanel("crumb")
		t.Color = xui.Color_Transparent
		t.Tag = i
		panel.AddView(t, x, 0, w2, mBase.Height)
		MUNative.SetContentDescription(t, items.Get(i))
		If isLast Then
			t.Enabled = False
			MUNative.SetClickable(t, False)
			MUNative.SetSelected(t, True)
		Else
			MUNative.SetRipple2(t, MUTheme.WithAlpha(fore, 0.08), MUTheme.ControlRadius, 0, Max(0, (mBase.Height - 32dip) / 2))
		End If
		x = x + w2
		If isLast = False Then
			MUKit.MakeIcon(panel, "chevron-right", 14dip, muted, 2, x + 3dip, (mBase.Height - 14dip) / 2)
			x = x + 20dip
		End If
	Next
	MUNative.SetContentDescription(mBase, mDescription)
	'Show the end of the trail.
	If total > mBase.Width Then
		Sleep(30)
		If mDisposed = False Then hsv.ScrollPosition = total - mBase.Width
	End If
End Sub

Private Sub crumb_Click
	If mDisposed Then Return
	Dim t As B4XView = Sender
	Dim index As Int = t.Tag
	MUKit.Raise1(mCallback, mEventName, "_ItemClick", index)
End Sub
#if B4J
Private Sub crumb_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then crumb_Click
End Sub
#end if

Public Sub ApplyTheme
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
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
