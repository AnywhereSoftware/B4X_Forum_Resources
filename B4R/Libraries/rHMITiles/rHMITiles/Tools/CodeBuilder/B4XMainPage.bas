B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=9.85
@EndOfDesignText@
#Region Shared Files
#CustomBuildAction: folders ready, %WINDIR%\System32\Robocopy.exe,"..\..\Shared Files" "..\Files"
'Ctrl + click to sync files: ide://run?file=%WINDIR%\System32\Robocopy.exe&args=..\..\Shared+Files&args=..\Files&FilesSync=True
#End Region

#Macro: Title, Export B4XPages, ide://run?File=%B4X%\Zipper.jar&Args=%PROJECT_NAME%.zip

Sub Class_Globals
	Private VERSION As String = "CodeBuilder v20261208"
	' "EEZ Studio screens.h -> B4R MapObjects Generator"

	' Base
	Private xui As XUI
	Private fx As JFX

	Private Root As B4XView
	Private MainForm As Form

	Private btnBrowse As B4XView
	Private btnCopy As B4XView
	Private btnReload As B4XView
	Private lblStatus As B4XView
	Private txtOutput As B4XView
	Private txtPath As B4XView
	Private btnClean As B4XView
	Private clvComponents As CustomListView

	' Cached parsed screens.h data for instant component switching
	Private CachedSourceName As String
	Private CachedScreenConsts As List
	Private CachedRealScreens As List
	Private CachedWidgets As List
	Private CachedTileTypes As Map

	' Customlistview
	Private SelectedIndex As Int = -1

	' Settings
	Private SETTINGS_FILE As String = "CodeBuilder.set"
	Private SETTINGS_KEY_SOURCEFOLDER As String = "sourcefolder"
	Private SCREENS_HEADER_FILE As String = "screens.h"
	Private SourceFolder As String = "yourpath\rEEZStudio"
End Sub

Public Sub Initialize
'	B4XPages.GetManager.LogEvents = True
End Sub

#Region B4XPages
'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("MainPage")
	
	B4XPages.SetTitle(Me, VERSION)
	B4XPages.GetNativeParent(Me).Resizable = False
	
	LoadSettings
	
	' UI
	txtPath.Text = File.Combine(SourceFolder, SCREENS_HEADER_FILE)
	txtOutput.As(TextArea).Style = "-fx-font-family: 'Consolas', 'Courier New', monospace; -fx-font-size: 13px;"

	' Auto-load if default screens.h exists
	If File.Exists(SourceFolder, SCREENS_HEADER_FILE) Then
		ParseScreensH(File.Combine(SourceFolder, SCREENS_HEADER_FILE))
	End If
	
	ApplyModernTheme
End Sub

Private Sub B4XPage_CloseRequest As ResumableSub
	SaveSettings
	Return True
End Sub
#End Region

' =============================================================================
' Applies the HMITiles Modern Dark Slate & Cyan Theme to CodeBuilder
' =============================================================================
Private Sub ApplyModernTheme
	Dim colBg As Int        = xui.Color_RGB(15, 23, 42)    ' #0F172A
	Dim colSurface As Int   = xui.Color_RGB(30, 41, 59)    ' #1E293B
	Dim colBorder As Int    = xui.Color_RGB(51, 65, 85)    'ignore #334155
	Dim colCyan As Int      = xui.Color_RGB(2, 132, 199)   'ignore #0284C7
	Dim colSky As Int       = xui.Color_RGB(56, 189, 248)  ' #38BDF8
	Dim colText As Int      = xui.Color_RGB(226, 232, 240) 'ignore #E2E8F0

	' 1. Main Window Background
	Root.Color = colBg

	' 2. Path TextField & Code Output TextArea (B4J JavaFX CSS for crisp dark scrollbars & interior)
	Dim cssInput As String = "-fx-control-inner-background: #1E293B; -fx-background-color: #1E293B; " & _
		"-fx-text-fill: #E2E8F0; -fx-border-color: #334155; -fx-border-radius: 6; -fx-background-radius: 6;"
	Dim taOut As Node = txtOutput
	taOut.Style = cssInput & " -fx-font-family: 'Consolas'; -fx-font-size: 13px;"

	Dim tfPath As Node = txtPath
	tfPath.Style = cssInput & " -fx-font-size: 13px;"

	' 3. CustomListView Dark ScrollPane & Selected Row Highlight
	clvComponents.sv.Color = colSurface
	Dim svNode As Node = clvComponents.sv
	svNode.Style = "-fx-background: #1E293B; -fx-background-color: #1E293B; -fx-border-color: #334155; -fx-border-radius: 6;"
	clvComponents.PressedColor = xui.Color_Transparent

	' 4. Status Label
	lblStatus.TextColor = colSky
	lblStatus.Font = xui.CreateDefaultBoldFont(12)

	' 5. Style All Buttons Automatically (Primary Cyan for Copy, Slate for Browse/Generate)
	For Each v As B4XView In Root.GetAllViewsRecursive
		If v Is Button Then
			Dim btnNode As Node = v
			If v.Text.ToLowerCase.Contains("copy") Then
				btnNode.Style = "-fx-background-color: #0284C7; -fx-text-fill: #FFFFFF; -fx-font-weight: bold; -fx-background-radius: 6; -fx-cursor: hand;"
			Else
				btnNode.Style = "-fx-background-color: #334155; -fx-text-fill: #F8FAFC; -fx-font-weight: bold; -fx-background-radius: 6; -fx-cursor: hand;"
			End If
		End If
	Next

	' High-contrast dark scrollbars for TextArea & CustomListView
	' High-contrast dark scrollbars & TextArea right-click ContextMenu
	Dim sbCss As String = _
		".scroll-bar:vertical, .scroll-bar:horizontal { -fx-background-color: #0F172A; }" & CRLF & _
		".scroll-bar:vertical .thumb, .scroll-bar:horizontal .thumb { -fx-background-color: #475569; -fx-background-radius: 4; }" & CRLF & _
		".scroll-bar:vertical .thumb:hover, .scroll-bar:horizontal .thumb:hover { -fx-background-color: #38BDF8; }" & CRLF & _
		".scroll-bar .increment-button, .scroll-bar .decrement-button { -fx-background-color: #0F172A; -fx-border-color: transparent; }" & CRLF & _
		".scroll-bar .increment-arrow, .scroll-bar .decrement-arrow { -fx-background-color: #94A3B8; }" & CRLF & _
		".context-menu { -fx-background-color: #1E293B; -fx-border-color: #475569; -fx-border-width: 1; }" & CRLF & _
		".menu-item .label { -fx-text-fill: #F8FAFC; }" & CRLF & _
		".menu-item:focused { -fx-background-color: #0284C7; }" & CRLF & _
		".menu-item:focused .label { -fx-text-fill: #FFFFFF; }"

	File.WriteString(File.DirTemp, "codebuilder_dark.css", sbCss)
	B4XPages.GetNativeParent(Me).Stylesheets.Add(File.GetUri(File.DirTemp, "codebuilder_dark.css"))
End Sub

#Region UI Events
Private Sub btnBrowse_Click
	Dim fc As FileChooser
	fc.Initialize
	fc.Title = "Select EEZ Studio screens.h"
	fc.SetExtensionFilter("C Header", Array As String("*.h"))
	If File.Exists(SourceFolder, "") Then fc.InitialDirectory = SourceFolder
	Dim selected As String = fc.ShowOpen(MainForm)
	If selected <> "" Then
		txtPath.Text = selected
		SourceFolder = File.GetFileParent(selected)
		ParseScreensH(selected)
	End If
End Sub

Private Sub btnClean_Click
	Dim folder As String = File.GetFileParent(txtPath.Text.Trim)
	If File.Exists(folder, "") = False Then Return
	Dim protected As List = Array As String("reezstudio.h", "reezstudio.cpp")
	Dim deleted As Int = 0
	For Each f As String In File.ListFiles(folder)
		Dim lower As String = f.ToLowerCase
		If (lower.EndsWith(".c") Or lower.EndsWith(".h") Or lower = ".eez-project-build") And protected.IndexOf(lower) = -1 Then
			File.Delete(folder, f)
			deleted = deleted + 1
		End If
	Next
	lblStatus.Text = "Cleaned " & deleted & " generated files (kept rEEZStudio.h/.cpp)."
End Sub

Private Sub btnReload_Click
	ParseScreensH(txtPath.Text.Trim)
End Sub

Private Sub btnCopy_Click
	If txtOutput.Text.Length > 0 Then
		fx.Clipboard.SetString(txtOutput.Text)
		lblStatus.Text = "Copied B4R Process_Globals + MapObjects to Clipboard!"
	End If
End Sub
#End Region

' =============================================================================
' ParseScreensH (Orchestrator)
' Reads screens.h and coordinates parsing, filtering, and B4R code generation.
' =============================================================================
Private Sub ParseScreensH(FullPath As String)
	If File.Exists("", FullPath) = False Then
		lblStatus.Text = "File not found: " & FullPath
		Return
	End If

	Dim content As String = File.ReadString("", FullPath)
	CachedSourceName = File.GetName(FullPath)

	Dim screenData As Map = ExtractScreens(content)
	Dim screenNames As List = screenData.Get("names")
	CachedScreenConsts = screenData.Get("consts")
	CachedRealScreens = screenData.Get("real")

	Dim rawMembers As List = ExtractObjects(content)
	If rawMembers.Size = 0 Then
		lblStatus.Text = "Error: Could not find typedef struct _objects_t in screens.h"
		Return
	End If

	CachedTileTypes = DetectTileTypes(rawMembers)
	CachedWidgets = FilterWidgets(rawMembers, screenNames)

	' Populate left component selector list:
	' Grouped by page prefix (p1_, p2_, ...), HMITiles first on each page, standard controls indented below
	clvComponents.Clear
	AddLeftAlignedItem("[ ALL COMPONENTS ]", "ALL", True)

	' Collect unique page prefixes in order (e.g. "p1_", "p2_", "p3_", ...)
	Dim pagePrefixes As List
	pagePrefixes.Initialize
	For Each w As String In CachedWidgets
		If w.Contains("__") Then Continue
		Dim uIdx As Int = w.IndexOf("_")
		If uIdx > 1 And w.ToLowerCase.StartsWith("p") Then
			Dim pfx As String = w.SubString2(0, uIdx + 1).ToLowerCase
			If pagePrefixes.IndexOf(pfx) = -1 Then pagePrefixes.Add(pfx)
		End If
	Next

	' For each page: add HMITiles first, then indented page controls ("  - ...")
	For Each pfx As String In pagePrefixes
		' 1. HMITile UserWidgets on this page
		For Each w As String In CachedWidgets
			If w.Contains("__") Then Continue
			If w.ToLowerCase.StartsWith(pfx) And CachedTileTypes.ContainsKey(w) Then
				AddLeftAlignedItem(w & "  [" & GetTileFriendlyName(CachedTileTypes.Get(w)) & "]", w, True)
			End If
		Next

		' 2. Standard page controls indented beneath the page's tile(s)
		For Each w As String In CachedWidgets
			If w.Contains("__") Then Continue
			If w.ToLowerCase.StartsWith(pfx) And CachedTileTypes.ContainsKey(w) = False Then
				AddLeftAlignedItem("  - " & w, w, False)
			End If
		Next
	Next


	' Default to ALL
	RenderSelection("ALL")
End Sub

Private Sub clvComponents_ItemClick(Index As Int, Value As Object)
	' Reset previous label background
	If SelectedIndex >= 0 And SelectedIndex < clvComponents.Size Then
		clvComponents.GetPanel(SelectedIndex).GetView(0).Color = xui.Color_Transparent
	End If
	' Highlight active label in Cyan
	SelectedIndex = Index
	clvComponents.GetPanel(Index).GetView(0).Color = xui.Color_RGB(2, 132, 199)

	RenderSelection(Value)
End Sub



Private Sub AddLeftAlignedItem(Text As String, Value As Object, Bold As Boolean)
	Dim p As B4XView = xui.CreatePanel("")
	p.SetLayoutAnimated(0, 0, 0, clvComponents.AsView.Width, 30dip)

	Dim lbl As Label
	lbl.Initialize("")
	Dim xlbl As B4XView = lbl
	xlbl.Text = Text
	xlbl.SetTextAlignment("CENTER", "LEFT")
	xlbl.TextColor = xui.Color_Black
	If Bold Then
		xlbl.Font = xui.CreateDefaultBoldFont(13)
	Else
		xlbl.Font = xui.CreateDefaultFont(13)
	End If

	p.AddView(xlbl, 8dip, 0, p.Width - 12dip, p.Height)
	clvComponents.Add(p, Value)
End Sub

Private Sub RenderSelection(SelectedKey As String)
	If SelectedKey = "ALL" Then
		Dim tileInitLines As List = BuildTileInitLines(CachedTileTypes)
		Dim btnData As Map = BuildButtonLines(CachedWidgets, CachedRealScreens)
		txtOutput.Text = AssembleB4RProgram(CachedSourceName, CachedScreenConsts, CachedWidgets, tileInitLines, btnData)
		lblStatus.Text = "ALL: " & CachedWidgets.Size & " handles, " & CachedTileTypes.Size & " tiles (" & CachedSourceName & ")"
	Else
		txtOutput.Text = AssembleSingleComponentSnippet(SelectedKey)
		lblStatus.Text = "Component snippet: " & SelectedKey
	End If
End Sub

Private Sub GetTileFriendlyName(Prefix As String) As String
	Select Prefix
		Case "dev": Return "DeviationBar"
		Case "pid": Return "PIDFaceplate"
		Case "sro": Return "SensorReadout"
		Case "gag": Return "Gauge"
		Case "spb": Return "Spinbox"
		Case "cht": Return "TrendChart"
		Case "swi": Return "SwitchCard"
		Case "lst": Return "ListBox"
		Case "alm": Return "AlarmBanner"
		Case "sld": Return "SliderCard"
		Case Else:  Return Prefix.ToUpperCase
	End Select
End Sub

' =============================================================================
' Generates ONLY the B4R code needed to add/update one selected component
' =============================================================================
Private Sub AssembleSingleComponentSnippet(RootKey As String) As String
	' Collect the root handle + any child button handles belonging to RootKey
	Dim subWidgets As List
	subWidgets.Initialize
	For Each w As String In CachedWidgets
		If w = RootKey Or w.StartsWith(RootKey & "__") Then
			subWidgets.Add(w)
		End If
	Next

	' Filter TileTypes map to just RootKey (if it is an HMITile)
	Dim subTiles As Map
	subTiles.Initialize
	If CachedTileTypes.ContainsKey(RootKey) Then
		subTiles.Put(RootKey, CachedTileTypes.Get(RootKey))
	End If

	Dim tileInitLines As List = BuildTileInitLines(subTiles)
	Dim btnData As Map = BuildButtonLines(subWidgets, CachedRealScreens)
	Dim tagConsts As List = btnData.Get("consts")
	Dim tagNames As List = btnData.Get("names")
	Dim clickLines As List = btnData.Get("clicks")

	Dim sb As StringBuilder
	sb.Initialize
	sb.Append("' =========================================================================").Append(CRLF)
	sb.Append("' Single-Component Snippet : ").Append(RootKey).Append(CRLF)
	sb.Append("' Paste each section below into your existing Main.b4r").Append(CRLF)
	sb.Append("' =========================================================================").Append(CRLF).Append(CRLF)

	' 1. Process_Globals
	sb.Append("' --- 1. Add to Sub Process_Globals ---").Append(CRLF)
	For Each line As String In tagConsts
		sb.Append(line.Trim).Append(CRLF)
	Next
	For Each w As String In subWidgets
		sb.Append("Private ").Append(ToB4RPascal(w)).Append(" As ULong 'ignore").Append(CRLF)
	Next
	sb.Append(CRLF)

	' 2. SetHMITiles
	If tileInitLines.Size > 0 Then
		sb.Append("' --- 2. Add to Sub SetHMITiles ---").Append(CRLF)
		For Each tl As String In tileInitLines
			If tl <> "" Then sb.Append(tl.Trim).Append(CRLF)
		Next
		sb.Append(CRLF)
	End If

	' 3. SetEEZButtons
	If clickLines.Size > 0 Then
		sb.Append("' --- 3. Add to Sub SetEEZButtons ---").Append(CRLF)
		For Each cl As String In clickLines
			sb.Append(cl.Trim).Append(CRLF)
		Next
		sb.Append(CRLF)
	End If

	' 4. EEZ_Click
	If tagNames.Size > 0 Then
		sb.Append("' --- 4. Add to Sub EEZ_Click ---").Append(CRLF)
		For Each tName As String In tagNames
			sb.Append("Else If Tag = ").Append(tName).Append(" Then").Append(CRLF)
			sb.Append(TAB).Append("' TODO: Add action logic for ").Append(tName).Append(CRLF)
		Next
		sb.Append(CRLF)
	End If

	' 5. MapObjects
	sb.Append("' --- 5. Add to Inline C MapObjects ---").Append(CRLF)
	For Each w As String In subWidgets
		Dim b4rName As String = ToB4RPascal(w)
		Dim cField As String = "_" & b4rName.ToLowerCase
		sb.Append("b4r_main::").Append(cField).Append(" = (ULong)objects.").Append(w).Append(";").Append(CRLF)
	Next

	Return sb.ToString
End Sub

' =============================================================================
' Sub 1: Extract ScreensEnum constants and navigable screen names
' =============================================================================
Private Sub ExtractScreens(Content As String) As Map
	Dim screenNames As List
	screenNames.Initialize
	Dim screenConsts As List
	screenConsts.Initialize
	Dim realScreens As List
	realScreens.Initialize

	Dim mEnum As Matcher = Regex.Matcher("(?s)enum\s+ScreensEnum\s*\{(.*?)\};", Content)
	If mEnum.Find Then
		Dim mItem As Matcher = Regex.Matcher("(_?SCREEN_ID_\w+)\s*=\s*(\d+)", mEnum.Group(1))
		Do While mItem.Find
			Dim constName As String = mItem.Group(1)
			Dim constVal As String = mItem.Group(2)
			Dim cleanScreen As String = constName.Replace("_SCREEN_ID_", "").Replace("SCREEN_ID_", "").ToLowerCase
			screenNames.Add(cleanScreen)

			If constName.StartsWith("_") = False And constName.EndsWith("_LIBRARY") = False Then
				screenConsts.Add(TAB & "Private Const " & constName & " As Int = " & constVal)
				realScreens.Add(constName)
			End If
		Loop
	End If

	Return CreateMap("names": screenNames, "consts": screenConsts, "real": realScreens)
End Sub

' =============================================================================
' Sub 2: Extract all lv_obj_t* pointers from typedef struct _objects_t
' =============================================================================
Private Sub ExtractObjects(Content As String) As List
	Dim rawMembers As List
	rawMembers.Initialize

	Dim mStruct As Matcher = Regex.Matcher("(?s)typedef\s+struct\s+_objects_t\s*\{(.*?)\}\s*objects_t;", Content)
	If mStruct.Find Then
		Dim mMember As Matcher = Regex.Matcher("lv_obj_t\s*\*\s*([A-Za-z0-9_]+)\s*;", mStruct.Group(1))
		Do While mMember.Find
			rawMembers.Add(mMember.Group(1))
		Loop
	End If

	Return rawMembers
End Sub

' =============================================================================
' Sub 3: Detect UserWidget root names and map them to their 3-letter prefix
' =============================================================================
Private Sub DetectTileTypes(RawMembers As List) As Map
	Dim tileTypes As Map
	tileTypes.Initialize

	For Each m As String In RawMembers
		Dim idx As Int = m.IndexOf("__")
		If idx > 0 Then
			Dim rootName As String = m.SubString2(0, idx)
			Dim childPart As String = m.SubString(idx + 2)
			If tileTypes.ContainsKey(rootName) = False And childPart.IndexOf("_") = 3 Then
				tileTypes.Put(rootName, childPart.SubString2(0, 3).ToLowerCase)
			End If
		End If
	Next

	Return tileTypes
End Sub

' =============================================================================
' Sub 4: Filter raw members to keep only handles needed in B4R
' =============================================================================
' =============================================================================
' Sub 4: Filter raw members to keep only handles needed in B4R
' =============================================================================
Private Sub FilterWidgets(RawMembers As List, ScreenNames As List) As List
	Dim widgets As List
	widgets.Initialize

	For Each m As String In RawMembers
		Dim lower As String = m.ToLowerCase
		If lower.Contains("tiles_library") Then Continue
		If ScreenNames.IndexOf(lower) > -1 Then Continue

		If m.Contains("__") Then
			' Internal UserWidget child: keep ONLY clickable buttons
			If lower.Contains("btn") Then widgets.Add(m)
		Else
			' Top-level widget or UserWidget root handle: always keep
			widgets.Add(m)
		End If
	Next

	Return widgets
End Sub

' =============================================================================
' Sub 5: Build SetHMITiles initialization lines for each detected tile type
' =============================================================================
Private Sub BuildTileInitLines(TileTypes As Map) As List
	Dim lines As List
	lines.Initialize

	For Each rootName As String In TileTypes.Keys
		Dim b4rTile As String = ToB4RPascal(rootName)
		Dim prefix As String = TileTypes.Get(rootName)

		Select prefix
			Case "dev"
				lines.Add($"	' DeviationBar Tile (${rootName})
	hmi.DeviationBarStyle(${b4rTile}, hmi.COLOR_BORDER, lcd.COLOR_GREEN)
	hmi.DeviationBarSetValues(${b4rTile}, 150, 150, 0, 50, 15, 30, lcd.COLOR_GREEN, lcd.COLOR_YELLOW, lcd.COLOR_RED)
"$)
			Case "pid"
				lines.Add($"	' PIDFaceplate Tile (${rootName})
	hmi.PIDFaceplateStyle(${b4rTile}, hmi.COLOR_BORDER, lcd.COLOR_GREEN, lcd.COLOR_WHITE)
	hmi.PIDFaceplateSetValues(${b4rTile}, 150, 150, 0, 50, 100, 220)
"$)
			Case "sro"
				lines.Add($"	' SensorReadout Tile (${rootName})
	hmi.SensorReadoutStyle(${b4rTile}, hmi.COLOR_BORDER, eez.SYM_CHARGE)
	hmi.SensorReadoutSetTitle(${b4rTile}, "SENSOR".GetBytes)
	hmi.SensorReadoutSetValue(${b4rTile}, "0".GetBytes)
	hmi.SensorReadoutSetSub(${b4rTile}, "Unit / Status".GetBytes)
"$)
			Case "gag"
				lines.Add($"	' Gauge Tile (${rootName})
	hmi.GaugeStyle(${b4rTile}, hmi.COLOR_BORDER, lcd.COLOR_CYAN)
	hmi.GaugeSetTitle(${b4rTile}, "GAUGE".GetBytes)
	hmi.GaugeSetValue(${b4rTile}, 65, 0, 100, lcd.COLOR_CYAN)
	hmi.GaugeSetSub(${b4rTile}, "%".GetBytes)
"$)
			Case "spb"
				lines.Add($"	' Spinbox Tile (${rootName})
	hmi.SpinboxStyle(${b4rTile}, hmi.COLOR_BORDER, lcd.COLOR_BLUE, 0, 100, 1)
	hmi.SpinboxSetTitle(${b4rTile}, "SETPOINT".GetBytes)
	hmi.SpinboxSetValue(${b4rTile}, 21)
	hmi.SpinboxSetSub(${b4rTile}, "°C".GetBytes)
"$)
			Case "cht"
				lines.Add($"	' TrendChart Tile (${rootName})
	hmi.TrendChartStyle(${b4rTile}, hmi.COLOR_BORDER, lcd.COLOR_CYAN, 0, 100)
	hmi.TrendChartSetTitle(${b4rTile}, "TREND".GetBytes)
	hmi.TrendChartSetSub(${b4rTile}, "Last 30 samples".GetBytes)
	hmi.TrendChartAddValue(${b4rTile}, 50)
"$)
			Case "swi"
				lines.Add($"	' SwitchCard Tile (${rootName})
	hmi.SwitchCardStyle(${b4rTile}, hmi.COLOR_BORDER, lcd.COLOR_GREEN, lcd.COLOR_RED)
	hmi.SwitchCardSetTitle(${b4rTile}, "PUMP 1".GetBytes)
	hmi.SwitchCardSetSub(${b4rTile}, "OFF".GetBytes)
	hmi.SwitchCardSetState(${b4rTile}, False)
"$)
			Case "lst"
				lines.Add($"	' ListBox Tile (${rootName})
	hmi.ListBoxStyle(${b4rTile}, hmi.COLOR_BORDER, lcd.COLOR_BLUE)
	hmi.ListBoxSetTitle(${b4rTile}, "SELECT".GetBytes)
	hmi.ListBoxSetItems(${b4rTile}, Array As Object("Item 1", "Item 2", "Item 3"))
	hmi.ListBoxSetSub(${b4rTile}, "Scroll & tap".GetBytes)
"$)
			Case "alm"
				lines.Add($"	' AlarmBanner Tile (${rootName})
	hmi.AlarmBannerStyle(${b4rTile}, hmi.COLOR_BORDER)
	hmi.AlarmBannerSetTitle(${b4rTile}, "SYSTEM STATUS".GetBytes)
	hmi.AlarmBannerSetState(${b4rTile}, 0, "OK".GetBytes, lcd.COLOR_GREEN)
	hmi.AlarmBannerSetSub(${b4rTile}, "All systems normal".GetBytes)
"$)
			Case "sld"
				lines.Add($"	' SliderCard Tile (${rootName})
	hmi.SliderCardStyle(${b4rTile}, hmi.COLOR_BORDER, lcd.COLOR_BLUE, 0, 100)
	hmi.SliderCardSetTitle(${b4rTile}, "VALVE MANUAL".GetBytes)
	hmi.SliderCardSetValue(${b4rTile}, 50)
	hmi.SliderCardSetSub(${b4rTile}, "%".GetBytes)
"$)
		End Select
	Next

	Return lines
End Sub

' =============================================================================
' Sub 6: Build button TAG_ constants, symbol assignments, and RegisterClick calls
' =============================================================================
' =============================================================================
' Sub 6: Build button TAG_ constants, symbol assignments, and RegisterClick calls
' =============================================================================
Private Sub BuildButtonLines(Widgets As List, RealScreens As List) As Map
	Dim tagConsts As List
	tagConsts.Initialize
	Dim tagNames As List
	tagNames.Initialize
	Dim clickLines As List
	clickLines.Initialize

	For Each w As String In Widgets
		Dim lower As String = w.ToLowerCase
		If lower.Contains("btn") = False Then Continue

		Dim b4rBtn As String = ToB4RPascal(w)

		If lower.EndsWith("_btn_home") Or lower.EndsWith("btnhome") Then
			clickLines.Add(TAB & "eez.SetLabelSymbol(" & b4rBtn & ", eez.SYM_HOME, """".GetBytes)")
			clickLines.Add(TAB & "eez.RegisterClick(" & b4rBtn & ", SCREEN_ID_MAIN)")
		Else If (lower.EndsWith("_btn_next") Or lower.EndsWith("btnnext")) And lower.StartsWith("p") And lower.IndexOf("_") > 1 Then
			Dim pNumStr As String = lower.SubString2(1, lower.IndexOf("_"))
			If IsNumber(pNumStr) And RealScreens.Size > 0 Then
				Dim targetIdx As Int = pNumStr
				If targetIdx >= RealScreens.Size Then targetIdx = 0
				clickLines.Add(TAB & "eez.SetLabelSymbol(" & b4rBtn & ", eez.SYM_RIGHT, """".GetBytes)")
				clickLines.Add(TAB & "eez.RegisterClick(" & b4rBtn & ", " & RealScreens.Get(targetIdx) & ")")
			End If
		Else
			' Derive unique, deterministic Tag ID from global CachedWidgets position (10+)
			Dim uniqueId As Int = 10 + CachedWidgets.IndexOf(w)
			Dim tagName As String = "TAG_" & Regex.Replace("_+", w.ToUpperCase, "_")
			tagConsts.Add(TAB & "Private Const " & tagName & " As Int = " & uniqueId)
			tagNames.Add(tagName)

			If lower.EndsWith("_up") Then
				clickLines.Add(TAB & "eez.SetLabelSymbol(" & b4rBtn & ", eez.SYM_PLUS, """".GetBytes)")
			Else If lower.EndsWith("_dn") Or lower.EndsWith("_down") Then
				clickLines.Add(TAB & "eez.SetLabelSymbol(" & b4rBtn & ", eez.SYM_MINUS, """".GetBytes)")
			End If
			clickLines.Add(TAB & "eez.RegisterClick(" & b4rBtn & ", " & tagName & ")")
		End If
	Next

	Return CreateMap("consts": tagConsts, "names": tagNames, "clicks": clickLines, "realScreens": RealScreens)
End Sub

' =============================================================================
' Sub 7: Assemble the complete B4R program text from all parsed sections
' =============================================================================
Private Sub AssembleB4RProgram(SourceName As String, ScreenConsts As List, Widgets As List, TileInitLines As List, BtnData As Map) As String
	Dim tagConsts As List = BtnData.Get("consts")
	Dim tagNames As List = BtnData.Get("names")
	Dim clickLines As List = BtnData.Get("clicks")
	Dim realScreens As List = BtnData.Get("realScreens")

	Dim maxLen As Int = 10
	For Each w As String In Widgets
		Dim b4rName As String = ToB4RPascal(w)
		If b4rName.Length + 1 > maxLen Then maxLen = b4rName.Length + 1
	Next

	Dim sb As StringBuilder
	sb.Initialize

	' --- Project Attributes ---
	sb.Append("#Region Project Attributes").Append(CRLF)
	sb.Append(TAB).Append("#AutoFlushLogs: True").Append(CRLF)
	sb.Append(TAB).Append("#CheckArrayBounds: True").Append(CRLF)
	sb.Append(TAB).Append("#StackBufferSize: 1000").Append(CRLF)
	sb.Append(TAB).Append("#DefineExtra: #define ESP32_2432S028").Append(CRLF)
	sb.Append("#End Region").Append(CRLF).Append(CRLF)

	sb.Append("' =========================================================================").Append(CRLF)
	sb.Append($"' Auto-generated B4R Skeleton by CodeBuilder (${DateTime.Date(DateTime.Now)} ${DateTime.Time(DateTime.Now)})"$).Append(CRLF)
	sb.Append("' Source File       : ").Append(SourceName).Append(CRLF)
	sb.Append("' Required Libraries: rCore, rLovyanGFXEx, rEEZStudio, rHMITiles").Append(CRLF)
	sb.Append("' =========================================================================").Append(CRLF).Append(CRLF)
	' --- Process_Globals ---
	sb.Append("Sub Process_Globals").Append(CRLF)
	sb.Append(TAB).Append("Public Serial1 As Serial").Append(CRLF)
	sb.Append(TAB).Append("Private lcd As LovyanGFXEx").Append(CRLF)
	sb.Append(TAB).Append("Private eez As EEZStudio").Append(CRLF)
	sb.Append(TAB).Append("Private hmi As HMITiles").Append(CRLF)
	If ScreenConsts.Size > 0 Then
		sb.Append(CRLF).Append(TAB).Append("' Screen IDs (Matches ScreensEnum in screens.h)").Append(CRLF)
		For Each line As String In ScreenConsts
			sb.Append(line).Append(CRLF)
		Next
	End If
	If tagConsts.Size > 0 Then
		sb.Append(CRLF).Append(TAB).Append("' Interactive Button Action Tags (Handled in Sub EEZ_Click)").Append(CRLF)
		For Each line As String In tagConsts
			sb.Append(line).Append(CRLF)
		Next
	End If
	sb.Append(CRLF).Append(TAB).Append("' Page & Tile Handles (1 Root Handle per UserWidget)").Append(CRLF)
	For Each w As String In Widgets
		sb.Append(TAB).Append("Private ").Append(ToB4RPascal(w)).Append(" As ULong 'ignore").Append(CRLF)
	Next
	sb.Append("End Sub").Append(CRLF).Append(CRLF)
	' --- AppStart ---
	sb.Append("Private Sub AppStart").Append(CRLF)
	sb.Append(TAB).Append("Serial1.Initialize(115200)").Append(CRLF)
	sb.Append(TAB).Append("Log(""[AppStart] Initializing Display & UI..."")").Append(CRLF).Append(CRLF)
	sb.Append(TAB).Append("lcd.Initialize(""LCD_TOUCHED"")").Append(CRLF)
	sb.Append(TAB).Append("lcd.DisplayRotation = 3").Append(CRLF)
	sb.Append(TAB).Append("lcd.Brightness = 242").Append(CRLF).Append(CRLF)
	sb.Append(TAB).Append("eez.Initialize(""EEZ_Click"", 320, 240)").Append(CRLF)
	sb.Append(TAB).Append("hmi.Initialize").Append(CRLF)
	sb.Append(TAB).Append("AddLooper(""LoopEEZ"")").Append(CRLF).Append(CRLF)
	sb.Append(TAB).Append("RunNative(""MapObjects"", Null)").Append(CRLF)
	If TileInitLines.Size > 0 Then sb.Append(TAB).Append("SetHMITiles").Append(CRLF)
	If clickLines.Size > 0 Then sb.Append(TAB).Append("SetEEZButtons").Append(CRLF)
	sb.Append("End Sub").Append(CRLF).Append(CRLF)
	' --- SetHMITiles ---
	If TileInitLines.Size > 0 Then
		sb.Append("Private Sub SetHMITiles").Append(CRLF)
		For Each tl As String In TileInitLines
			If tl = "" Then sb.Append(CRLF) Else sb.Append(tl).Append(CRLF)
		Next
		sb.Append("End Sub").Append(CRLF).Append(CRLF)
	End If
	' --- SetEEZButtons ---
	If clickLines.Size > 0 Then
		sb.Append("Private Sub SetEEZButtons").Append(CRLF)
		For Each cl As String In clickLines
			sb.Append(cl).Append(CRLF)
		Next
		sb.Append("End Sub").Append(CRLF).Append(CRLF)
	End If
	' --- LoopEEZ & LCD_TOUCHED ---
	sb.Append("Private Sub LoopEEZ").Append(CRLF)
	sb.Append(TAB).Append("eez.Tick").Append(CRLF)
	sb.Append("End Sub").Append(CRLF).Append(CRLF)
	sb.Append("Private Sub LCD_TOUCHED(X As ULong, Y As ULong)").Append(CRLF)
	sb.Append(TAB).Append("eez.SetTouch(X, Y)").Append(CRLF)
	sb.Append("End Sub").Append(CRLF).Append(CRLF)
	' --- EEZ_Click ---
	Dim lastScreenConst As String = "SCREEN_ID_MAIN"
	If realScreens.Size > 0 Then lastScreenConst = realScreens.Get(realScreens.Size - 1)
	sb.Append("Private Sub EEZ_Click(Tag As Int)").Append(CRLF)
	sb.Append(TAB).Append("Log(""[EEZ_Click] Tag = "", Tag)").Append(CRLF)
	sb.Append(TAB).Append("If Tag >= SCREEN_ID_MAIN And Tag <= ").Append(lastScreenConst).Append(" Then").Append(CRLF)
	sb.Append(TAB).Append(TAB).Append("eez.LoadScreen(Tag)").Append(CRLF)
	For Each tName As String In tagNames
		sb.Append(TAB).Append("Else If Tag = ").Append(tName).Append(" Then").Append(CRLF)
		sb.Append(TAB).Append(TAB).Append("' TODO: Add action logic for ").Append(tName).Append(CRLF)
	Next
	sb.Append(TAB).Append("End If").Append(CRLF)
	sb.Append("End Sub").Append(CRLF).Append(CRLF)
	' --- MapObjects Inline C ---
	sb.Append("#If C").Append(CRLF)
	sb.Append("void MapObjects(B4R::Object* o) {").Append(CRLF)
	For Each w As String In Widgets
		Dim b4rName As String = ToB4RPascal(w)
		Dim cField As String = "_" & b4rName.ToLowerCase
		Dim pad As String = Spaces(maxLen + 2 - cField.Length)
		sb.Append(TAB).Append("b4r_main::").Append(cField).Append(pad).Append("= (ULong)objects.").Append(w).Append(";").Append(CRLF)
	Next
	sb.Append("}").Append(CRLF)
	sb.Append("#End If").Append(CRLF)
	Return sb.ToString
End Sub

Private Sub ToB4RPascal(CName As String) As String
	Dim parts() As String = Regex.Split("_+", CName)
	Dim sb As StringBuilder
	sb.Initialize
	For Each p As String In parts
		If p.Length > 0 Then
			sb.Append(p.SubString2(0, 1).ToUpperCase).Append(p.SubString(1))
		End If
	Next
	Return sb.ToString
End Sub

Private Sub Spaces(Count As Int) As String
	Dim sb As StringBuilder
	sb.Initialize
	For i = 1 To Max(1, Count)
		sb.Append(" ")
	Next
	Return sb.ToString
End Sub

' =============================================================================
' Settings Persistence (File.DirApp\CodeBuilder.set)
' =============================================================================

Private Sub LoadSettings
	If File.Exists(File.DirApp, SETTINGS_FILE) = False Then Return

	Try
		Dim jp As JSONParser
		jp.Initialize(File.ReadString(File.DirApp, SETTINGS_FILE))
		Dim m As Map = jp.NextObject
		Dim savedFolder As String = m.GetDefault(SETTINGS_KEY_SOURCEFOLDER, "")
		If savedFolder <> "" And File.Exists(savedFolder, "") Then
			SourceFolder = savedFolder
			' Auto-load screens.h if present in the restored folder
			If File.Exists(SourceFolder, SCREENS_HEADER_FILE) Then
				ParseScreensH(File.Combine(SourceFolder, SCREENS_HEADER_FILE))
			End If
		End If
	Catch
		Log("[LoadSettings][E] " & LastException.Message)
	End Try
End Sub

Private Sub SaveSettings
	Try
		Dim m As Map = CreateMap(SETTINGS_KEY_SOURCEFOLDER: SourceFolder)
		Dim jg As JSONGenerator
		jg.Initialize(m)
		File.WriteString(File.DirApp, SETTINGS_FILE, jg.ToPrettyString(2))
	Catch
		Log("[SaveSettings][E] " & LastException.Message)
	End Try
End Sub
