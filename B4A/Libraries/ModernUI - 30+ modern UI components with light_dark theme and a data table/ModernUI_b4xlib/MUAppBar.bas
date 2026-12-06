B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Title, DisplayName: Title, FieldType: String, DefaultValue: Title
#DesignerProperty: Key: LeadingIcon, DisplayName: Leading icon (name from MUIcons), FieldType: String, DefaultValue:
#DesignerProperty: Key: LeadingDescription, DisplayName: Leading button description, FieldType: String, DefaultValue: Navigation
#DesignerProperty: Key: CenterTitle, DisplayName: Center the title, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Divider, DisplayName: Divider, FieldType: Boolean, DefaultValue: True
#Event: LeadingClick
#Event: ActionClick (Index As Int)

'ModernUI app bar: a title with an optional icon button before it (menu, back) and up to three icon
'buttons after it. Height 56dip. Add it at the top of the screen and put the page below it.
'
'    bar.Initialize(Me, "bar")
'    bar.Title = "Projects"
'    bar.LeadingIcon = "menu"
'    bar.LeadingDescription = "Open menu"
'    bar.AddAction("search", "Search")        'returns the index that ActionClick reports
'    bar.AddAction("more-vertical", "More options")
'    bar.AddToParent(Activity, 0, 0, 100%x, 56dip)
'
'    Sub bar_LeadingClick ...
'    Sub bar_ActionClick (Index As Int) ...
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private titleView, line, leadButton As B4XView
	Private actionButtons, actionIcons, actionDescriptions As List
	Private mTitle As String = "Title"
	Private mLeading As String
	Private mLeadingDescription As String = "Navigation"
	Private mCenter As Boolean
	Private mDivider As Boolean = True
	Private mDisposed As Boolean
	Private Const BUTTON_SIZE As Int = 48dip
	Private Const ICON_SIZE As Int = 20dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	InitLists
End Sub

Private Sub InitLists
	If actionButtons.IsInitialized Then Return
	actionButtons.Initialize
	actionIcons.Initialize
	actionDescriptions.Initialize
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
	mTitle = Props.GetDefault("Title", mTitle)
	mLeading = Props.GetDefault("LeadingIcon", mLeading)
	mLeadingDescription = Props.GetDefault("LeadingDescription", mLeadingDescription)
	mCenter = Props.GetDefault("CenterTitle", mCenter)
	mDivider = Props.GetDefault("Divider", mDivider)
	mBase.Color = xui.Color_Transparent
	line = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	titleView = l
	titleView.SetTextAlignment("CENTER", "LEFT")
	MUNative.SetSingleLineEllipsis(titleView)
	mBase.AddView(line, 0, 0, 1dip, 1dip)
	mBase.AddView(titleView, 0, 0, 1dip, 1dip)
	leadButton = NewButton(-1)
	ApplyTheme
End Sub

'A round-cornered icon button: a panel with the icon and a touch layer. Tag -1 is the leading one.
Private Sub NewButton (Index As Int) As B4XView
	Dim holder As B4XView = xui.CreatePanel("")
	holder.Color = xui.Color_Transparent
	Dim iv As ImageView
	iv.Initialize("")
	Dim icon As B4XView = iv
	MUNative.SetDecorative(icon)
	Dim touch As B4XView = xui.CreatePanel("btn")
	touch.Color = xui.Color_Transparent
	touch.Tag = Index
	mBase.AddView(holder, 0, 0, BUTTON_SIZE, BUTTON_SIZE)
	holder.AddView(icon, (BUTTON_SIZE - ICON_SIZE) / 2, (BUTTON_SIZE - ICON_SIZE) / 2, ICON_SIZE, ICON_SIZE)
	holder.AddView(touch, 0, 0, BUTTON_SIZE, BUTTON_SIZE)
	Return holder
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If titleView.IsInitialized = False Then Return
	Dim top As Int = (Height - BUTTON_SIZE) / 2
	Dim left As Int = 16dip
	leadButton.Visible = mLeading <> ""
	If mLeading <> "" Then
		leadButton.SetLayoutAnimated(0, 4dip, top, BUTTON_SIZE, BUTTON_SIZE)
		left = 4dip + BUTTON_SIZE
	End If
	Dim right As Int = Width - 4dip
	For i = actionButtons.Size - 1 To 0 Step -1
		Dim b As B4XView = actionButtons.Get(i)
		b.SetLayoutAnimated(0, right - BUTTON_SIZE, top, BUTTON_SIZE, BUTTON_SIZE)
		right = right - BUTTON_SIZE
	Next
	If actionButtons.Size = 0 Then right = Width - 16dip
	If mCenter Then
		'Centered between the two sides, with the same space on both.
		Dim side As Int = Max(left, Width - right)
		titleView.SetLayoutAnimated(0, side, 0, Max(1dip, Width - 2 * side), Height)
		titleView.SetTextAlignment("CENTER", "CENTER")
	Else
		titleView.SetLayoutAnimated(0, left, 0, Max(1dip, right - left - 8dip), Height)
		titleView.SetTextAlignment("CENTER", "LEFT")
	End If
	line.Visible = mDivider
	line.SetLayoutAnimated(0, 0, Height - 1dip, Width, 1dip)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	'Buttons for the actions that were added before the bar existed.
	For i = actionButtons.Size To actionIcons.Size - 1
		actionButtons.Add(NewButton(i))
	Next
	mBase.Color = MUTheme.GetColor(MUTheme.BACKGROUND)
	line.Color = MUTheme.GetColor(MUTheme.BORDER)
	titleView.Font = MUTheme.Font(18, 600)
	titleView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	titleView.Text = mTitle
	MUNative.SetHeading(titleView, True)
	If mLeading <> "" Then StyleButton(leadButton, mLeading, mLeadingDescription)
	For i = 0 To actionButtons.Size - 1
		StyleButton(actionButtons.Get(i), actionIcons.Get(i), actionDescriptions.Get(i))
	Next
	Layout(mBase.Width, mBase.Height)
End Sub

Private Sub StyleButton (Holder As B4XView, IconName As String, Description As String)
	Dim icon As B4XView = Holder.GetView(0)
	Dim touch As B4XView = Holder.GetView(1)
	Dim bmp As B4XBitmap = MUIcons.Render(IconName, ICON_SIZE, MUTheme.GetColor(MUTheme.FOREGROUND), 2)
	If bmp.IsInitialized Then icon.SetBitmap(bmp)
	MUNative.SetRipple2(touch, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.1), MUTheme.ControlRadius, 6dip, 6dip)
	MUNative.SetContentDescription(touch, Description)
End Sub

'Adds an icon button after the title (up to three fit well) and returns its index. Description is what
'TalkBack reads: an icon button has no visible text.
Public Sub AddAction (IconName As String, Description As String) As Int
	InitLists
	actionIcons.Add(IconName)
	actionDescriptions.Add(Description)
	'Before AddToParent there is no base view yet: the button is created when the bar is.
	If mBase.IsInitialized Then ApplyTheme
	Return actionIcons.Size - 1
End Sub

Private Sub btn_Click
	If mDisposed Then Return
	Dim touch As B4XView = Sender
	Dim index As Int = touch.Tag
	If index < 0 Then
		If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_LeadingClick", 0) Then
			CallSub(mCallback, mEventName & "_LeadingClick")
		End If
	Else
		If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_ActionClick", 1) Then
			CallSub2(mCallback, mEventName & "_ActionClick", index)
		End If
	End If
End Sub
#if B4J
Private Sub btn_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then btn_Click
End Sub
#end if

Public Sub setTitle (Value As String)
	mTitle = Value
	ApplyTheme
End Sub

Public Sub getTitle As String
	Return mTitle
End Sub

'An icon name for the button before the title (menu, arrow-left). Empty for none.
Public Sub setLeadingIcon (Value As String)
	mLeading = Value
	ApplyTheme
End Sub

Public Sub getLeadingIcon As String
	Return mLeading
End Sub

'What TalkBack reads for the leading button ("Open menu", "Back"). Default: Navigation.
Public Sub setLeadingDescription (Value As String)
	mLeadingDescription = Value
	ApplyTheme
End Sub

Public Sub getLeadingDescription As String
	Return mLeadingDescription
End Sub

Public Sub setCenterTitle (Value As Boolean)
	mCenter = Value
	ApplyTheme
End Sub

Public Sub getCenterTitle As Boolean
	Return mCenter
End Sub

Public Sub setDivider (Value As Boolean)
	mDivider = Value
	ApplyTheme
End Sub

Public Sub getDivider As Boolean
	Return mDivider
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
