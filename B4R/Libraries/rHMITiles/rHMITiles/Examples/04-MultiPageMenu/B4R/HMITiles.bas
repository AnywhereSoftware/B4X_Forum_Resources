B4R=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=4.2
@EndOfDesignText@
' =========================================================================
' Auto-generated B4R Skeleton by CodeBuilder (12/14/2026 18:08:44)
' Source File       : screens.h
' Required Libraries: rCore, rLovyanGFXEx, rEEZStudio, rHMITiles
' =========================================================================

Private Sub Process_Globals
	' Instances (Public to enable direct acces from other modules)
	Public lcd As LovyanGFXEx
	Public eez As EEZStudio
	Public hmi As HMITiles

	' Screen IDs (Matches ScreensEnum in screens.h)
	Private Const SCREEN_ID_P1_MENU As Int = 1
	Private Const SCREEN_ID_P2_PAGE2 As Int = 2
	Private Const SCREEN_ID_P3_PAGE3 As Int = 3

	' Interactive Button Action Tags (Handled in Sub EEZ_Click)
	Private Const TAG_P1_HRO_MENU_PAGE2 As Int = 11
	Private Const TAG_P1_HRO_MENU_PAGE3 As Int = 12

	' Screen Handles
	Public P1Menu As ULong 'ignore
	Public P2Page2 As ULong 'ignore
	Public P3Page3 As ULong 'ignore

	' Page & Tile Handles (1 Root Handle per UserWidget)
	Public P1LblTitle As ULong 'ignore
	Public P1HroMenuPage2 As ULong 'ignore
	Public P1HroMenuPage3 As ULong 'ignore
	Public P2LblTitle As ULong 'ignore
	Public P2BtnHome As ULong 'ignore
	Public P3LblTitle As ULong 'ignore
	Public P3BtnHome As ULong 'ignore
End Sub

Public Sub Initialize
	Log("[Initialize] Initializing Display & UI...")

	lcd.Initialize("LCD_TOUCHED")
	lcd.DisplayRotation = 1 ' Orientation landscape; power plug right
	lcd.Brightness = 200 ' 75%
	lcd.SetRGBLEDOff ' No backlight

	eez.Initialize(lcd, "EEZ_Click", 480,320)

	hmi.Initialize
	AddLooper("LoopEEZ")

	RunNative("MapObjects", Null)
	SetHMITiles
	SetEEZButtons
End Sub

Private Sub SetHMITiles
	' HomeReadout Tile (p1_hro_menu_page2)
	hmi.SensorReadoutStyle(P1HroMenuPage2, hmi.COLOR_BORDER, hmi.SYM_AUDIO)
	hmi.SensorReadoutSetTitle(P1HroMenuPage2, "")
	hmi.SensorReadoutSetValue(P1HroMenuPage2, "Page 2")
	hmi.SensorReadoutSetSub(P1HroMenuPage2, "")

	' HomeReadout Tile (p1_hro_menu_page3)
	hmi.SensorReadoutStyle(P1HroMenuPage3, hmi.COLOR_BORDER, hmi.SYM_BELL)
	hmi.SensorReadoutSetTitle(P1HroMenuPage3, "")
	hmi.SensorReadoutSetValue(P1HroMenuPage3, "Page 3")
	hmi.SensorReadoutSetSub(P1HroMenuPage3, "")

End Sub

' =========================================================================
' Generic HMI Tile Helpers (Call from Main or other modules)
' =========================================================================
Public Sub SetLabel(Lbl As ULong, Text As String)
	eez.SetLabelText(Lbl, Text)
End Sub

Public Sub SetReadOut(Tile As ULong, Title As String, Value As String, SubText As String)
	hmi.SensorReadoutSetTitle(Tile, Title)
	hmi.SensorReadoutSetValue(Tile, Value)
	hmi.SensorReadoutSetSub(Tile, SubText)
End Sub

Public Sub SetReadOutStyle(Tile As ULong, AccentColor As ULong, Symbol As Byte)
	hmi.SensorReadoutStyle(Tile, AccentColor, Symbol)
End Sub

Public Sub SetReadOutTitle(Tile As ULong, Title As String)
	hmi.SensorReadoutSetTitle(Tile, Title)
End Sub

Public Sub SetReadOutValue(Tile As ULong, Value As String)
	hmi.SensorReadoutSetValue(Tile, Value)
End Sub

Public Sub SetReadOutSub(Tile As ULong, SubText As String)
	hmi.SensorReadoutSetSub(Tile, SubText)
End Sub

Private Sub SetEEZButtons
	eez.RegisterClick(P1HroMenuPage2, TAG_P1_HRO_MENU_PAGE2)
	eez.RegisterClick(P1HroMenuPage3, TAG_P1_HRO_MENU_PAGE3)
	eez.SetLabelSymbol(P2BtnHome, hmi.SYM_HOME, "")
	eez.RegisterClick(P2BtnHome, SCREEN_ID_P1_MENU)
	eez.SetLabelSymbol(P3BtnHome, hmi.SYM_HOME, "")
	eez.RegisterClick(P3BtnHome, SCREEN_ID_P1_MENU)
End Sub

Private Sub LoopEEZ
	eez.Tick
End Sub

Private Sub LCD_TOUCHED(X As ULong, Y As ULong)
	eez.SetTouch(X, Y)
End Sub

Private Sub EEZ_Click(Tag As Int)
	Log("[EEZ_Click] Tag = ", Tag)
	If Tag >= SCREEN_ID_P1_MENU And Tag <= SCREEN_ID_P3_PAGE3 Then
		eez.LoadScreen(Tag)
	Else
		Select Case Tag
			Case TAG_P1_HRO_MENU_PAGE2
				' TODO: Add action logic for TAG_P1_HRO_MENU_PAGE2
				eez.LoadScreen(SCREEN_ID_P2_PAGE2)
			Case TAG_P1_HRO_MENU_PAGE3
				' TODO: Add action logic for TAG_P1_HRO_MENU_PAGE3
				eez.LoadScreen(SCREEN_ID_P3_PAGE3)
		End Select
	End If
End Sub

#If C
void MapObjects(B4R::Object* o) {
	b4r_hmitiles::_p1menu          = (ULong)objects.p1_menu;
	b4r_hmitiles::_p2page2         = (ULong)objects.p2_page2;
	b4r_hmitiles::_p3page3         = (ULong)objects.p3_page3;
	b4r_hmitiles::_p1lbltitle      = (ULong)objects.p1_lbl_title;
	b4r_hmitiles::_p1hromenupage2  = (ULong)objects.p1_hro_menu_page2;
	b4r_hmitiles::_p1hromenupage3  = (ULong)objects.p1_hro_menu_page3;
	b4r_hmitiles::_p2lbltitle      = (ULong)objects.p2_lbl_title;
	b4r_hmitiles::_p2btnhome       = (ULong)objects.p2_btn_home;
	b4r_hmitiles::_p3lbltitle      = (ULong)objects.p3_lbl_title;
	b4r_hmitiles::_p3btnhome       = (ULong)objects.p3_btn_home;
}
#End If
