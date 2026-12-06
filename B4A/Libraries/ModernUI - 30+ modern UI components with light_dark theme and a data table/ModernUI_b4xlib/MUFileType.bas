B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: FileName, DisplayName: File name or extension, FieldType: String, DefaultValue: report.pdf
#DesignerProperty: Key: Size, DisplayName: Size, FieldType: String, DefaultValue: md, List: sm|md|lg

'ModernUI file type: a file icon in the color of its family (documents blue, spreadsheets green, slides
'orange, PDF red, archives amber, images violet, audio pink, video teal, code slate) with the extension
'underneath. Give it a file name ("budget.xlsx"), a path, a URL or just the extension ("zip"). It is
'decorative unless ContentDescription is set.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private body, iconView, extView As B4XView
	Private mName As String = "report.pdf"
	Private mSize As String = "md"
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
	mName = Props.GetDefault("FileName", mName)
	mSize = NormalizeSize(Props.GetDefault("Size", mSize))
	mBase.Color = xui.Color_Transparent
	body = xui.CreatePanel("")
	Dim iv As ImageView
	iv.Initialize("")
	iconView = iv
	Dim l As Label
	l.Initialize("")
	extView = l
	extView.SetTextAlignment("CENTER", "CENTER")
	mBase.AddView(body, 0, 0, 1dip, 1dip)
	mBase.AddView(iconView, 0, 0, 1dip, 1dip)
	mBase.AddView(extView, 0, 0, 1dip, 1dip)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

'Width and height in pixels of the tile for the current Size: 32 x 40, 40 x 48 or 56 x 68 dip.
Public Sub PreferredWidth As Int
	Select mSize
		Case "sm"
			Return 32dip
		Case "lg"
			Return 56dip
	End Select
	Return 40dip
End Sub

Public Sub PreferredHeight As Int
	Select mSize
		Case "sm"
			Return 40dip
		Case "lg"
			Return 68dip
	End Select
	Return 48dip
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If body.IsInitialized = False Then Return
	Dim w As Int = PreferredWidth
	Dim h As Int = PreferredHeight
	Dim left As Int = (Width - w) / 2
	Dim top As Int = (Height - h) / 2
	body.SetLayoutAnimated(0, left, top, w, h)
	Dim ip As Int = w * 0.5
	iconView.SetLayoutAnimated(0, left + (w - ip) / 2, top + h * 0.12, ip, ip)
	extView.SetLayoutAnimated(0, left, top + h * 0.58, w, h * 0.34)
End Sub

'The extension in lowercase, taken from a name, a path or a URL ("report.PDF?x=1" gives "pdf").
Private Sub ExtensionOf (Name As String) As String
	Dim s As String = Name.Trim
	Dim q As Int = s.IndexOf("?")
	If q >= 0 Then s = s.SubString2(0, q)
	Dim h As Int = s.IndexOf("#")
	If h >= 0 Then s = s.SubString2(0, h)
	Dim dot As Int = s.LastIndexOf(".")
	If dot >= 0 Then s = s.SubString(dot + 1)
	Return s.ToLowerCase
End Sub

'Hue of the family of an extension, in degrees; -1 for a file we do not know (neutral).
Private Sub FamilyHue (Ext As String) As Int
	Select Ext
		Case "pdf"
			Return 0
		Case "doc", "docx", "odt", "rtf", "txt", "md", "pages"
			Return 215
		Case "xls", "xlsx", "csv", "ods", "numbers"
			Return 145
		Case "ppt", "pptx", "odp", "key"
			Return 24
		Case "zip", "rar", "7z", "tar", "gz", "apk", "jar"
			Return 42
		Case "png", "jpg", "jpeg", "gif", "webp", "svg", "bmp", "heic"
			Return 270
		Case "mp3", "wav", "ogg", "flac", "m4a", "aac"
			Return 330
		Case "mp4", "mov", "avi", "mkv", "webm", "m4v"
			Return 180
		Case "js", "ts", "py", "java", "kt", "b4a", "b4x", "bas", "html", "css", "json", "xml", "sql", "sh", "c", "cs", "go", "rs"
			Return 220
	End Select
	Return -1
End Sub

Private Sub HslColor (Hue As Int, Saturation As Float, Lightness As Float) As Int
	Dim c As Float = (1 - Abs(2 * Lightness - 1)) * Saturation
	Dim hp As Float = Hue / 60
	Dim x As Float = c * (1 - Abs((hp Mod 2) - 1))
	Dim r, g, b As Float
	Select Floor(hp)
		Case 0
			r = c : g = x
		Case 1
			r = x : g = c
		Case 2
			g = c : b = x
		Case 3
			g = x : b = c
		Case 4
			r = x : b = c
		Case Else
			r = c : b = x
	End Select
	Dim m As Float = Lightness - c / 2
	Return xui.Color_RGB(255 * (r + m), 255 * (g + m), 255 * (b + m))
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim ext As String = ExtensionOf(mName)
	Dim hue As Int = FamilyHue(ext)
	Dim bg As Int = MUTheme.GetColor(MUTheme.BACKGROUND)
	Dim fill As Int
	Dim fg As Int
	If hue < 0 Then
		fill = MUTheme.GetColor(MUTheme.MUTED)
		fg = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Else
		fg = HslColor(hue, 0.7, IIfFloat(MUTheme.IsDark, 0.7, 0.34))
		fill = MUTheme.Blend(HslColor(hue, 0.75, 0.55), bg, IIfFloat(MUTheme.IsDark, 0.2, 0.13))
		'Keep the icon and the extension readable on the tint.
		Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
		Dim guard As Int = 0
		Do While MUTheme.Contrast(fg, fill) < 4.5 And guard < 10
			fg = MUTheme.Blend(fore, fg, 0.3)
			guard = guard + 1
		Loop
	End If
	Dim radius As Int = Min(8dip, MUTheme.ControlRadius + 2dip)
	body.SetColorAndBorder(fill, 1dip, MUTheme.Blend(fg, fill, 0.25), radius)
	Dim bmp As B4XBitmap = MUIcons.Render("file", PreferredWidth * 0.5, fg, 2)
	If bmp.IsInitialized Then iconView.SetBitmap(bmp)
	Dim label As String = ext.ToUpperCase
	If label.Length > 4 Then label = label.SubString2(0, 4)
	extView.Font = MUTheme.Font(IIfFloat(mSize = "sm", 8, IIfFloat(mSize = "lg", 11, 9)), 700)
	extView.TextColor = fg
	extView.Text = label
	MUNative.SetSingleLineEllipsis(extView)
	If mDescription = "" Then
		MUNative.SetDecorative(mBase)
		MUNative.SetDecorative(iconView)
		MUNative.SetDecorative(extView)
	Else
		MUNative.SetContentDescription(mBase, mDescription)
	End If
	Layout(mBase.Width, mBase.Height)
End Sub

Private Sub IIfFloat (Condition As Boolean, Yes As Float, No As Float) As Float
	If Condition Then Return Yes
	Return No
End Sub

Private Sub NormalizeSize (Value As String) As String
	Dim v As String = Value.ToLowerCase
	If v = "sm" Or v = "md" Or v = "lg" Then Return v
	Log("MUFileType: unknown Size '" & Value & "', using md.")
	Return "md"
End Sub

Public Sub setFileName (Value As String)
	mName = Value
	ApplyTheme
End Sub

Public Sub getFileName As String
	Return mName
End Sub

Public Sub setSize (Value As String)
	mSize = NormalizeSize(Value)
	ApplyTheme
End Sub

Public Sub getSize As String
	Return mSize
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
