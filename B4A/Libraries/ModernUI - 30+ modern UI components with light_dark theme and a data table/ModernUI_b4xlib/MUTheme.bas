B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'ModernUI theme (ReUI neutral style, light and dark).
'Plain numbers only: no view or activity is referenced, so the state survives activity recreation.
'
'Quick start:
'  MUTheme.Initialize(False)          'or MUTheme.SetMode("system")
'  MUTheme.UsePreset("blue")          'optional brand color, contrast is guaranteed
'  MUTheme.Refresh(Activity)          'after changing anything while the UI is visible
Sub Process_Globals
	Public Const BACKGROUND As Int = 0
	Public Const FOREGROUND As Int = 1
	Public Const CARD As Int = 2
	Public Const MUTED As Int = 3
	Public Const MUTED_FOREGROUND As Int = 4
	Public Const PRIMARY As Int = 5
	Public Const PRIMARY_FOREGROUND As Int = 6
	Public Const DESTRUCTIVE As Int = 7
	Public Const DESTRUCTIVE_TEXT As Int = 8
	Public Const BORDER As Int = 9
	Public Const CONTROL As Int = 10
	Public Const RING As Int = 11
	Public Const SUCCESS As Int = 12
	Public Const SUCCESS_TEXT As Int = 13
	Public Const INFO As Int = 14
	Public Const INFO_TEXT As Int = 15
	Public Const WARNING As Int = 16
	Public Const WARNING_TEXT As Int = 17
	Private Const ROLE_COUNT As Int = 18
	Private xui As XUI
	Private mReady, mDark As Boolean
	Private mMode As String = "light"
	Private mRadius As String = "md"
	Private lightColors(), darkColors() As Int
	Private custom As Map
	Private mLoadingText As String = "Loading"
	Private mOnText As String = "On"
	Private mOffText As String = "Off"
	Private mRequiredText As String = "required"
	Private mExpandedText As String = "expanded"
	Private mCollapsedText As String = "collapsed"
	Private mPalette As String = "ramp"
	Private mChartSeed As Int = 0xFF3B82F6
	Private chartColors As List
End Sub

Private Sub FillBase
	lightColors = Array As Int(0xFFFFFFFF, 0xFF0A0A0A, 0xFFFFFFFF, 0xFFF5F5F5, 0xFF737373, 0xFF171717, 0xFFFAFAFA, 0xFFE7000B, 0xFF9F0712, 0xFFE5E5E5, 0xFF8A8A8A, 0xFF737373, 0xFF00BC7D, 0xFF004F3B, 0xFF8E51FF, 0xFF4D179A, 0xFFF0B100, 0xFF733E0A)
	darkColors = Array As Int(0xFF0A0A0A, 0xFFFAFAFA, 0xFF171717, 0xFF262626, 0xFFA1A1A1, 0xFFE5E5E5, 0xFF171717, 0xFFFF6467, 0xFFFF6467, 0x1AFFFFFF, 0xFF737373, 0xFF737373, 0xFF00BC7D, 0xFF00BC7D, 0xFF8E51FF, 0xFFA684FF, 0xFFF0B100, 0xFFF0B100)
End Sub

Private Sub Load
	If mReady Then Return
	mReady = True
	custom.Initialize
	chartColors.Initialize
	FillBase
End Sub

'-------------------------------------------------------------------------------------------------
' Mode
'-------------------------------------------------------------------------------------------------

'Starts the theme. Calling it is optional: without it the light theme is used.
Public Sub Initialize (Dark As Boolean)
	SetDark(Dark)
End Sub

'Mode: "light", "dark" or "system". With "system" call SyncWithSystem from Activity_Resume.
Public Sub SetMode (Mode As String)
	Load
	Select Mode.ToLowerCase
		Case "light"
			mMode = "light"
			mDark = False
		Case "dark"
			mMode = "dark"
			mDark = True
		Case "system"
			mMode = "system"
			mDark = IsSystemDark
		Case Else
			Log("MUTheme: unknown mode '" & Mode & "', use light, dark or system.")
	End Select
End Sub

Public Sub GetMode As String
	Load
	Return mMode
End Sub

Public Sub SetDark (Value As Boolean)
	If Value Then SetMode("dark") Else SetMode("light")
End Sub

Public Sub IsDark As Boolean
	Load
	Return mDark
End Sub

'True when the system is in night mode. The app decides whether to follow it.
Public Sub IsSystemDark As Boolean
#if B4A
	Try
		Dim ctxt As JavaObject
		ctxt.InitializeContext
		Dim res As JavaObject = ctxt.RunMethod("getResources", Null)
		Dim cfg As JavaObject = res.RunMethod("getConfiguration", Null)
		Dim uiMode As Int = cfg.GetField("uiMode")
		Return Bit.And(uiMode, 0x30) = 0x20
	Catch
		Log("MUTheme.IsSystemDark: " & LastException.Message)
		Return False
	End Try
#else if B4J
	'JavaFX does not report the system theme.
	Return False
#end if
End Sub

'In "system" mode: reads the system setting and, if it changed, refreshes Root. Returns True when it changed.
'Call it from Activity_Resume.
Public Sub SyncWithSystem (Root As B4XView) As Boolean
	Load
	If mMode <> "system" Then Return False
	Dim nowDark As Boolean = IsSystemDark
	If nowDark = mDark Then Return False
	mDark = nowDark
	Refresh(Root)
	Return True
End Sub

'-------------------------------------------------------------------------------------------------
' Colors
'-------------------------------------------------------------------------------------------------

'Color of a role in the current mode. A color set with SetColor wins in both modes.
Public Sub GetColor (Role As Int) As Int
	Load
	If Role < 0 Or Role >= ROLE_COUNT Then
		Log("MUTheme: unknown role " & Role & ", ignoring.")
		Return xui.Color_Magenta
	End If
	If custom.ContainsKey(Role) Then
		Dim c As Int = custom.Get(Role)
		Return c
	End If
	If mDark Then Return darkColors(Role)
	Return lightColors(Role)
End Sub

Public Sub SetColor (Role As Int, Value As Int)
	Load
	If Role < 0 Or Role >= ROLE_COUNT Then
		Log("MUTheme: unknown role " & Role & ", ignoring.")
		Return
	End If
	custom.Put(Role, Value)
End Sub

Public Sub ResetColors
	Load
	custom.Clear
End Sub

'-------------------------------------------------------------------------------------------------
' Brand color
'-------------------------------------------------------------------------------------------------

'Names accepted by UsePreset.
Public Sub GetPresets As List
	Dim names As List = Array As String("neutral", "blue", "indigo", "violet", "pink", "rose", "red", "orange", "yellow", "green", "emerald", "teal", "cyan")
	Return names
End Sub

'Sets the brand color from a preset name. "neutral" restores the default black and white.
Public Sub UsePreset (Name As String) As Boolean
	Dim seed As Int
	Select Name.ToLowerCase
		Case "neutral"
			ResetAccent
			Return True
		Case "blue"
			seed = 0xFF3B82F6
		Case "indigo"
			seed = 0xFF6366F1
		Case "violet"
			seed = 0xFF8B5CF6
		Case "pink"
			seed = 0xFFEC4899
		Case "rose"
			seed = 0xFFF43F5E
		Case "red"
			seed = 0xFFEF4444
		Case "orange"
			seed = 0xFFF97316
		Case "yellow"
			seed = 0xFFEAB308
		Case "green"
			seed = 0xFF22C55E
		Case "emerald"
			seed = 0xFF10B981
		Case "teal"
			seed = 0xFF14B8A6
		Case "cyan"
			seed = 0xFF06B6D4
		Case Else
			Log("MUTheme: unknown preset '" & Name & "'. See MUTheme.GetPresets.")
			Return False
	End Select
	SetAccent(seed)
	Return True
End Sub

'Uses any color as the brand color. The color is darkened in light mode and lightened in dark mode
'just enough to keep text and controls readable (WCAG 4.5:1), so any seed is safe.
'It drives PRIMARY, PRIMARY_FOREGROUND and RING.
Public Sub SetAccent (Seed As Int)
	Load
	Dim base As Int = Bit.Or(0xFF000000, Bit.And(Seed, 0xFFFFFF))
	mChartSeed = base
	Dim lightFg As Int = 0xFFFAFAFA
	Dim c As Int = base
	Dim amount As Float = 0
	Do While (Contrast(c, lightColors(BACKGROUND)) < 4.5 Or Contrast(lightFg, c) < 4.5) And amount < 1
		amount = amount + 0.03
		c = Blend(0xFF000000, base, amount)
	Loop
	lightColors(PRIMARY) = c
	lightColors(PRIMARY_FOREGROUND) = lightFg
	lightColors(RING) = c
	Dim darkFg As Int = 0xFF171717
	c = base
	amount = 0
	Do While (Contrast(c, darkColors(CARD)) < 4.5 Or Contrast(darkFg, c) < 4.5) And amount < 1
		amount = amount + 0.03
		c = Blend(0xFFFFFFFF, base, amount)
	Loop
	darkColors(PRIMARY) = c
	darkColors(PRIMARY_FOREGROUND) = darkFg
	darkColors(RING) = c
End Sub

'Restores the neutral black and white brand color.
Public Sub ResetAccent
	Load
	FillBase
	mChartSeed = 0xFF3B82F6
End Sub

'-------------------------------------------------------------------------------------------------
' Chart colors
'-------------------------------------------------------------------------------------------------

'Color of series Index (0 is the first) in a chart with Count series, on the card surface of the current mode.
'The default palette "ramp" is one hue (the brand color, blue until you pick a preset or an accent) in Count steps
'from strong to soft (deep navy to a soft blue); "categorical" is five to eight distinct hues. Every color is built to keep at least 3:1
'contrast against the card (WCAG 1.4.11), so a bar, line or slice never disappears, in light or dark mode.
'Colors from SetChartColors win over both palettes.
Public Sub ChartColor (Index As Int, Count As Int) As Int
	Load
	If chartColors.Size > 0 Then
		Dim custom1 As Int = chartColors.Get(Index Mod chartColors.Size)
		Return custom1
	End If
	Dim n As Int = Max(1, Count)
	Dim i As Int = Max(0, Index)
	Dim surface As Int = GetColor(CARD)
	If mPalette = "categorical" Then
		Dim hues() As Double = Array As Double(217, 160, 38, 262, 346, 190, 24, 100)
		Return ColorForContrast(hues(i Mod hues.Length), 0.72, 4, surface)
	End If
	Dim hsl() As Double = ToHsl(mChartSeed)
	Dim sat As Double = Min(0.85, Max(0.35, hsl(1)))
	Dim ratio As Double
	If n = 1 Then
		ratio = 5.5
	Else
		ratio = 9.5 * Power(3.1 / 9.5, Min(i, n - 1) / (n - 1))
	End If
	Return ColorForContrast(hsl(0), sat, ratio, surface)
End Sub

'Palette of ChartColor: "ramp" (default, one hue in steps) or "categorical" (distinct hues).
Public Sub SetChartPalette (Name As String)
	Load
	Select Name.ToLowerCase
		Case "ramp", "categorical"
			mPalette = Name.ToLowerCase
		Case Else
			Log("MUTheme: unknown chart palette '" & Name & "', use ramp or categorical.")
	End Select
End Sub

Public Sub GetChartPalette As String
	Load
	Return mPalette
End Sub

'Your own series colors, used in order (and repeated when a chart has more series). They are used as given, so
'check their contrast. An empty list goes back to the palette.
Public Sub SetChartColors (Values As List)
	Load
	chartColors.Clear
	If Values.IsInitialized Then chartColors.AddAll(Values)
End Sub

'The color with the hue and saturation given whose contrast against Against is the Target (or slightly more).
Private Sub ColorForContrast (Hue As Double, Sat As Double, Target As Double, Against As Int) As Int
	Dim lo As Double = 0.03
	Dim hi As Double = 0.97
	Dim lightSurface As Boolean = Luminance(Against) > 0.4
	For k = 1 To 18
		Dim mid As Double = (lo + hi) / 2
		Dim ratio As Double = Contrast(FromHsl(Hue, Sat, mid), Against)
		If lightSurface Then
			If ratio >= Target Then lo = mid Else hi = mid
		Else
			If ratio >= Target Then hi = mid Else lo = mid
		End If
	Next
	If lightSurface Then Return FromHsl(Hue, Sat, lo)
	Return FromHsl(Hue, Sat, hi)
End Sub

'Hue (0-360), saturation and lightness (0-1) of a color.
Private Sub ToHsl (Value As Int) As Double()
	Dim r As Double = Bit.And(Bit.ShiftRight(Value, 16), 255) / 255
	Dim g As Double = Bit.And(Bit.ShiftRight(Value, 8), 255) / 255
	Dim b As Double = Bit.And(Value, 255) / 255
	Dim mx As Double = Max(r, Max(g, b))
	Dim mn As Double = Min(r, Min(g, b))
	Dim l As Double = (mx + mn) / 2
	Dim h, s As Double
	Dim d As Double = mx - mn
	If d > 0.00001 Then
		If l > 0.5 Then s = d / (2 - mx - mn) Else s = d / (mx + mn)
		If mx = r Then
			h = (g - b) / d
			If g < b Then h = h + 6
		Else If mx = g Then
			h = (b - r) / d + 2
		Else
			h = (r - g) / d + 4
		End If
		h = h * 60
	End If
	Return Array As Double(h, s, l)
End Sub

Private Sub FromHsl (Hue As Double, Sat As Double, Light As Double) As Int
	Dim c As Double = (1 - Abs(2 * Light - 1)) * Sat
	Dim hp As Double = Hue / 60
	Dim x As Double = c * (1 - Abs(hp - 2 * Floor(hp / 2) - 1))
	Dim r, g, b As Double
	If hp < 1 Then
		r = c
		g = x
	Else If hp < 2 Then
		r = x
		g = c
	Else If hp < 3 Then
		g = c
		b = x
	Else If hp < 4 Then
		g = x
		b = c
	Else If hp < 5 Then
		r = x
		b = c
	Else
		r = c
		b = x
	End If
	Dim m As Double = Light - c / 2
	Dim ri As Int = Max(0, Min(255, Round((r + m) * 255)))
	Dim gi As Int = Max(0, Min(255, Round((g + m) * 255)))
	Dim bi As Int = Max(0, Min(255, Round((b + m) * 255)))
	Return Bit.Or(0xFF000000, Bit.Or(Bit.ShiftLeft(ri, 16), Bit.Or(Bit.ShiftLeft(gi, 8), bi)))
End Sub

'-------------------------------------------------------------------------------------------------
' Shape
'-------------------------------------------------------------------------------------------------

'Corner radius scale: "none", "sm", "md" (default), "lg" or "xl". Badges and switches stay pills.
Public Sub SetRadius (Name As String)
	Select Name.ToLowerCase
		Case "none", "sm", "md", "lg", "xl"
			mRadius = Name.ToLowerCase
		Case Else
			Log("MUTheme: unknown radius '" & Name & "', use none, sm, md, lg or xl.")
	End Select
End Sub

Public Sub GetRadiusName As String
	Return mRadius
End Sub

'Corner radius in pixels for buttons and inputs.
Public Sub ControlRadius As Int
	Select mRadius
		Case "none"
			Return 0
		Case "sm"
			Return 4dip
		Case "lg"
			Return 8dip
		Case "xl"
			Return 12dip
	End Select
	Return 6dip
End Sub

'Corner radius in pixels for cards.
Public Sub CardRadius As Int
	Select mRadius
		Case "none"
			Return 0
		Case "sm"
			Return 8dip
		Case "lg"
			Return 16dip
		Case "xl"
			Return 20dip
	End Select
	Return 12dip
End Sub

'-------------------------------------------------------------------------------------------------
' Color math
'-------------------------------------------------------------------------------------------------

'Tint of a state tone over a surface role: 10% in light mode, 15% in dark mode.
Public Sub Tint (Tone As Int, SurfaceRole As Int) As Int
	Return Blend(GetColor(Tone), GetColor(SurfaceRole), IIf(IsDark, 0.15, 0.10))
End Sub

'Border of a state tint: 15% in light mode, 25% in dark mode.
Public Sub TintBorder (Tone As Int, SurfaceRole As Int) As Int
	Return Blend(GetColor(Tone), GetColor(SurfaceRole), IIf(IsDark, 0.25, 0.15))
End Sub

'Opaque color of Fg drawn over Bg with the given amount (0 to 1).
Public Sub Blend (Fg As Int, Bg As Int, Amount As Float) As Int
	Dim r As Int = Mix(Bit.And(Bit.ShiftRight(Fg, 16), 255), Bit.And(Bit.ShiftRight(Bg, 16), 255), Amount)
	Dim g As Int = Mix(Bit.And(Bit.ShiftRight(Fg, 8), 255), Bit.And(Bit.ShiftRight(Bg, 8), 255), Amount)
	Dim b As Int = Mix(Bit.And(Fg, 255), Bit.And(Bg, 255), Amount)
	Return Bit.Or(0xFF000000, Bit.Or(Bit.ShiftLeft(r, 16), Bit.Or(Bit.ShiftLeft(g, 8), b)))
End Sub

Private Sub Mix (A As Int, B As Int, Amount As Float) As Int
	Return Max(0, Min(255, Round(A * Amount + B * (1 - Amount))))
End Sub

'Same color with its alpha multiplied by Alpha (0 to 1).
Public Sub WithAlpha (Value As Int, Alpha As Float) As Int
	Dim a As Int = Bit.And(Bit.ShiftRight(Value, 24), 255)
	Dim na As Int = Max(0, Min(255, Round(a * Alpha)))
	Return Bit.Or(Bit.ShiftLeft(na, 24), Bit.And(Value, 0xFFFFFF))
End Sub

'WCAG relative luminance of a color (alpha ignored).
Public Sub Luminance (Value As Int) As Double
	Dim r As Double = Linear(Bit.And(Bit.ShiftRight(Value, 16), 255))
	Dim g As Double = Linear(Bit.And(Bit.ShiftRight(Value, 8), 255))
	Dim b As Double = Linear(Bit.And(Value, 255))
	Return 0.2126 * r + 0.7152 * g + 0.0722 * b
End Sub

Private Sub Linear (Channel As Int) As Double
	Dim c As Double = Channel / 255
	If c <= 0.03928 Then Return c / 12.92
	Return Power((c + 0.055) / 1.055, 2.4)
End Sub

'WCAG contrast ratio between two colors, from 1 to 21. Text needs 4.5, controls and icons 3.
Public Sub Contrast (Color1 As Int, Color2 As Int) As Double
	Dim l1 As Double = Luminance(Color1)
	Dim l2 As Double = Luminance(Color2)
	Return (Max(l1, l2) + 0.05) / (Min(l1, l2) + 0.05)
End Sub

'-------------------------------------------------------------------------------------------------
' Text
'-------------------------------------------------------------------------------------------------

'Font for the theme: weight 400 regular, 500 medium, 600 or more semibold.
Public Sub Font (SizeSp As Float, Weight As Int) As B4XFont
	If Weight >= 600 Then Return xui.CreateDefaultBoldFont(SizeSp)
#if B4A
	If Weight >= 500 Then
		Try
			Dim jtf As JavaObject
			jtf.InitializeStatic("android.graphics.Typeface")
			Dim tf As Typeface = jtf.RunMethod("create", Array("sans-serif-medium", 0))
			Return xui.CreateFont(tf, SizeSp)
		Catch
			Log("MUTheme.Font: " & LastException.Message)
			Return xui.CreateDefaultBoldFont(SizeSp)
		End Try
	End If
#end if
	Return xui.CreateDefaultFont(SizeSp)
End Sub

'Text TalkBack adds while a component is loading. Default: Loading.
Public Sub SetLoadingText (Value As String)
	mLoadingText = Value
End Sub

Public Sub GetLoadingText As String
	Return mLoadingText
End Sub

'Words a screen reader adds to the title of an accordion section or a select. Defaults: expanded and collapsed.
Public Sub SetExpandedText (ExpandedWord As String, CollapsedWord As String)
	mExpandedText = ExpandedWord
	mCollapsedText = CollapsedWord
End Sub

Public Sub GetExpandedText As String
	Return mExpandedText
End Sub

Public Sub GetCollapsedText As String
	Return mCollapsedText
End Sub

Public Sub SetRequiredText (Value As String)
	mRequiredText = Value
End Sub

'Word a screen reader adds to the name of a required field. Default: required.
Public Sub GetRequiredText As String
	Return mRequiredText
End Sub

'Words TalkBack appends to a switch description. Defaults: On and Off.
Public Sub SetStateText (OnText As String, OffText As String)
	mOnText = OnText
	mOffText = OffText
End Sub

Public Sub GetOnText As String
	Return mOnText
End Sub

Public Sub GetOffText As String
	Return mOffText
End Sub

'-------------------------------------------------------------------------------------------------
' Refresh
'-------------------------------------------------------------------------------------------------

'Applies the current theme to every ModernUI component under Root (an Activity or any panel).
Public Sub Refresh (Root As B4XView)
	ApplyTo(Root)
	For Each v As B4XView In Root.GetAllViewsRecursive
		ApplyTo(v)
	Next
End Sub

Private Sub ApplyTo (V As B4XView)
	Dim t As Object = V.Tag
	If t = Null Then Return
	If MUNative.HasSub(t, "ApplyTheme", 0) Then CallSub(t, "ApplyTheme")
End Sub
