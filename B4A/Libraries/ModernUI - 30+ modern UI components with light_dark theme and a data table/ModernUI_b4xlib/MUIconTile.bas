B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Icon, DisplayName: Icon (name from MUIcons), FieldType: String, DefaultValue: star
#DesignerProperty: Key: Tone, DisplayName: Tone, FieldType: String, DefaultValue: neutral, List: neutral|primary|success|info|warning|destructive
#DesignerProperty: Key: Variant, DisplayName: Variant, FieldType: String, DefaultValue: soft, List: soft|solid|outline
#DesignerProperty: Key: Size, DisplayName: Size, FieldType: String, DefaultValue: md, List: sm|md|lg
#DesignerProperty: Key: Shape, DisplayName: Shape, FieldType: String, DefaultValue: square, List: square|circle

'ModernUI icon tile: an icon on a rounded square (or a circle) in a tone. Soft is a tinted fill, solid is a
'strong fill and outline is a border. For list rows, feature cards and empty states. It is decorative by
'default; set ContentDescription when the icon carries meaning.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private body, iconView As B4XView
	Private mIcon As String = "star"
	Private mTone As String = "neutral"
	Private mVariant As String = "soft"
	Private mSize As String = "md"
	Private mShape As String = "square"
	Private mDescription As String
	Private mDisposed As Boolean
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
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
	mTone = NormalizeTone(Props.GetDefault("Tone", mTone))
	mVariant = NormalizeChoice("Variant", Props.GetDefault("Variant", mVariant), Array As String("soft", "solid", "outline"), "soft")
	mSize = NormalizeChoice("Size", Props.GetDefault("Size", mSize), Array As String("sm", "md", "lg"), "md")
	mShape = NormalizeChoice("Shape", Props.GetDefault("Shape", mShape), Array As String("square", "circle"), "square")
	mBase.Color = xui.Color_Transparent
	body = xui.CreatePanel("")
	Dim iv As ImageView
	iv.Initialize("")
	iconView = iv
	mBase.AddView(body, 0, 0, 1dip, 1dip)
	mBase.AddView(iconView, 0, 0, 1dip, 1dip)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

'Side of the tile in pixels for the current Size: 32, 40 or 48 dip.
Public Sub PreferredSize As Int
	Select mSize
		Case "sm"
			Return 32dip
		Case "lg"
			Return 48dip
	End Select
	Return 40dip
End Sub

Private Sub IconPx As Int
	Select mSize
		Case "sm"
			Return 16dip
		Case "lg"
			Return 24dip
	End Select
	Return 20dip
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If body.IsInitialized = False Then Return
	Dim side As Int = Min(Min(Width, Height), PreferredSize)
	Dim left As Int = (Width - side) / 2
	Dim top As Int = (Height - side) / 2
	body.SetLayoutAnimated(0, left, top, side, side)
	Dim ip As Int = IconPx
	iconView.SetLayoutAnimated(0, left + (side - ip) / 2, top + (side - ip) / 2, ip, ip)
End Sub

Private Sub ToneRole (Tone As String) As Int
	Select Tone
		Case "primary"
			Return MUTheme.PRIMARY
		Case "success"
			Return MUTheme.SUCCESS
		Case "info"
			Return MUTheme.INFO
		Case "warning"
			Return MUTheme.WARNING
		Case "destructive"
			Return MUTheme.DESTRUCTIVE
	End Select
	Return MUTheme.MUTED
End Sub

Private Sub ToneText (Tone As String) As Int
	Select Tone
		Case "primary"
			Return MUTheme.GetColor(MUTheme.PRIMARY)
		Case "success"
			Return MUTheme.GetColor(MUTheme.SUCCESS_TEXT)
		Case "info"
			Return MUTheme.GetColor(MUTheme.INFO_TEXT)
		Case "warning"
			Return MUTheme.GetColor(MUTheme.WARNING_TEXT)
		Case "destructive"
			Return MUTheme.GetColor(MUTheme.DESTRUCTIVE_TEXT)
	End Select
	Return MUTheme.GetColor(MUTheme.FOREGROUND)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim side As Int = PreferredSize
	Dim radius As Int = MUTheme.ControlRadius + 2dip
	If mShape = "circle" Then radius = side / 2
	Dim fill As Int
	Dim stroke As Int = 0
	Dim strokeW As Int = 0
	Dim fg As Int
	Select mVariant
		Case "solid"
			fill = MUTheme.GetColor(ToneRole(mTone))
			If mTone = "neutral" Then fill = MUTheme.GetColor(MUTheme.PRIMARY)
			fg = MUTheme.GetColor(MUTheme.PRIMARY_FOREGROUND)
			If MUTheme.Contrast(xui.Color_White, fill) > MUTheme.Contrast(xui.Color_Black, fill) Then fg = xui.Color_White Else fg = xui.Color_Black
		Case "outline"
			fill = MUTheme.GetColor(MUTheme.BACKGROUND)
			stroke = MUTheme.GetColor(MUTheme.BORDER)
			strokeW = 1dip
			fg = ToneText(mTone)
		Case Else
			If mTone = "neutral" Then
				fill = MUTheme.GetColor(MUTheme.MUTED)
			Else
				fill = MUTheme.Tint(ToneRole(mTone), MUTheme.BACKGROUND)
			End If
			fg = ToneText(mTone)
	End Select
	body.SetColorAndBorder(fill, strokeW, stroke, radius)
	Dim bmp As B4XBitmap = MUIcons.Render(mIcon, IconPx, fg, 2)
	If bmp.IsInitialized Then iconView.SetBitmap(bmp)
	If mDescription = "" Then
		MUNative.SetDecorative(mBase)
		MUNative.SetDecorative(iconView)
	Else
		MUNative.SetContentDescription(mBase, mDescription)
	End If
	Layout(mBase.Width, mBase.Height)
End Sub

Private Sub NormalizeTone (Value As String) As String
	Return NormalizeChoice("Tone", Value, Array As String("neutral", "primary", "success", "info", "warning", "destructive"), "neutral")
End Sub

Private Sub NormalizeChoice (Name As String, Value As String, Allowed() As String, Fallback As String) As String
	Dim v As String = Value.ToLowerCase
	For Each a As String In Allowed
		If a = v Then Return v
	Next
	Log("MUIconTile: unknown " & Name & " '" & Value & "', using " & Fallback & ".")
	Return Fallback
End Sub

Public Sub setIcon (Value As String)
	mIcon = Value
	ApplyTheme
End Sub

Public Sub getIcon As String
	Return mIcon
End Sub

Public Sub setTone (Value As String)
	mTone = NormalizeTone(Value)
	ApplyTheme
End Sub

Public Sub getTone As String
	Return mTone
End Sub

Public Sub setVariant (Value As String)
	mVariant = NormalizeChoice("Variant", Value, Array As String("soft", "solid", "outline"), "soft")
	ApplyTheme
End Sub

Public Sub getVariant As String
	Return mVariant
End Sub

Public Sub setSize (Value As String)
	mSize = NormalizeChoice("Size", Value, Array As String("sm", "md", "lg"), "md")
	ApplyTheme
End Sub

Public Sub getSize As String
	Return mSize
End Sub

Public Sub setShape (Value As String)
	mShape = NormalizeChoice("Shape", Value, Array As String("square", "circle"), "square")
	ApplyTheme
End Sub

Public Sub getShape As String
	Return mShape
End Sub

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
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
