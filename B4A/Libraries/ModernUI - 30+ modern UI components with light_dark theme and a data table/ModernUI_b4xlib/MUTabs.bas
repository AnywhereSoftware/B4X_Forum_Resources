B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Items, DisplayName: Items (separated by |), FieldType: String, DefaultValue: One|Two|Three
#DesignerProperty: Key: SelectedIndex, DisplayName: Selected index, FieldType: Int, DefaultValue: 0
#DesignerProperty: Key: Variant, DisplayName: Variant, FieldType: String, DefaultValue: pill, List: pill|line
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: SelectionChanged (Index As Int)

'ModernUI tabs (ReUI look). "pill" is the segmented control: a muted bar with the selected tab raised
'on it. "line" is a row of tabs with an underline under the selected one. The tabs share the width
'equally, so keep the text short (up to four or five tabs). Give it a height of at least 48dip: the
'drawn bar is 36dip and centered, the rest is touch area. Change what you show in SelectionChanged.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private listFrame, indicator, lineView As B4XView
	Private touches, labels, mItems As List
	Private mSelected As Int
	Private mVariant As String = "pill"
	Private mEnabled As Boolean = True
	Private mDisposed As Boolean
	Private Const BAR_HEIGHT As Int = 36dip
	Private Const BAR_PAD As Int = 3dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	touches.Initialize
	labels.Initialize
	mItems.Initialize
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
	If touches.IsInitialized = False Then
		touches.Initialize
		labels.Initialize
		mItems.Initialize
	End If
	mVariant = NormalizeVariant(Props.GetDefault("Variant", mVariant))
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mSelected = Props.GetDefault("SelectedIndex", 0)
	If mItems.Size = 0 Then FillItems(Props.GetDefault("Items", "One|Two|Three"))
	mBase.Color = xui.Color_Transparent
	listFrame = xui.CreatePanel("")
	indicator = xui.CreatePanel("")
	lineView = xui.CreatePanel("")
	mBase.AddView(listFrame, 0, 0, 1dip, 1dip)
	mBase.AddView(lineView, 0, 0, 1dip, 1dip)
	mBase.AddView(indicator, 0, 0, 1dip, 1dip)
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height, 0)
End Sub

Private Sub FillItems (Text As String)
	mItems.Clear
	For Each part As String In Regex.Split("\|", Text)
		If part.Trim <> "" Then mItems.Add(part.Trim)
	Next
End Sub

'Creates the label and the touch area of every tab again. Runs when the items change.
Private Sub Rebuild
	If mBase.IsInitialized = False Then Return
	For Each v As B4XView In touches
		v.RemoveViewFromParent
	Next
	For Each v As B4XView In labels
		v.RemoveViewFromParent
	Next
	touches.Clear
	labels.Clear
	mSelected = Max(0, Min(mSelected, mItems.Size - 1))
	For i = 0 To mItems.Size - 1
		Dim l As Label
		l.Initialize("")
		Dim lv As B4XView = l
		lv.SetTextAlignment("CENTER", "CENTER")
		MUNative.SetSingleLineEllipsis(lv)
		MUNative.SetDecorative(lv)
		mBase.AddView(lv, 0, 0, 1dip, 1dip)
		labels.Add(lv)
	Next
	For i = 0 To mItems.Size - 1
		Dim touch As B4XView = xui.CreatePanel("tab")
		touch.Color = xui.Color_Transparent
		touch.Tag = i
		mBase.AddView(touch, 0, 0, 1dip, 1dip)
		touches.Add(touch)
	Next
	Layout(mBase.Width, mBase.Height, 0)
	ApplyTheme
End Sub

Private Sub Layout (Width As Double, Height As Double, Duration As Int)
	If listFrame.IsInitialized = False Or touches.Size = 0 Then Return
	Dim n As Int = touches.Size
	Dim slot As Int = Width / n
	If mVariant = "pill" Then
		Dim barTop As Int = (Height - BAR_HEIGHT) / 2
		Dim segment As Int = (Width - 2 * BAR_PAD) / n
		listFrame.SetLayoutAnimated(0, 0, barTop, Width, BAR_HEIGHT)
		lineView.Visible = False
		indicator.SetLayoutAnimated(Duration, BAR_PAD + mSelected * segment, barTop + BAR_PAD, segment, BAR_HEIGHT - 2 * BAR_PAD)
		For i = 0 To n - 1
			Dim lv As B4XView = labels.Get(i)
			lv.SetLayoutAnimated(0, BAR_PAD + i * segment, barTop + BAR_PAD, segment, BAR_HEIGHT - 2 * BAR_PAD)
		Next
	Else
		listFrame.SetLayoutAnimated(0, 0, 0, 1dip, 1dip)
		lineView.Visible = True
		lineView.SetLayoutAnimated(0, 0, Height - 1dip, Width, 1dip)
		indicator.SetLayoutAnimated(Duration, mSelected * slot, Height - 2dip, slot, 2dip)
		For i = 0 To n - 1
			Dim lv As B4XView = labels.Get(i)
			lv.SetLayoutAnimated(0, i * slot, 0, slot, Height - 2dip)
		Next
	End If
	For i = 0 To n - 1
		Dim t As B4XView = touches.Get(i)
		t.SetLayoutAnimated(0, i * slot, 0, slot, Height)
	Next
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Or touches.Size = 0 Then Return
	Dim radius As Int = MUTheme.ControlRadius + 2dip
	If mVariant = "pill" Then
		listFrame.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, radius)
		Dim raised As Int = MUTheme.GetColor(MUTheme.BACKGROUND)
		If MUTheme.IsDark Then raised = MUTheme.GetColor(MUTheme.CARD)
		indicator.SetColorAndBorder(raised, 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.ControlRadius)
	Else
		listFrame.SetColorAndBorder(xui.Color_Transparent, 0, 0, 0)
		lineView.Color = MUTheme.GetColor(MUTheme.BORDER)
		indicator.SetColorAndBorder(MUTheme.GetColor(MUTheme.PRIMARY), 0, 0, 0)
	End If
	Dim rippleColor As Int = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.08)
	Dim insetY As Int = 0
	If mVariant = "pill" Then insetY = Max(0, (mBase.Height - (BAR_HEIGHT - 2 * BAR_PAD)) / 2)
	For i = 0 To touches.Size - 1
		Dim lv As B4XView = labels.Get(i)
		lv.Font = MUTheme.Font(14, 500)
		lv.Text = mItems.Get(i)
		If i = mSelected Then lv.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND) Else lv.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
		Dim t As B4XView = touches.Get(i)
		MUNative.SetRipple2(t, rippleColor, MUTheme.ControlRadius, 0, insetY)
		MUNative.SetContentDescription(t, mItems.Get(i))
		MUNative.SetSelected(t, i = mSelected)
		t.Enabled = mEnabled
	Next
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
End Sub

Private Sub tab_Click
	If mDisposed Or mEnabled = False Then Return
	Dim t As B4XView = Sender
	Dim index As Int = t.Tag
	If index = mSelected Then Return
	mSelected = index
	Layout(mBase.Width, mBase.Height, MUNative.Duration(200))
	ApplyTheme
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_SelectionChanged", 1) Then
		CallSub2(mCallback, mEventName & "_SelectionChanged", index)
	End If
End Sub
#if B4J
Private Sub tab_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then tab_Click
End Sub
#end if

Private Sub NormalizeVariant (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "pill", "line"
			Return v
	End Select
	Log("MUTabs: unknown Variant '" & Value & "', using pill.")
	Return "pill"
End Sub

'The tab texts separated by |, for example "Account|Password|Billing".
Public Sub setItems (Value As String)
	FillItems(Value)
	Rebuild
End Sub

Public Sub getItems As String
	Dim sb As StringBuilder
	sb.Initialize
	For i = 0 To mItems.Size - 1
		If i > 0 Then sb.Append("|")
		sb.Append(mItems.Get(i))
	Next
	Return sb.ToString
End Sub

'The same with a list of strings (texts that contain | need this one).
Public Sub SetItems2 (Texts As List)
	mItems.Clear
	For Each t As String In Texts
		mItems.Add(t)
	Next
	Rebuild
End Sub

Public Sub getCount As Int
	Return mItems.Size
End Sub

'Changing it by code does not raise SelectionChanged.
Public Sub setSelectedIndex (Value As Int)
	mSelected = Max(0, Min(Value, mItems.Size - 1))
	If mBase.IsInitialized Then
		Layout(mBase.Width, mBase.Height, MUNative.Duration(200))
		ApplyTheme
	End If
End Sub

Public Sub getSelectedIndex As Int
	Return mSelected
End Sub

Public Sub getSelectedText As String
	If mItems.Size = 0 Then Return ""
	Return mItems.Get(mSelected)
End Sub

'pill (segmented control) or line (underline).
Public Sub setVariant (Value As String)
	mVariant = NormalizeVariant(Value)
	If mBase.IsInitialized Then
		Layout(mBase.Width, mBase.Height, 0)
		ApplyTheme
	End If
End Sub

Public Sub getVariant As String
	Return mVariant
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
