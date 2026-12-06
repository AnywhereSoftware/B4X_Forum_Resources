B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Name, DisplayName: Name, FieldType: String, DefaultValue: circle
#DesignerProperty: Key: Tone, DisplayName: Tone, FieldType: String, DefaultValue: default, List: default|muted|primary|success|info|warning|destructive
#DesignerProperty: Key: StrokeWidth, DisplayName: Stroke width, FieldType: Float, DefaultValue: 2

'ModernUI icon: one of the icons of MUIcons drawn in a theme color (or yours). The icon fills the
'smaller side of the base view; 16, 20 and 24 dip are the usual sizes. It is decorative (hidden from
'screen readers) unless you set a ContentDescription. See MUIcons for the list and for Register.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private picture As B4XView
	Private mName As String = "circle"
	Private mTone As String = "default"
	Private mColor As Int
	Private mStroke As Float = 2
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
	mName = Props.GetDefault("Name", mName)
	mTone = NormalizeTone(Props.GetDefault("Tone", mTone))
	mStroke = Props.GetDefault("StrokeWidth", mStroke)
	mBase.Color = xui.Color_Transparent
	Dim iv As ImageView
	iv.Initialize("")
	picture = iv
	mBase.AddView(picture, 0, 0, 1dip, 1dip)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	ApplyTheme
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim d As Int = Min(mBase.Width, mBase.Height)
	If d < 1 Then Return
	picture.SetLayoutAnimated(0, (mBase.Width - d) / 2, (mBase.Height - d) / 2, d, d)
	Dim bmp As B4XBitmap = MUIcons.Render(mName, d, CurrentColor, mStroke)
	If bmp.IsInitialized Then picture.SetBitmap(bmp)
	If mDescription = "" Then
		MUNative.SetDecorative(mBase)
		MUNative.SetDecorative(picture)
	Else
		MUNative.SetContentDescription(picture, mDescription)
	End If
End Sub

Private Sub CurrentColor As Int
	If mColor <> 0 Then Return mColor
	Select mTone
		Case "muted"
			Return MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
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

Private Sub NormalizeTone (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "default", "muted", "primary", "success", "info", "warning", "destructive"
			Return v
	End Select
	Log("MUIcon: unknown Tone '" & Value & "', using default.")
	Return "default"
End Sub

Public Sub setName (Value As String)
	mName = Value
	ApplyTheme
End Sub

Public Sub getName As String
	Return mName
End Sub

'default (foreground), muted, primary, success, info, warning or destructive.
Public Sub setTone (Value As String)
	mTone = NormalizeTone(Value)
	ApplyTheme
End Sub

Public Sub getTone As String
	Return mTone
End Sub

'An explicit color. 0 goes back to the tone.
Public Sub setColor (Value As Int)
	mColor = Value
	ApplyTheme
End Sub

Public Sub getColor As Int
	Return mColor
End Sub

'Line thickness on the 24 grid. 2 is the default; 1.5 is lighter.
Public Sub setStrokeWidth (Value As Float)
	mStroke = Max(0.5, Value)
	ApplyTheme
End Sub

Public Sub getStrokeWidth As Float
	Return mStroke
End Sub

'Setting it makes the icon visible to screen readers with that text.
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
