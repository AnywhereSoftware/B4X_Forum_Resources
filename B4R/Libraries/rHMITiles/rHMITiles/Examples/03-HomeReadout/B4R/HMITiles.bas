B4R=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=4.2
@EndOfDesignText@
' =========================================================================
' Auto-generated B4R Skeleton by CodeBuilder (12/13/2026 16:11:56)
' Source File       : screens.h
' Required Libraries: rCore, rLovyanGFXEx, rEEZStudio, rHMITiles
' =========================================================================

Private Sub Process_Globals
	' Instances (Public to enable direct acces from other modules)
	Public lcd As LovyanGFXEx
	Public eez As EEZStudio
	Public hmi As HMITiles

	' Screen IDs (Matches ScreensEnum in screens.h)
	Private Const SCREEN_ID_P1_MAIN As Int = 1
	Private Const SCREEN_ID_P2_SETTINGS As Int = 2

	' Interactive Button Action Tags (Handled in Sub EEZ_Click)
	Private Const TAG_P2_SWI_BACKLIGHT_SWI_BTN_TOGGLE As Int = 22
	Private Const TAG_P2_SLD_BRIGHTNESS_SLD_BTN_VAL As Int = 24

	' Screen Handles
	Private P1Main As ULong 'ignore
	Private P2Settings As ULong 'ignore

	' Page & Tile Handles (1 Root Handle per UserWidget)
	Public P1LblTitle As ULong 'ignore
	Public P1LblDate As ULong 'ignore
	Public P1LblTime As ULong 'ignore
	Public P1HroSolar As ULong 'ignore
	Public P1HroHouse As ULong 'ignore
	Public P1HroGrid As ULong 'ignore
	Public P1HroBattery As ULong 'ignore
	Public P1LblSub As ULong 'ignore
	Public P1BtnNext As ULong 'ignore
	Public P2BtnHome As ULong 'ignore
	Public P2BtnNext As ULong 'ignore
	Public P2SwiBacklight As ULong 'ignore
	Public P2SwiBacklightSwiBtnToggle As ULong 'ignore
	Public P2SldBrightness As ULong 'ignore
	Public P2SldBrightnessSldBtnVal As ULong 'ignore
	Public P2LblTitle As ULong 'ignore
End Sub

Public Sub Initialize
	Log("[Initialize] Initializing Display & UI...")

	lcd.Initialize("LCD_TOUCHED")
	lcd.DisplayRotation = 1
	lcd.Brightness = 200
	lcd.SetRGBLEDOff

	eez.Initialize(lcd, "EEZ_Click", 480,320)
	hmi.Initialize
	AddLooper("LoopEEZ")

	RunNative("MapObjects", Null)
	SetHMITiles
	SetEEZButtons
End Sub

Private Sub SetHMITiles
	' HomeReadout Tile (p1_hro_solar)
	hmi.SensorReadoutStyle(P1HroSolar, hmi.COLOR_BORDER, hmi.SYM_CHARGE)
	hmi.SensorReadoutSetTitle(P1HroSolar, "SOLAR")
	hmi.SensorReadoutSetValue(P1HroSolar, "0")
	hmi.SensorReadoutSetSub(P1HroSolar, "W")

	' HomeReadout Tile (p1_hro_house)
	hmi.SensorReadoutStyle(P1HroHouse, hmi.COLOR_BORDER, hmi.SYM_HOME)
	hmi.SensorReadoutSetTitle(P1HroHouse, "HOUSE")
	hmi.SensorReadoutSetValue(P1HroHouse, "0")
	hmi.SensorReadoutSetSub(P1HroHouse, "W")

	' HomeReadout Tile (p1_hro_grid)
	hmi.SensorReadoutStyle(P1HroGrid, hmi.COLOR_BORDER, hmi.SYM_UP)
	hmi.SensorReadoutSetTitle(P1HroGrid, "GRID")
	hmi.SensorReadoutSetValue(P1HroGrid, "0")
	hmi.SensorReadoutSetSub(P1HroGrid, "W")

	' HomeReadout Tile (p1_hro_battery)
	hmi.SensorReadoutStyle(P1HroBattery, hmi.COLOR_BORDER, hmi.SYM_BATTERY_FULL)
	hmi.SensorReadoutSetTitle(P1HroBattery, "BATTERY")
	hmi.SensorReadoutSetValue(P1HroBattery, "0")
	hmi.SensorReadoutSetSub(P1HroBattery, "%")

	' SwitchCard Tile (p2_swi_backlight)
	hmi.SwitchCardStyle(P2SwiBacklight, hmi.COLOR_BORDER, lcd.COLOR_GREEN, lcd.COLOR_RED)
	hmi.SwitchCardSetTitle(P2SwiBacklight, "BACKLIGHT")
	hmi.SwitchCardSetSub(P2SwiBacklight, "OFF")
	hmi.SwitchCardSetState(P2SwiBacklight, False)

	' SliderCard Tile (p2_sld_brightness)
	hmi.SliderCardStyle(P2SldBrightness, hmi.COLOR_BORDER, lcd.COLOR_BLUE, 10, 250)
	hmi.SliderCardSetTitle(P2SldBrightness, "BRIGHTNESS")
	hmi.SliderCardSetValue(P2SldBrightness, lcd.Brightness)
	hmi.SliderCardSetSub(P2SldBrightness, "%")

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

Public Sub SetSwitch(Tile As ULong, Checked As Boolean)
	hmi.SwitchCardSetState(Tile, Checked)
End Sub

Public Sub SetSlider(Tile As ULong, Value As Int)
	hmi.SliderCardSetValue(Tile, Value)
End Sub

Private Sub SetEEZButtons
	' Page 1
	eez.SetLabelSymbol(P1BtnNext, hmi.SYM_RIGHT, "")
	eez.RegisterClick(P1BtnNext, SCREEN_ID_P2_SETTINGS)
	eez.RegisterClick(P1BtnNext, SCREEN_ID_P2_SETTINGS)
	' Example clicking on an HomeReadout > goto page settings
	eez.RegisterClick(P1HroSolar, SCREEN_ID_P2_SETTINGS)
	
	' Page 2
	eez.SetLabelSymbol(P2BtnHome, hmi.SYM_HOME, "")
	eez.RegisterClick(P2BtnHome, SCREEN_ID_P1_MAIN)
	eez.SetLabelSymbol(P2BtnNext, hmi.SYM_RIGHT, "")
	eez.RegisterClick(P2BtnNext, SCREEN_ID_P1_MAIN)
	eez.RegisterClick(P2SwiBacklightSwiBtnToggle, TAG_P2_SWI_BACKLIGHT_SWI_BTN_TOGGLE)
	eez.RegisterClick(P2SldBrightnessSldBtnVal, TAG_P2_SLD_BRIGHTNESS_SLD_BTN_VAL)
End Sub

Private Sub LoopEEZ
	eez.Tick
End Sub

Private Sub LCD_TOUCHED(X As ULong, Y As ULong)
	eez.SetTouch(X, Y)
End Sub

Private Sub EEZ_Click(Tag As Int)
	Log("[EEZ_Click] Tag = ", Tag)
	If Tag >= SCREEN_ID_P1_MAIN And Tag <= SCREEN_ID_P2_SETTINGS Then
		eez.LoadScreen(Tag)
	Else If Tag = TAG_P2_SWI_BACKLIGHT_SWI_BTN_TOGGLE Then
		Dim state As Boolean = hmi.SwitchCardGetState(P2SwiBacklight)
		If state Then
			lcd.SetRGBLEDColorBrightness(255,255,255,50)
			hmi.SwitchCardSetSub(P2SwiBacklight, "ON")
		Else
			lcd.SetRGBLEDOff
			hmi.SwitchCardSetSub(P2SwiBacklight, "OFF")
		End If
	Else If Tag = TAG_P2_SLD_BRIGHTNESS_SLD_BTN_VAL Then
		lcd.Brightness = hmi.SliderCardGetValue(P2SldBrightness)
	End If
End Sub

#If C
void MapObjects(B4R::Object* o) {
	b4r_hmitiles::_p1main                      = (ULong)objects.p1_main;
	b4r_hmitiles::_p2settings                  = (ULong)objects.p2_settings;
	b4r_hmitiles::_p1lbltitle                  = (ULong)objects.p1_lbl_title;
	b4r_hmitiles::_p1lbldate                   = (ULong)objects.p1_lbl_date;
	b4r_hmitiles::_p1lbltime                   = (ULong)objects.p1_lbl_time;
	b4r_hmitiles::_p1hrosolar                  = (ULong)objects.p1_hro_solar;
	b4r_hmitiles::_p1hrohouse                  = (ULong)objects.p1_hro_house;
	b4r_hmitiles::_p1hrogrid                   = (ULong)objects.p1_hro_grid;
	b4r_hmitiles::_p1hrobattery                = (ULong)objects.p1_hro_battery;
	b4r_hmitiles::_p1lblsub                    = (ULong)objects.p1_lbl_sub;
	b4r_hmitiles::_p1btnnext                   = (ULong)objects.p1_btn_next;
	b4r_hmitiles::_p2btnhome                   = (ULong)objects.p2_btn_home;
	b4r_hmitiles::_p2btnnext                   = (ULong)objects.p2_btn_next;
	b4r_hmitiles::_p2swibacklight              = (ULong)objects.p2_swi_backlight;
	b4r_hmitiles::_p2swibacklightswibtntoggle  = (ULong)objects.p2_swi_backlight__swi_btn_toggle;
	b4r_hmitiles::_p2sldbrightness             = (ULong)objects.p2_sld_brightness;
	b4r_hmitiles::_p2sldbrightnesssldbtnval    = (ULong)objects.p2_sld_brightness__sld_btn_val;
	b4r_hmitiles::_p2lbltitle                  = (ULong)objects.p2_lbl_title;
}
#End If
