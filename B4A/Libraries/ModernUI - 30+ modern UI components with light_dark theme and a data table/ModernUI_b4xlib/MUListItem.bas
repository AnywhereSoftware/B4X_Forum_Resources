B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Title, DisplayName: Title, FieldType: String, DefaultValue: Title
#DesignerProperty: Key: Subtitle, DisplayName: Subtitle, FieldType: String, DefaultValue:
#DesignerProperty: Key: Icon, DisplayName: Icon (name from MUIcons), FieldType: String, DefaultValue:
#DesignerProperty: Key: Avatar, DisplayName: Avatar (name, for the initials), FieldType: String, DefaultValue:
#DesignerProperty: Key: Trailing, DisplayName: Trailing text, FieldType: String, DefaultValue:
#DesignerProperty: Key: ShowChevron, DisplayName: Show chevron, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Divider, DisplayName: Divider, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Clickable, DisplayName: Clickable, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Padding, DisplayName: Side padding (dip), FieldType: Int, DefaultValue: 0
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: Click

'ModernUI list item (ReUI "item"): a row with an optional icon or avatar, a title, a subtitle, a
'trailing text and a chevron. Stack them in an MUStack (Gap 0) or inside an MUCard to make a list.
'Height: 56dip with a title, 72dip with a subtitle (PreferredHeight tells you which). Padding adds space
'at both sides (0 by default, so a list lines up with the rest of the page; use 16dip for an edge-to-edge list).
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private iconBox, iconView, titleView, subtitleView, trailingView, chevronView, line, touch As B4XView
	Private avatarView As MUAvatar
	Private mTitle As String = "Title"
	Private mSubtitle, mIcon, mAvatar, mTrailing As String
	Private mChevron As Boolean
	Private mDivider As Boolean = True
	Private mClickable As Boolean = True
	Private mEnabled As Boolean = True
	Private mDisposed As Boolean
	Private mPad As Int
	Private Const GAP As Int = 12dip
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
	mTitle = Props.GetDefault("Title", mTitle)
	mSubtitle = Props.GetDefault("Subtitle", mSubtitle)
	mIcon = Props.GetDefault("Icon", mIcon)
	mAvatar = Props.GetDefault("Avatar", mAvatar)
	mTrailing = Props.GetDefault("Trailing", mTrailing)
	mChevron = Props.GetDefault("ShowChevron", mChevron)
	mDivider = Props.GetDefault("Divider", mDivider)
	mClickable = Props.GetDefault("Clickable", mClickable)
	If Props.ContainsKey("Padding") Then mPad = DipToCurrent(Props.Get("Padding"))
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	iconBox = xui.CreatePanel("")
	Dim iv As ImageView
	iv.Initialize("")
	iconView = iv
	iconBox.AddView(iconView, 0, 0, 1dip, 1dip)
	titleView = NewLabel
	subtitleView = NewLabel
	trailingView = NewLabel
	trailingView.SetTextAlignment("CENTER", "RIGHT")
	Dim cv As ImageView
	cv.Initialize("")
	chevronView = cv
	line = xui.CreatePanel("")
	touch = xui.CreatePanel("touch")
	touch.Color = xui.Color_Transparent
	mBase.AddView(line, 0, 0, 1dip, 1dip)
	mBase.AddView(iconBox, 0, 0, 1dip, 1dip)
	mBase.AddView(titleView, 0, 0, 1dip, 1dip)
	mBase.AddView(subtitleView, 0, 0, 1dip, 1dip)
	mBase.AddView(trailingView, 0, 0, 1dip, 1dip)
	mBase.AddView(chevronView, 0, 0, 1dip, 1dip)
	mBase.AddView(touch, 0, 0, 1dip, 1dip)
	ApplyTheme
End Sub

Private Sub NewLabel As B4XView
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.SetTextAlignment("CENTER", "LEFT")
	MUNative.SetSingleLineEllipsis(x)
	Return x
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

'56dip, or 72dip when there is a subtitle.
Public Sub PreferredHeight As Int
	If mSubtitle <> "" Then Return 72dip
	Return 56dip
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If touch.IsInitialized = False Then Return
	Dim x As Int = mPad
	If mIcon <> "" Then
		iconBox.Visible = True
		iconBox.SetLayoutAnimated(0, x, (Height - 36dip) / 2, 36dip, 36dip)
		iconView.SetLayoutAnimated(0, 8dip, 8dip, 20dip, 20dip)
		x = x + 36dip + GAP
	Else
		iconBox.Visible = False
	End If
	If avatarView.IsInitialized Then
		avatarView.mBase.SetLayoutAnimated(0, x, (Height - 40dip) / 2, 40dip, 40dip)
		avatarView.Base_Resize(40dip, 40dip)
		x = x + 40dip + GAP
	End If
	Dim right As Int = Width - mPad
	chevronView.Visible = mChevron
	If mChevron Then
		chevronView.SetLayoutAnimated(0, right - 16dip, (Height - 16dip) / 2, 16dip, 16dip)
		right = right - 16dip - 8dip
	End If
	trailingView.Visible = mTrailing <> ""
	If mTrailing <> "" Then
		Dim tw As Int = Min(MUNative.MeasureText(trailingView) + 4dip, Max(1dip, (right - x) / 2))
		trailingView.SetLayoutAnimated(0, right - tw, 0, tw, Height)
		right = right - tw - GAP
	End If
	Dim textWidth As Int = Max(1dip, right - x)
	subtitleView.Visible = mSubtitle <> ""
	If mSubtitle <> "" Then
		Dim top As Int = (Height - 40dip) / 2
		titleView.SetLayoutAnimated(0, x, top, textWidth, 22dip)
		subtitleView.SetLayoutAnimated(0, x, top + 22dip, textWidth, 18dip)
	Else
		titleView.SetLayoutAnimated(0, x, 0, textWidth, Height)
	End If
	line.Visible = mDivider
	line.SetLayoutAnimated(0, 0, Height - 1dip, Width, 1dip)
	touch.SetLayoutAnimated(0, 0, 0, Width, Height)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	If mAvatar <> "" And avatarView.IsInitialized = False Then
		avatarView.Initialize(Me, "")
		avatarView.AddToParent(mBase, 0, 0, 40dip, 40dip)
		touch.RemoveViewFromParent
		mBase.AddView(touch, 0, 0, mBase.Width, mBase.Height)
	End If
	If avatarView.IsInitialized Then avatarView.Name = mAvatar
	iconBox.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, MUTheme.ControlRadius)
	If mIcon <> "" Then
		Dim bmp As B4XBitmap = MUIcons.Render(mIcon, 20dip, MUTheme.GetColor(MUTheme.FOREGROUND), 2)
		If bmp.IsInitialized Then iconView.SetBitmap(bmp)
	End If
	MUNative.SetDecorative(iconBox)
	titleView.Font = MUTheme.Font(14, 500)
	titleView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	titleView.Text = mTitle
	subtitleView.Font = MUTheme.Font(12, 400)
	subtitleView.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	subtitleView.Text = mSubtitle
	trailingView.Font = MUTheme.Font(14, 400)
	trailingView.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	trailingView.Text = mTrailing
	Dim chevron As B4XBitmap = MUIcons.Render("chevron-right", 16dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 2)
	If chevron.IsInitialized Then chevronView.SetBitmap(chevron)
	MUNative.SetDecorative(chevronView)
	line.Color = MUTheme.GetColor(MUTheme.BORDER)
	If mClickable Then
		MUNative.SetRipple(touch, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.06), 0, 0)
		touch.Visible = True
		touch.Enabled = mEnabled
		Dim description As String = mTitle
		If mSubtitle <> "" Then description = description & ", " & mSubtitle
		If mTrailing <> "" Then description = description & ", " & mTrailing
		MUNative.SetContentDescription(touch, description)
	Else
		touch.Visible = False
	End If
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	Layout(mBase.Width, mBase.Height)
End Sub

Private Sub touch_Click
	If mDisposed Or mEnabled = False Or mClickable = False Then Return
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_Click", 0) Then
		CallSub(mCallback, mEventName & "_Click")
	End If
End Sub
#if B4J
Private Sub touch_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then touch_Click
End Sub
#end if

Public Sub setTitle (Value As String)
	mTitle = Value
	ApplyTheme
End Sub

Public Sub getTitle As String
	Return mTitle
End Sub

Public Sub setSubtitle (Value As String)
	mSubtitle = Value
	ApplyTheme
End Sub

Public Sub getSubtitle As String
	Return mSubtitle
End Sub

'Name of an icon of MUIcons, shown in a muted square before the text.
Public Sub setIcon (Value As String)
	mIcon = Value
	ApplyTheme
End Sub

Public Sub getIcon As String
	Return mIcon
End Sub

'A name whose initials are shown in a round avatar before the text.
Public Sub setAvatar (Value As String)
	mAvatar = Value
	ApplyTheme
End Sub

Public Sub getAvatar As String
	Return mAvatar
End Sub

Public Sub setTrailing (Value As String)
	mTrailing = Value
	ApplyTheme
End Sub

Public Sub getTrailing As String
	Return mTrailing
End Sub

Public Sub setShowChevron (Value As Boolean)
	mChevron = Value
	ApplyTheme
End Sub

Public Sub getShowChevron As Boolean
	Return mChevron
End Sub

Public Sub setDivider (Value As Boolean)
	mDivider = Value
	ApplyTheme
End Sub

Public Sub getDivider As Boolean
	Return mDivider
End Sub

'False makes the row plain content: no ripple, no Click.
Public Sub setClickable (Value As Boolean)
	mClickable = Value
	ApplyTheme
End Sub

Public Sub getClickable As Boolean
	Return mClickable
End Sub

'Space at both sides of the row in pixels (use dip). 0 by default.
Public Sub setPadding (Value As Int)
	mPad = Max(0, Value)
	If mBase.IsInitialized Then Layout(mBase.Width, mBase.Height)
End Sub

Public Sub getPadding As Int
	Return mPad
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
	If avatarView.IsInitialized Then avatarView.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
