B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Icon, DisplayName: Icon (name from MUIcons), FieldType: String, DefaultValue: folder
#DesignerProperty: Key: Title, DisplayName: Title, FieldType: String, DefaultValue: Nothing here yet
#DesignerProperty: Key: Description, DisplayName: Description, FieldType: String, DefaultValue:
#DesignerProperty: Key: ActionText, DisplayName: Action button text, FieldType: String, DefaultValue:
#DesignerProperty: Key: Bordered, DisplayName: Bordered, FieldType: Boolean, DefaultValue: False
#Event: ActionClick

'ModernUI empty state: an icon tile, a title, a short explanation and an optional action button, centered in
'the space. Use it for a list with no items, a search without results or a first run. PreferredHeight gives
'the height that fits the texts at the current width.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private tile As MUIconTile
	Private titleView, descView As B4XView
	Private action As MUButton
	Private frame As B4XView
	Private mIcon As String = "folder"
	Private mTitle As String = "Nothing here yet"
	Private mDescriptionText As String
	Private mActionText As String
	Private mBordered As Boolean
	Private mDisposed As Boolean
	Private Const TILE_SIDE As Int = 48dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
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
	mIcon = Props.GetDefault("Icon", mIcon)
	mTitle = Props.GetDefault("Title", mTitle)
	mDescriptionText = Props.GetDefault("Description", mDescriptionText)
	mActionText = Props.GetDefault("ActionText", mActionText)
	mBordered = Props.GetDefault("Bordered", mBordered)
	mBase.Color = xui.Color_Transparent
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

Private Sub TextWidth As Int
	Return Max(1dip, mBase.Width - 48dip)
End Sub

Private Sub DescriptionHeight As Int
	If mDescriptionText = "" Then Return 0
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Font = MUTheme.Font(14, 400)
	x.Text = mDescriptionText
	Return MUNative.MeasureHeight(x, TextWidth)
End Sub

'Height in pixels that fits the icon, the texts and the button.
Public Sub PreferredHeight As Int
	Dim h As Int = 24dip + TILE_SIDE + 16dip + 24dip
	If mDescriptionText <> "" Then h = h + 6dip + DescriptionHeight
	If mActionText <> "" Then h = h + 16dip + 40dip
	Return h + 24dip
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	Dim w As Int = mBase.Width
	Dim content As Int = PreferredHeight - 48dip
	Dim y As Int = Max(24dip, (mBase.Height - content) / 2)
	frame = xui.CreatePanel("")
	If mBordered Then
		frame.SetColorAndBorder(xui.Color_Transparent, 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.CardRadius)
	Else
		frame.Color = xui.Color_Transparent
	End If
	mBase.AddView(frame, 0, 0, w, mBase.Height)
	MUNative.SetDecorative(frame)
	tile.Initialize(Me, "")
	tile.AddToParent(mBase, (w - TILE_SIDE) / 2, y, TILE_SIDE, TILE_SIDE)
	tile.Icon = mIcon
	tile.Size = "lg"
	tile.Variant = "soft"
	y = y + TILE_SIDE + 16dip
	titleView = MUKit.MakeLabel(mBase, mTitle, 16, 600, MUTheme.GetColor(MUTheme.FOREGROUND), "CENTER", 24dip, y, TextWidth, 24dip)
	MUNative.SetHeading(titleView, True)
	y = y + 24dip
	Dim summary As String = mTitle
	If mDescriptionText <> "" Then
		y = y + 6dip
		Dim dh As Int = DescriptionHeight
		descView = MUKit.MakeLabel(mBase, mDescriptionText, 14, 400, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), "CENTER", 24dip, y, TextWidth, dh)
		descView.SetTextAlignment("TOP", "CENTER")
		y = y + dh
		summary = summary & ". " & mDescriptionText
	End If
	If mActionText <> "" Then
		y = y + 16dip
		action.Initialize(Me, "action")
		action.Text = mActionText
		action.Variant = "outline"
		Dim bw As Int = Min(w - 48dip, 220dip)
		action.AddToParent(mBase, (w - bw) / 2, y - 4dip, bw, 48dip)
	End If
	MUNative.SetContentDescription(mBase, summary)
End Sub

Private Sub action_Click
	MUKit.Raise0(mCallback, mEventName, "_ActionClick")
End Sub
#if B4J
Private Sub action_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then action_Click
End Sub
#end if

Public Sub ApplyTheme
	Rebuild
End Sub

Public Sub setIcon (Value As String)
	mIcon = Value
	Rebuild
End Sub

Public Sub getIcon As String
	Return mIcon
End Sub

Public Sub setTitle (Value As String)
	mTitle = Value
	Rebuild
End Sub

Public Sub getTitle As String
	Return mTitle
End Sub

Public Sub setDescription (Value As String)
	mDescriptionText = Value
	Rebuild
End Sub

Public Sub getDescription As String
	Return mDescriptionText
End Sub

'Text of the button under the explanation. Leave it empty for no button.
Public Sub setActionText (Value As String)
	mActionText = Value
	Rebuild
End Sub

Public Sub getActionText As String
	Return mActionText
End Sub

Public Sub setBordered (Value As Boolean)
	mBordered = Value
	Rebuild
End Sub

Public Sub getBordered As Boolean
	Return mBordered
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
