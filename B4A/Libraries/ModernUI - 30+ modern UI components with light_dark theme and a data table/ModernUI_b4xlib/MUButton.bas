B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Text, DisplayName: Text, FieldType: String, DefaultValue: Button
#DesignerProperty: Key: Icon, DisplayName: Icon (name from MUIcons), FieldType: String, DefaultValue:
#DesignerProperty: Key: Variant, DisplayName: Variant, FieldType: String, DefaultValue: default, List: default|secondary|outline|ghost|destructive|link
#DesignerProperty: Key: Size, DisplayName: Size, FieldType: String, DefaultValue: default, List: sm|default|lg
#DesignerProperty: Key: Loading, DisplayName: Loading, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: Click

'ModernUI button (ReUI look). The base view is the hit area; the drawn body is centered in it.
'Icon puts an icon of MUIcons before the text. With an Icon and an empty Text the button is a square
'icon button: set a ContentDescription so screen readers know what it does.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private body, labelView, touch, spinner, iconView As B4XView
	Private mText As String = "Button"
	Private mIcon As String
	Private mVariant As String = "default"
	Private mSize As String = "default"
	Private mDescription As String
	Private mLoading As Boolean
	Private mEnabled As Boolean = True
	Private mRipple As Boolean
	Private mDisposed As Boolean
	Private Const ICON_SIZE As Int = 16dip
	Private Const ICON_GAP As Int = 8dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
End Sub

'Creates the button by code. Use a height of at least 48dip so the hit area is comfortable.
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
	mText = Props.GetDefault("Text", mText)
	mIcon = Props.GetDefault("Icon", mIcon)
	mVariant = NormalizeVariant(Props.GetDefault("Variant", mVariant))
	mSize = NormalizeSize(Props.GetDefault("Size", mSize))
	mLoading = Props.GetDefault("Loading", mLoading)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	body = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	labelView = l
	labelView.SetTextAlignment("CENTER", "CENTER")
	MUNative.SetSingleLineEllipsis(labelView)
	Dim iv As ImageView
	iv.Initialize("")
	iconView = iv
	iconView.Visible = False
	MUNative.SetDecorative(iconView)
	touch = xui.CreatePanel("touch")
	touch.Color = xui.Color_Transparent
	mBase.AddView(body, 0, 0, 1dip, 1dip)
	mBase.AddView(iconView, 0, 0, 1dip, 1dip)
	mBase.AddView(labelView, 0, 0, 1dip, 1dip)
	spinner = MUNative.CreateSpinner(xui.Color_White)
	If spinner.IsInitialized Then
		mBase.AddView(spinner, 0, 0, 16dip, 16dip)
		spinner.Visible = False
	End If
	mBase.AddView(touch, 0, 0, 1dip, 1dip)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub BodyHeight As Int
	Select mSize
		Case "sm"
			Return 32dip
		Case "lg"
			Return 40dip
	End Select
	Return 36dip
End Sub

Private Sub IconOnly As Boolean
	Return mIcon <> "" And mText = ""
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If body.IsInitialized = False Then Return
	Dim h As Int = Min(Height, BodyHeight)
	Dim top As Int = (Height - h) / 2
	Dim pad As Int = 12dip
	Dim bodyWidth As Int = Width
	Dim bodyLeft As Int = 0
	If IconOnly Then
		bodyWidth = Min(Width, h)
		bodyLeft = (Width - bodyWidth) / 2
	End If
	body.SetLayoutAnimated(0, bodyLeft, top, bodyWidth, h)
	Dim iconTop As Int = top + (h - ICON_SIZE) / 2
	If IconOnly Then
		iconView.SetLayoutAnimated(0, bodyLeft + (bodyWidth - ICON_SIZE) / 2, iconTop, ICON_SIZE, ICON_SIZE)
		labelView.SetLayoutAnimated(0, bodyLeft, top, 1dip, h)
	Else If mIcon <> "" Then
		'The icon and the text are centered together.
		Dim available As Int = Max(1dip, Width - 2 * pad)
		Dim groupWidth As Int = Min(available, ICON_SIZE + ICON_GAP + MUNative.MeasureText(labelView))
		Dim groupLeft As Int = (Width - groupWidth) / 2
		iconView.SetLayoutAnimated(0, groupLeft, iconTop, ICON_SIZE, ICON_SIZE)
		labelView.SetLayoutAnimated(0, groupLeft + ICON_SIZE + ICON_GAP, top, Max(1dip, groupWidth - ICON_SIZE - ICON_GAP), h)
	Else
		labelView.SetLayoutAnimated(0, pad, top, Max(1dip, Width - 2 * pad), h)
	End If
	touch.SetLayoutAnimated(0, 0, 0, Width, Height)
	If spinner.IsInitialized Then
		spinner.SetLayoutAnimated(0, (Width - 16dip) / 2, (Height - 16dip) / 2, 16dip, 16dip)
	End If
	ApplyRipple(top, bodyLeft)
End Sub

Private Sub ApplyRipple (BodyTop As Int, BodyLeft As Int)
	If touch.IsInitialized = False Then Return
	Dim corner As Float = MUTheme.ControlRadius
	mRipple = MUNative.SetRipple2(touch, MUTheme.WithAlpha(labelView.TextColor, 0.15), corner, BodyLeft, BodyTop)
End Sub

'Re-reads the theme. MUTheme.Refresh calls it for you.
Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim fill As Int = xui.Color_Transparent
	Dim stroke As Int = 0
	Dim strokeWidth As Int = 0
	Dim txt As Int
	Select mVariant
		Case "secondary"
			fill = MUTheme.GetColor(MUTheme.MUTED)
			txt = MUTheme.GetColor(MUTheme.FOREGROUND)
		Case "outline"
			fill = MUTheme.GetColor(MUTheme.BACKGROUND)
			stroke = MUTheme.GetColor(MUTheme.BORDER)
			strokeWidth = 1dip
			txt = MUTheme.GetColor(MUTheme.FOREGROUND)
		Case "ghost"
			txt = MUTheme.GetColor(MUTheme.FOREGROUND)
		Case "destructive"
			fill = MUTheme.Tint(MUTheme.DESTRUCTIVE, MUTheme.BACKGROUND)
			txt = MUTheme.GetColor(MUTheme.DESTRUCTIVE_TEXT)
		Case "link"
			txt = MUTheme.GetColor(MUTheme.PRIMARY)
		Case Else
			fill = MUTheme.GetColor(MUTheme.PRIMARY)
			txt = MUTheme.GetColor(MUTheme.PRIMARY_FOREGROUND)
	End Select
	body.SetColorAndBorder(fill, strokeWidth, stroke, MUTheme.ControlRadius)
	Dim fontSize As Float = 14
	If mSize = "sm" Then fontSize = 12
	labelView.Font = MUTheme.Font(fontSize, 500)
	labelView.TextColor = txt
	labelView.Text = mText
	If mIcon <> "" And mText <> "" Then labelView.SetTextAlignment("CENTER", "LEFT") Else labelView.SetTextAlignment("CENTER", "CENTER")
	MUNative.SetUnderline(labelView, mVariant = "link")
	labelView.Visible = Not(mLoading) And mText <> ""
	If mIcon <> "" Then
		Dim bmp As B4XBitmap = MUIcons.Render(mIcon, ICON_SIZE, txt, 2)
		If bmp.IsInitialized Then iconView.SetBitmap(bmp)
	End If
	iconView.Visible = mIcon <> "" And Not(mLoading)
	If spinner.IsInitialized Then
		MUNative.SetSpinnerColor(spinner, txt)
		spinner.Visible = mLoading
	End If
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	touch.Enabled = mEnabled And Not(mLoading)
	Dim description As String = mDescription
	If description = "" Then description = mText
	If description = "" And mIcon <> "" Then
		description = mIcon
		Log("MUButton: an icon-only button should have a ContentDescription (using '" & mIcon & "').")
	End If
	If mLoading Then description = description & ", " & MUTheme.GetLoadingText
	MUNative.SetContentDescription(touch, description)
	Layout(mBase.Width, mBase.Height)
End Sub

Private Sub touch_Click
	If mDisposed Or mLoading Or mEnabled = False Then Return
	If mRipple = False Then FlashPressed
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_Click", 0) Then
		CallSub(mCallback, mEventName & "_Click")
	End If
End Sub
#if B4J
Private Sub touch_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then touch_Click
End Sub
#end if

'Fallback feedback when the ripple could not be created.
Private Sub FlashPressed
	body.SetAlphaAnimated(MUNative.Duration(60), 0.8)
	Sleep(80)
	If mDisposed = False Then body.SetAlphaAnimated(MUNative.Duration(120), 1)
End Sub

Private Sub NormalizeVariant (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "default", "secondary", "outline", "ghost", "destructive", "link"
			Return v
	End Select
	Log("MUButton: unknown Variant '" & Value & "', using default.")
	Return "default"
End Sub

Private Sub NormalizeSize (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "sm", "default", "lg"
			Return v
	End Select
	Log("MUButton: unknown Size '" & Value & "', using default.")
	Return "default"
End Sub

Public Sub setText (Value As String)
	mText = Value
	ApplyTheme
End Sub

Public Sub getText As String
	Return mText
End Sub

'Name of an icon of MUIcons shown before the text. Empty for none. With an empty Text it is an icon button.
Public Sub setIcon (Value As String)
	mIcon = Value
	ApplyTheme
End Sub

Public Sub getIcon As String
	Return mIcon
End Sub

Public Sub setVariant (Value As String)
	mVariant = NormalizeVariant(Value)
	ApplyTheme
End Sub

Public Sub getVariant As String
	Return mVariant
End Sub

Public Sub setSize (Value As String)
	mSize = NormalizeSize(Value)
	If mBase.IsInitialized Then Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub getSize As String
	Return mSize
End Sub

Public Sub setLoading (Value As Boolean)
	mLoading = Value
	ApplyTheme
End Sub

Public Sub getLoading As Boolean
	Return mLoading
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

'Text read by TalkBack. Empty means the visible text.
Public Sub setContentDescription (Value As String)
	mDescription = Value
	ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If touch.IsInitialized Then touch.Enabled = False
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
