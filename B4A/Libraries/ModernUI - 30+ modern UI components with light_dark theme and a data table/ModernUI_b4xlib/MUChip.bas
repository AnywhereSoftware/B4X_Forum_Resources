B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Text, DisplayName: Text, FieldType: String, DefaultValue: Chip
#DesignerProperty: Key: Icon, DisplayName: Icon (name from MUIcons), FieldType: String, DefaultValue:
#DesignerProperty: Key: Variant, DisplayName: Variant, FieldType: String, DefaultValue: outline, List: outline|soft
#DesignerProperty: Key: Selectable, DisplayName: Selectable, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Selected, DisplayName: Selected, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Closable, DisplayName: Closable, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: Click
#Event: SelectedChanged (Selected As Boolean)
#Event: Closed

'ModernUI chip: a 32dip pill with a label, an optional icon and an optional remove button. As a filter
'(Selectable) a tap toggles it and it turns primary; as a tag (Variant soft, Closable) it shows a cross
'that raises Closed. The base view should be at least 44dip high so both areas are easy to hit.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private body, labelView, iconView, closeIcon, touch, closeTouch As B4XView
	Private mText As String = "Chip"
	Private mIcon As String
	Private mVariant As String = "outline"
	Private mSelectable As Boolean
	Private mSelected As Boolean
	Private mClosable As Boolean
	Private mEnabled As Boolean = True
	Private mDescription As String
	Private mRemoveText As String = "Remove"
	Private mDisposed As Boolean
	Private Const CHIP_H As Int = 32dip
	Private Const CLOSE_W As Int = 32dip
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
	mText = Props.GetDefault("Text", mText)
	mIcon = Props.GetDefault("Icon", mIcon)
	mVariant = NormalizeVariant(Props.GetDefault("Variant", mVariant))
	mSelectable = Props.GetDefault("Selectable", mSelectable)
	mSelected = Props.GetDefault("Selected", mSelected)
	mClosable = Props.GetDefault("Closable", mClosable)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	body = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	labelView = l
	labelView.SetTextAlignment("CENTER", "LEFT")
	MUNative.SetSingleLineEllipsis(labelView)
	MUNative.SetDecorative(labelView)
	Dim iv1, iv2 As ImageView
	iv1.Initialize("")
	iv2.Initialize("")
	iconView = iv1
	closeIcon = iv2
	MUNative.SetDecorative(iconView)
	MUNative.SetDecorative(closeIcon)
	touch = xui.CreatePanel("touch")
	touch.Color = xui.Color_Transparent
	closeTouch = xui.CreatePanel("close")
	closeTouch.Color = xui.Color_Transparent
	mBase.AddView(body, 0, 0, 1dip, 1dip)
	mBase.AddView(iconView, 0, 0, 1dip, 1dip)
	mBase.AddView(labelView, 0, 0, 1dip, 1dip)
	mBase.AddView(closeIcon, 0, 0, 1dip, 1dip)
	mBase.AddView(touch, 0, 0, 1dip, 1dip)
	mBase.AddView(closeTouch, 0, 0, 1dip, 1dip)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub MeasureLabel As Int
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Font = MUTheme.Font(13, 500)
	x.Text = mText
	Return MUNative.MeasureText(x)
End Sub

'Width in pixels that fits the icon, the text and the cross.
Public Sub PreferredWidth As Int
	Dim w As Int = MeasureLabel + 2dip
	If mIcon <> "" Then w = w + 16dip + 6dip + 10dip Else w = w + 12dip
	If mClosable Then w = w + CLOSE_W + 8dip Else w = w + 12dip
	Return w
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If body.IsInitialized = False Then Return
	Dim top As Int = (Height - CHIP_H) / 2
	body.SetLayoutAnimated(0, 0, top, Width, CHIP_H)
	Dim x As Int = 12dip
	If mIcon <> "" Then
		x = 10dip
		iconView.SetLayoutAnimated(0, x, top + (CHIP_H - 16dip) / 2, 16dip, 16dip)
		x = x + 16dip + 6dip
	End If
	Dim right As Int = Width - 12dip
	If mClosable Then right = Width - CLOSE_W + 2dip
	labelView.SetLayoutAnimated(0, x, top, Max(1dip, right - x), CHIP_H)
	If mClosable Then
		closeIcon.SetLayoutAnimated(0, Width - CLOSE_W + (CLOSE_W - 14dip) / 2 - 4dip, top + (CHIP_H - 14dip) / 2, 14dip, 14dip)
		closeTouch.SetLayoutAnimated(0, Width - CLOSE_W - 4dip, 0, CLOSE_W + 4dip, Height)
		touch.SetLayoutAnimated(0, 0, 0, Width - CLOSE_W - 4dip, Height)
	Else
		closeTouch.SetLayoutAnimated(0, 0, 0, 1dip, 1dip)
		touch.SetLayoutAnimated(0, 0, 0, Width, Height)
	End If
	closeIcon.Visible = mClosable
	closeTouch.Visible = mClosable
	iconView.Visible = mIcon <> ""
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim fill As Int = MUTheme.GetColor(MUTheme.BACKGROUND)
	Dim stroke As Int = MUTheme.GetColor(MUTheme.CONTROL)
	Dim strokeW As Int = 1dip
	Dim txt As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	If mSelected Then
		fill = MUTheme.GetColor(MUTheme.PRIMARY)
		stroke = fill
		txt = MUTheme.GetColor(MUTheme.PRIMARY_FOREGROUND)
	Else If mVariant = "soft" Then
		fill = MUTheme.GetColor(MUTheme.MUTED)
		strokeW = 0
	End If
	body.SetColorAndBorder(fill, strokeW, stroke, CHIP_H / 2)
	labelView.Font = MUTheme.Font(13, 500)
	labelView.TextColor = txt
	labelView.Text = mText
	If mIcon <> "" Then
		Dim bi As B4XBitmap = MUIcons.Render(mIcon, 16dip, txt, 2)
		If bi.IsInitialized Then iconView.SetBitmap(bi)
	End If
	If mClosable Then
		Dim bc As B4XBitmap = MUIcons.Render("x", 14dip, txt, 2.2)
		If bc.IsInitialized Then closeIcon.SetBitmap(bc)
	End If
	Dim ripple As Int = MUTheme.WithAlpha(txt, 0.12)
	Dim insetY As Int = Max(0, (mBase.Height - CHIP_H) / 2)
	MUNative.SetRipple2(touch, ripple, CHIP_H / 2, 0, insetY)
	MUNative.SetRipple2(closeTouch, ripple, CHIP_H / 2, 0, insetY)
	touch.Enabled = mEnabled
	closeTouch.Enabled = mEnabled
	Dim say As String = mDescription
	If say = "" Then say = mText
	MUNative.SetContentDescription(touch, say)
	MUNative.SetSelected(touch, mSelected)
	MUNative.SetContentDescription(closeTouch, mRemoveText & " " & mText)
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	Layout(mBase.Width, mBase.Height)
End Sub

Private Sub touch_Click
	If mDisposed Or mEnabled = False Then Return
	If mSelectable Then
		mSelected = Not(mSelected)
		ApplyTheme
		MUKit.Raise1(mCallback, mEventName, "_SelectedChanged", mSelected)
	End If
	MUKit.Raise0(mCallback, mEventName, "_Click")
End Sub
#if B4J
Private Sub touch_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then touch_Click
End Sub
#end if

Private Sub close_Click
	If mDisposed Or mEnabled = False Then Return
	MUKit.Raise0(mCallback, mEventName, "_Closed")
End Sub
#if B4J
Private Sub close_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then close_Click
End Sub
#end if

Private Sub NormalizeVariant (Value As String) As String
	Dim v As String = Value.ToLowerCase
	If v = "outline" Or v = "soft" Then Return v
	Log("MUChip: unknown Variant '" & Value & "', using outline.")
	Return "outline"
End Sub

Public Sub setText (Value As String)
	mText = Value
	ApplyTheme
End Sub

Public Sub getText As String
	Return mText
End Sub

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

Public Sub setSelectable (Value As Boolean)
	mSelectable = Value
End Sub

Public Sub getSelectable As Boolean
	Return mSelectable
End Sub

'Changing it by code does not raise SelectedChanged.
Public Sub setSelected (Value As Boolean)
	mSelected = Value
	ApplyTheme
End Sub

Public Sub getSelected As Boolean
	Return mSelected
End Sub

Public Sub setClosable (Value As Boolean)
	mClosable = Value
	ApplyTheme
End Sub

Public Sub getClosable As Boolean
	Return mClosable
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

'The word a screen reader puts before the name on the remove button ("Remove Design").
Public Sub setRemoveText (Value As String)
	mRemoveText = Value
	ApplyTheme
End Sub

Public Sub getRemoveText As String
	Return mRemoveText
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
