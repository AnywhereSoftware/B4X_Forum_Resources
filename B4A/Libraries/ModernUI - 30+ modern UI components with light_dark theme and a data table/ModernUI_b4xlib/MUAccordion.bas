B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: AllowMultiple, DisplayName: Allow multiple open, FieldType: Boolean, DefaultValue: False
#Event: ExpandedChanged (Index As Int, Expanded As Boolean)

'ModernUI accordion (ReUI look): a list of sections, each with a title that opens and closes its content.
'
'    Dim faq As MUAccordion
'    faq.Initialize(Me, "faq")
'    faq.AddToParent(page.mBase, 0, 0, width, 100dip)
'    Dim answer As B4XView = faq.AddItem("Is it accessible?", 60dip)   'returns the panel of the content
'    'put your views in answer (a label, a stack...)
'    page.Add(faq.mBase)           'Add, not Add2: the accordion changes height when a section opens
'
'The content height is the one you pass to AddItem. A closed section takes only its title (48dip).
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private heads, titleViews, iconViews, lines, contents, heights, expanded, titles As List
	Private mMultiple As Boolean
	Private mDisposed As Boolean
	Private Const HEAD_HEIGHT As Int = 48dip
	Private Const CONTENT_PAD As Int = 16dip
	Private Const ICON_SIZE As Int = 16dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	InitLists
End Sub

Private Sub InitLists
	If heads.IsInitialized Then Return
	heads.Initialize
	titleViews.Initialize
	iconViews.Initialize
	lines.Initialize
	contents.Initialize
	heights.Initialize
	expanded.Initialize
	titles.Initialize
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
	mMultiple = Props.GetDefault("AllowMultiple", mMultiple)
	mBase.Color = xui.Color_Transparent
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width)
End Sub

'Adds a section and returns the panel that holds its content (ContentHeight tall, as wide as the
'accordion). Add your views to that panel. The section starts closed.
Public Sub AddItem (Title As String, ContentHeight As Int) As B4XView
	Dim head As B4XView = xui.CreatePanel("head")
	head.Color = xui.Color_Transparent
	head.Tag = heads.Size
	Dim t As Label
	t.Initialize("")
	Dim tv As B4XView = t
	tv.SetTextAlignment("CENTER", "LEFT")
	MUNative.SetSingleLineEllipsis(tv)
	MUNative.SetDecorative(tv)
	Dim iv As ImageView
	iv.Initialize("")
	Dim iconView As B4XView = iv
	MUNative.SetDecorative(iconView)
	Dim line As B4XView = xui.CreatePanel("")
	Dim content As B4XView = xui.CreatePanel("")
	content.Color = xui.Color_Transparent
	content.Visible = False
	mBase.AddView(line, 0, 0, 1dip, 1dip)
	mBase.AddView(content, 0, 0, 1dip, ContentHeight)
	mBase.AddView(tv, 0, 0, 1dip, 1dip)
	mBase.AddView(iconView, 0, 0, 1dip, 1dip)
	mBase.AddView(head, 0, 0, 1dip, 1dip)
	heads.Add(head)
	titleViews.Add(tv)
	iconViews.Add(iconView)
	lines.Add(line)
	contents.Add(content)
	heights.Add(ContentHeight)
	expanded.Add(False)
	titles.Add(Title)
	ApplyTheme
	Relayout
	Return content
End Sub

Private Sub Layout (Width As Double)
	Dim y As Int = 0
	For i = 0 To heads.Size - 1
		Dim head As B4XView = heads.Get(i)
		Dim tv As B4XView = titleViews.Get(i)
		Dim iconView As B4XView = iconViews.Get(i)
		Dim line As B4XView = lines.Get(i)
		Dim content As B4XView = contents.Get(i)
		head.SetLayoutAnimated(0, 0, y, Width, HEAD_HEIGHT)
		tv.SetLayoutAnimated(0, 0, y, Max(1dip, Width - ICON_SIZE - 12dip), HEAD_HEIGHT)
		iconView.SetLayoutAnimated(0, Width - ICON_SIZE, y + (HEAD_HEIGHT - ICON_SIZE) / 2, ICON_SIZE, ICON_SIZE)
		y = y + HEAD_HEIGHT
		Dim isOpen As Boolean = expanded.Get(i)
		Dim contentHeight As Int = heights.Get(i)
		If isOpen Then
			content.Visible = True
			content.SetLayoutAnimated(0, 0, y, Width, contentHeight)
			y = y + contentHeight + CONTENT_PAD
		Else
			content.Visible = False
		End If
		line.SetLayoutAnimated(0, 0, y - 1dip, Width, 1dip)
	Next
End Sub

'Recomputes the height of the accordion, resizes it and tells the parent MUStack. Returns the height.
'It runs by itself when a section opens or closes.
Public Sub Relayout As Int
	If mBase.IsInitialized = False Then Return 0
	Dim w As Int = Max(1dip, mBase.Width)
	Dim total As Int = 0
	For i = 0 To heads.Size - 1
		total = total + HEAD_HEIGHT
		Dim isOpen As Boolean = expanded.Get(i)
		Dim contentHeight As Int = heights.Get(i)
		If isOpen Then total = total + contentHeight + CONTENT_PAD
	Next
	total = Max(total, 1dip)
	mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, w, total)
	Layout(w)
	Dim parentView As B4XView = mBase.Parent
	If parentView.IsInitialized Then
		Dim t As Object = parentView.Tag
		If t <> Null Then
			If MUNative.HasSub(t, "Relayout", 0) Then CallSub(t, "Relayout")
		End If
	End If
	Return total
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	For i = 0 To heads.Size - 1
		Dim head As B4XView = heads.Get(i)
		Dim tv As B4XView = titleViews.Get(i)
		Dim iconView As B4XView = iconViews.Get(i)
		Dim line As B4XView = lines.Get(i)
		Dim isOpen As Boolean = expanded.Get(i)
		tv.Font = MUTheme.Font(14, 500)
		tv.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
		tv.Text = titles.Get(i)
		line.Color = MUTheme.GetColor(MUTheme.BORDER)
		Dim iconName As String = "chevron-down"
		If isOpen Then iconName = "chevron-up"
		Dim bmp As B4XBitmap = MUIcons.Render(iconName, ICON_SIZE, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 2)
		If bmp.IsInitialized Then iconView.SetBitmap(bmp)
		MUNative.SetRipple(head, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.06), 0, 0)
		Dim word As String = MUTheme.GetCollapsedText
		If isOpen Then word = MUTheme.GetExpandedText
		MUNative.SetContentDescription(head, titles.Get(i) & ", " & word)
		MUNative.SetSelected(head, isOpen)
	Next
End Sub

Private Sub head_Click
	If mDisposed Then Return
	Dim head As B4XView = Sender
	Dim index As Int = head.Tag
	Dim wasOpen As Boolean = expanded.Get(index)
	Dim open As Boolean = Not(wasOpen)
	SetExpanded(index, open)
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_ExpandedChanged", 2) Then
		CallSub3(mCallback, mEventName & "_ExpandedChanged", index, open)
	End If
End Sub
#if B4J
Private Sub head_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then head_Click
End Sub
#end if

'Opens or closes a section by code (no ExpandedChanged). Without AllowMultiple, opening one closes the others.
Public Sub SetExpanded (Index As Int, Value As Boolean)
	If Index < 0 Or Index >= expanded.Size Then Return
	If Value And mMultiple = False Then
		For i = 0 To expanded.Size - 1
			expanded.Set(i, False)
		Next
	End If
	expanded.Set(Index, Value)
	ApplyTheme
	Relayout
End Sub

Public Sub IsExpanded (Index As Int) As Boolean
	If Index < 0 Or Index >= expanded.Size Then Return False
	Dim isOpen As Boolean = expanded.Get(Index)
	Return isOpen
End Sub

Public Sub getCount As Int
	Return heads.Size
End Sub

Public Sub setAllowMultiple (Value As Boolean)
	mMultiple = Value
End Sub

Public Sub getAllowMultiple As Boolean
	Return mMultiple
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
