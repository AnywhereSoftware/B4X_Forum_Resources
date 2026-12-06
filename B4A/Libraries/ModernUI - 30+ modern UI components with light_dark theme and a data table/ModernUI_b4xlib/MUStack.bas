B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Direction, DisplayName: Direction, FieldType: String, DefaultValue: vertical, List: vertical|horizontal
#DesignerProperty: Key: Gap, DisplayName: Gap (dip), FieldType: Int, DefaultValue: 12
#DesignerProperty: Key: Padding, DisplayName: Padding (dip), FieldType: Int, DefaultValue: 0
#DesignerProperty: Key: Equal, DisplayName: Equal sizes, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: FitSize, DisplayName: Fit size, FieldType: Boolean, DefaultValue: True

'Lays out its children one after another, so you never compute positions by hand.
'
'  Dim stack As MUStack
'  stack.Initialize(Me, "")
'  stack.AddToParent(Activity, 0, 0, 100%x, 100%y)
'  stack.Padding = 16dip
'  Dim save As MUButton
'  save.Initialize(Me, "save")
'  save.AddToParent(stack.mBase, 0, 0, 100dip, 48dip)   'any size, the stack fixes it
'  stack.Add(save.mBase)                                'vertical: width fills, height is kept
'
'Direction "vertical" stacks top to bottom, "horizontal" left to right. The cross size always fills.
'Equal gives every child the same share of the main size. FitSize makes the stack as tall (vertical)
'or as wide (horizontal) as its content. Call Relayout after a child changes size or visibility.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private items, sizes As List
	Private mDirection As String = "vertical"
	Private mGap As Int = 12dip
	Private mPadding As Int
	Private mEqual As Boolean
	Private mFit As Boolean = True
	Private mBusy As Boolean
	Private mContentSize As Int
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	items.Initialize
	sizes.Initialize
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
	mDirection = NormalizeDirection(Props.GetDefault("Direction", mDirection))
	If Props.ContainsKey("Gap") Then mGap = DipToCurrent(Props.Get("Gap"))
	If Props.ContainsKey("Padding") Then mPadding = DipToCurrent(Props.Get("Padding"))
	mEqual = Props.GetDefault("Equal", mEqual)
	mFit = Props.GetDefault("FitSize", mFit)
	mBase.Color = xui.Color_Transparent
	Relayout
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Relayout
End Sub

'Adds a view that is already a child of mBase. The main size is the size the view has now.
Public Sub Add (Child As B4XView)
	Add2(Child, -1)
End Sub

'Adds a view that is already a child of mBase with an explicit size on the main axis.
Public Sub Add2 (Child As B4XView, MainSize As Int)
	items.Add(Child)
	sizes.Add(MainSize)
	Relayout
End Sub

'Changes the main size given to a child with Add2 (its height in a vertical stack) and lays the stack out again.
Public Sub SetSize (Child As B4XView, MainSize As Int)
	Dim index As Int = items.IndexOf(Child)
	If index < 0 Then Return
	sizes.Set(index, MainSize)
	Relayout
End Sub

Public Sub Remove (Child As B4XView)
	Dim index As Int = items.IndexOf(Child)
	If index < 0 Then Return
	items.RemoveAt(index)
	sizes.RemoveAt(index)
	Child.RemoveViewFromParent
	Relayout
End Sub

Public Sub Clear
	For Each child As B4XView In items
		child.RemoveViewFromParent
	Next
	items.Clear
	sizes.Clear
	Relayout
End Sub

Public Sub getCount As Int
	Return items.Size
End Sub

'Size of the content on the main axis, padding included, after the last layout.
Public Sub getContentSize As Int
	Return mContentSize
End Sub

Public Sub Relayout
	If mBase.IsInitialized = False Or mBusy Then Return
	mBusy = True
	Dim vertical As Boolean = (mDirection = "vertical")
	Dim w As Int = mBase.Width
	Dim h As Int = mBase.Height
	Dim shown, shownSizes As List
	shown.Initialize
	shownSizes.Initialize
	For i = 0 To items.Size - 1
		Dim candidate As B4XView = items.Get(i)
		If candidate.Visible Then
			shown.Add(candidate)
			shownSizes.Add(sizes.Get(i))
		End If
	Next
	Dim count As Int = shown.Size
	Dim cross As Int = h - 2 * mPadding
	Dim mainTotal As Int = w - 2 * mPadding
	If vertical Then
		cross = w - 2 * mPadding
		mainTotal = h - 2 * mPadding
	End If
	Dim share As Int = 0
	If mEqual And count > 0 Then share = (mainTotal - mGap * (count - 1)) / count
	Dim pos As Int = mPadding
	For i = 0 To count - 1
		Dim child As B4XView = shown.Get(i)
		Dim size As Int = share
		If mEqual = False Then
			size = shownSizes.Get(i)
			If size < 0 Then
				If vertical Then size = child.Height Else size = child.Width
			End If
		End If
		Dim childWidth As Int = size
		Dim childHeight As Int = Max(1dip, cross)
		If vertical Then
			childWidth = Max(1dip, cross)
			childHeight = size
			child.SetLayoutAnimated(0, mPadding, pos, childWidth, childHeight)
		Else
			child.SetLayoutAnimated(0, pos, mPadding, childWidth, childHeight)
		End If
		NotifyResize(child, childWidth, childHeight)
		pos = pos + size + mGap
	Next
	If count > 0 Then pos = pos - mGap
	mContentSize = pos + mPadding
	If mFit And count > 0 Then
		If vertical Then
			mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, w, mContentSize)
		Else
			mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, mContentSize, h)
		End If
	End If
	mBusy = False
End Sub

'B4A does not tell a custom view that its base panel was resized by code, so the child is told here.
Private Sub NotifyResize (Child As B4XView, Width As Int, Height As Int)
	Dim t As Object = Child.Tag
	If t = Null Then Return
	If MUNative.HasSub(t, "Base_Resize", 2) Then CallSub3(t, "Base_Resize", Width, Height)
End Sub

Private Sub NormalizeDirection (Value As String) As String
	Dim v As String = Value.ToLowerCase
	If v = "vertical" Or v = "horizontal" Then Return v
	Log("MUStack: unknown Direction '" & Value & "', using vertical.")
	Return "vertical"
End Sub

Public Sub setDirection (Value As String)
	mDirection = NormalizeDirection(Value)
	Relayout
End Sub

Public Sub getDirection As String
	Return mDirection
End Sub

'Space between children, in pixels (use 12dip).
Public Sub setGap (Value As Int)
	mGap = Value
	Relayout
End Sub

Public Sub getGap As Int
	Return mGap
End Sub

'Space around the children, in pixels.
Public Sub setPadding (Value As Int)
	mPadding = Value
	Relayout
End Sub

Public Sub getPadding As Int
	Return mPadding
End Sub

Public Sub setEqual (Value As Boolean)
	mEqual = Value
	Relayout
End Sub

Public Sub getEqual As Boolean
	Return mEqual
End Sub

Public Sub setFitSize (Value As Boolean)
	mFit = Value
	Relayout
End Sub

Public Sub getFitSize As Boolean
	Return mFit
End Sub

Public Sub Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
