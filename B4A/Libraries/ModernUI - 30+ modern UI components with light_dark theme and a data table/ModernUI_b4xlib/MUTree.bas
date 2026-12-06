B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Selectable, DisplayName: Selectable, FieldType: Boolean, DefaultValue: True
#Event: NodeClick (Id As String)
#Event: ExpandedChanged (Id As String, Expanded As Boolean)
#Event: HeightChanged (Height As Int)

'ModernUI tree (ReUI look): nested items that open and close, for folders, categories or settings. Add nodes
'with an Id, the Id of the parent ("" for the first level), a text and an optional icon (a folder or a file
'icon is used when you give none). A tap on a node with children opens or closes it; a tap on any node
'selects it and raises NodeClick. The view grows with the open nodes: listen to HeightChanged, or read
'PreferredHeight, to move what is below it.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private nodes As List
	Private mSelectable As Boolean = True
	Private mSelectedId As String
	Private mDescription As String = "Tree"
	Private mHeight As Int
	Private mDisposed As Boolean
	Private Const ROW_H As Int = 40dip
	Private Const INDENT As Int = 20dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	nodes.Initialize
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
	If nodes.IsInitialized = False Then nodes.Initialize
	mSelectable = Props.GetDefault("Selectable", mSelectable)
	mBase.Color = xui.Color_Transparent
	mHeight = mBase.Height
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

'Adds a node. ParentId is "" for the first level. Icon can be "" (folder when it has children, file otherwise).
Public Sub AddNode (Id As String, ParentId As String, Text As String, Icon As String)
	Dim m As Map
	m.Initialize
	m.Put("id", Id)
	m.Put("parent", ParentId)
	m.Put("text", Text)
	m.Put("icon", Icon)
	m.Put("open", False)
	nodes.Add(m)
	Rebuild
End Sub

Public Sub ClearNodes
	nodes.Clear
	mSelectedId = ""
	Rebuild
End Sub

Private Sub FindNode (Id As String) As Map
	For Each m As Map In nodes
		If m.Get("id") = Id Then Return m
	Next
	Dim none As Map
	Return none
End Sub

Private Sub ChildrenOf (ParentId As String) As List
	Dim result As List
	result.Initialize
	For Each m As Map In nodes
		If m.Get("parent") = ParentId Then result.Add(m)
	Next
	Return result
End Sub

'The rows that are showing, each with its depth, in order.
Private Sub VisibleRows As List
	Dim rows As List
	rows.Initialize
	Walk("", 0, rows)
	Return rows
End Sub

Private Sub Walk (ParentId As String, Depth As Int, Rows As List)
	For Each m As Map In ChildrenOf(ParentId)
		Dim row As Map
		row.Initialize
		row.Put("node", m)
		row.Put("depth", Depth)
		Rows.Add(row)
		If m.Get("open") Then Walk(m.Get("id"), Depth + 1, Rows)
	Next
End Sub

'Height in pixels the tree needs with the nodes that are open now.
Public Sub PreferredHeight As Int
	Return Max(ROW_H, VisibleRows.Size * ROW_H)
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	Dim rows As List = VisibleRows
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim w As Int = mBase.Width
	'Guide lines first, so they sit under the rows.
	For i = 0 To rows.Size - 1
		Dim r As Map = rows.Get(i)
		Dim depth As Int = r.Get("depth")
		If depth > 0 Then
			For d = 1 To depth
				Dim guide As B4XView = xui.CreatePanel("")
				guide.Color = MUTheme.GetColor(MUTheme.BORDER)
				mBase.AddView(guide, (d - 1) * INDENT + 12dip, i * ROW_H, 1dip, ROW_H)
				MUNative.SetDecorative(guide)
			Next
		End If
	Next
	For i = 0 To rows.Size - 1
		Dim r2 As Map = rows.Get(i)
		Dim node As Map = r2.Get("node")
		Dim depth2 As Int = r2.Get("depth")
		Dim id As String = node.Get("id")
		Dim hasKids As Boolean = ChildrenOf(id).Size > 0
		Dim isOpen As Boolean = node.Get("open")
		Dim selected As Boolean = mSelectable And id = mSelectedId
		Dim top As Int = i * ROW_H
		Dim left As Int = depth2 * INDENT
		Dim rowView As B4XView = xui.CreatePanel("row")
		rowView.Tag = id
		mBase.AddView(rowView, left, top + 2dip, Max(1dip, w - left), ROW_H - 4dip)
		If selected Then
			rowView.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, MUTheme.ControlRadius)
		Else
			rowView.Color = xui.Color_Transparent
		End If
		MUNative.SetRipple2(rowView, MUTheme.WithAlpha(fore, 0.08), MUTheme.ControlRadius, 0, 0)
		If hasKids Then
			Dim chev As String = "chevron-right"
			If isOpen Then chev = "chevron-down"
			MUKit.MakeIcon(mBase, chev, 16dip, muted, 2, left + 4dip, top + (ROW_H - 16dip) / 2)
		End If
		Dim icon As String = node.Get("icon")
		If icon = "" Then
			If hasKids Then icon = "folder" Else icon = "file"
		End If
		MUKit.MakeIcon(mBase, icon, 16dip, fore, 2, left + 26dip, top + (ROW_H - 16dip) / 2)
		Dim weight As Int = 400
		If selected Then weight = 600
		Dim lbl As B4XView = MUKit.MakeLabel(mBase, node.Get("text"), 14, weight, fore, "LEFT", left + 50dip, top, Max(1dip, w - left - 54dip), ROW_H)
		MUNative.SetSingleLineEllipsis(lbl)
		MUNative.SetDecorative(lbl)
		Dim say As String = node.Get("text")
		If hasKids Then
			If isOpen Then say = say & ", " & MUTheme.GetExpandedText Else say = say & ", " & MUTheme.GetCollapsedText
		End If
		MUNative.SetContentDescription(rowView, say)
		MUNative.SetSelected(rowView, selected)
		rowView.BringToFront
	Next
	Dim h As Int = Max(ROW_H, rows.Size * ROW_H)
	Dim changed As Boolean = (h <> mHeight)
	mHeight = h
	If changed Then mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, w, h)
	MUNative.SetContentDescription(mBase, mDescription)
	If changed Then MUKit.Raise1(mCallback, mEventName, "_HeightChanged", h)
End Sub

Private Sub row_Click
	If mDisposed Then Return
	Dim v As B4XView = Sender
	Dim id As String = v.Tag
	Dim node As Map = FindNode(id)
	If node.IsInitialized = False Then Return
	Dim hasKids As Boolean = ChildrenOf(id).Size > 0
	If mSelectable Then mSelectedId = id
	If hasKids Then
		Dim willOpen As Boolean = Not(node.Get("open"))
		node.Put("open", willOpen)
		Rebuild
		MUKit.Raise2(mCallback, mEventName, "_ExpandedChanged", id, willOpen)
	Else
		Rebuild
	End If
	MUKit.Raise1(mCallback, mEventName, "_NodeClick", id)
End Sub
#if B4J
Private Sub row_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then row_Click
End Sub
#end if

'Opens or closes a node by code. ExpandedChanged is not raised.
Public Sub Expand (Id As String, Value As Boolean)
	Dim node As Map = FindNode(Id)
	If node.IsInitialized = False Then Return
	node.Put("open", Value)
	Rebuild
End Sub

Public Sub IsExpanded (Id As String) As Boolean
	Dim node As Map = FindNode(Id)
	If node.IsInitialized = False Then Return False
	Return node.Get("open")
End Sub

Public Sub ExpandAll
	For Each m As Map In nodes
		m.Put("open", True)
	Next
	Rebuild
End Sub

Public Sub CollapseAll
	For Each m As Map In nodes
		m.Put("open", False)
	Next
	Rebuild
End Sub

Public Sub ApplyTheme
	Rebuild
End Sub

Public Sub setSelectedId (Id As String)
	mSelectedId = Id
	Rebuild
End Sub

Public Sub getSelectedId As String
	Return mSelectedId
End Sub

Public Sub setSelectable (Value As Boolean)
	mSelectable = Value
	If Value = False Then mSelectedId = ""
	Rebuild
End Sub

Public Sub getSelectable As Boolean
	Return mSelectable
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
