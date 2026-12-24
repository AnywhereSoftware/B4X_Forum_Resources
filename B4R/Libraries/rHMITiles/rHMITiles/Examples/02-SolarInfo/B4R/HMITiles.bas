B4R=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=4.2
@EndOfDesignText@

' =========================================================================
' Auto-generated B4R Skeleton by CodeBuilder (12/09/2026 13:15:55)
' Source File       : screens.h
' Required Libraries: rCore, rLovyanGFXEx, rEEZStudio, rHMITiles
' =========================================================================

Private Sub Process_Globals
	' Instances
	Private lcd As LovyanGFXEx
	Private eez As EEZStudio
	Private hmi As HMITiles

	' Data 
	' Set index for the fields
	' HA entities data set by ParseHAResponse (#12)
	' Private FIELD_COUNT As Byte = 12
	Private Const IDX_POWER_FROM_SOLAR As Int = 0
	Private Const IDX_POWER_TO_HOUSE As Int = 1
	Private Const IDX_POWER_TO_GRID As Int = 2
	Private Const IDX_POWER_FROM_GRID As Int = 3
	Private Const IDX_POWER_TO_BAT As Int = 4
	Private Const IDX_POWER_FROM_BAT As Int = 5
	Private Const IDX_BAT_SOC As Int = 6
	Private Const IDX_YTD_POWER As Int = 7
	Private Const IDX_YTD_GAS As Int = 8
	Private Const IDX_YTD_WATER As Int = 9
	Private Const IDX_DATE As Int = 10   ' e.g. 20261210
	Private Const IDX_TIME As Int = 11   ' e.g. 1026 (HHMM)

	' UI
	' Screen IDs (Matches ScreensEnum in screens.h)
	Private Const SCREEN_ID_MAIN As Int = 1
	Private Const SCREEN_ID_SETTINGS As Int = 2

	' Page & Tile Handles (1 Root Handle per UserWidget)
	Private P1Main As ULong 'ignore
	Private P2Settings As ULong 'ignore

	Private P1LblTitle As ULong 'ignore
	Private P1LblDate As ULong 'ignore
	Private P1LblTime As ULong 'ignore
	Private P1LblSub As ULong 'ignore
	Private P1BtnNext As ULong 'ignore
	Private P1SroPowerfromsolar As ULong 'ignore
	Private P1SroPowertohouse As ULong 'ignore
	Private P1SroPowertogrid As ULong 'ignore
	Private P1SroPowerfromgrid As ULong 'ignore
	Private P1SroPowertobattery As ULong 'ignore
	Private P1SroPowerfrombattery As ULong 'ignore
	Private P1SroPowerbatterychargestate As ULong 'ignore
	Private P1MroYtd As ULong 'ignore
	
	Private P2LblTitle As ULong 'ignore
	Private Const TAG_P2_SLD_BRIGHTNESS_SLD_BTN_VAL As Int = 25
	Private P2SldBrightness As ULong 'ignore
	Private P2SldBrightnessSldBtnVal As ULong 'ignore
	Private Const TAG_P2_SWI_BACKLIGHT_SWI_BTN_TOGGLE As Int = 27
	Private P2SwiBacklight As ULong 'ignore
	Private P2SwiBacklightSwiBtnToggle As ULong 'ignore
	Private P2BtnHome As ULong 'ignore

	' Helper
	Private bc As ByteConverter	'ignore
End Sub

' Initialize
Public Sub Initialize()
	Log("[AppStart] Initializing Display & UI...")

	lcd.Initialize("LCD_TOUCHED")
	lcd.DisplayRotation = 1
	lcd.Brightness = 200
	lcd.SetRGBLEDOff

	eez.Initialize(lcd, "EEZ_Click", 480, 320)
	hmi.Initialize()

	AddLooper("LoopEEZ")

	RunNative("MapObjects", Null)
	Log("[AppStart] MapObjects completed...")

	' HMI Styling & Events
	SetHMITiles
	SetEEZButtons

	hmi.SetText(P1LblTitle, 0, "")
	hmi.SetText(P1LblSub, 0, Main.VERSION)

	Log("[AppStart] completed...")
End Sub

#Region HMITiles
Private Sub InitSensorTile(Tile As ULong, Title As String, Unit As String, Icon As Byte)
	hmi.SensorReadoutStyle(Tile, hmi.COLOR_BORDER, Icon)
	hmi.SensorReadoutSetTitle(Tile, Title)
	hmi.SensorReadoutSetValue(Tile, "0")
	hmi.SensorReadoutSetSub(Tile, Unit)
End Sub

Private Sub SetHMITiles
	InitSensorTile(P1SroPowerfromsolar,          "SOLAR",   "W", hmi.SYM_CHARGE)
	InitSensorTile(P1SroPowertohouse,            "HOUSE",   "W", hmi.SYM_HOME)
	InitSensorTile(P1SroPowertogrid,             "EXPORT",  "W", hmi.SYM_UP)
	InitSensorTile(P1SroPowerfromgrid,           "IMPORT",  "W", hmi.SYM_DOWN)
	InitSensorTile(P1SroPowertobattery,          "BAT CHG", "W", hmi.SYM_PLUS)
	InitSensorTile(P1SroPowerfrombattery,        "BAT DIS", "W", hmi.SYM_MINUS)
	InitSensorTile(P1SroPowerbatterychargestate, "BAT SOC", "%", hmi.SYM_BATTERY_FULL)

	hmi.MultiReadoutStyle(P1MroYtd, hmi.COLOR_BORDER, hmi.SYM_BELL)
	hmi.MultiReadoutSetTitle(P1MroYtd, "YTD")
	hmi.MultiReadoutSetSub(P1MroYtd, "kWh | kWh | M3")

	' SliderCard Tile (p2_sld_backlight)
	hmi.SliderCardStyle(P2SldBrightness, hmi.COLOR_BORDER, hmi.COLOR_INFO, 20, 200)
	hmi.SliderCardSetTitle(P2SldBrightness, "BRIGHTNESS")
	hmi.SliderCardSetValue(P2SldBrightness, lcd.Brightness)
	hmi.SliderCardSetSub(P2SldBrightness, "%")
	' SwitchCard Tile (p2_swi_backlight)
	hmi.SwitchCardStyle(P2SwiBacklight, hmi.COLOR_BORDER, hmi.COLOR_OK, hmi.COLOR_ALARM)
	hmi.SwitchCardSetTitle(P2SwiBacklight, "BACKLIGHT")
	hmi.SwitchCardSetState(P2SwiBacklight, False)
	hmi.SwitchCardSetSub(P2SwiBacklight, "OFF")

End Sub

Private Sub SetEEZButtons
	eez.SetLabelSymbol(P1BtnNext, hmi.SYM_RIGHT, "")
	eez.RegisterClick(P1BtnNext, SCREEN_ID_SETTINGS)
	eez.SetLabelSymbol(P2BtnHome, hmi.SYM_HOME, "")
	eez.RegisterClick(P2BtnHome, SCREEN_ID_MAIN)
	eez.RegisterClick(P2SldBrightnessSldBtnVal, TAG_P2_SLD_BRIGHTNESS_SLD_BTN_VAL)
	eez.RegisterClick(P2SwiBacklightSwiBtnToggle, TAG_P2_SWI_BACKLIGHT_SWI_BTN_TOGGLE)

End Sub

' UpdateHMITiles
' Set the value and state of the several HMITiles.
' Example data CSV string with 12 fields
' 0,109,0,109,0,0,0,336,14559,42,20261210,1023
Public Sub Update(data() As Byte)
	Log("[HMITiles.Update] response=", bc.SubString2(data, 0, Min(200, data.Length))) 'truncate to 200 characters

	' Value Buffer to update the hMITiles values
	Dim idx As Int = 0
	' Split Response by ","
	For Each s() As Byte In bc.Split(data, ",")
		Dim valStr As String = bc.StringFromBytes(bc.Trim(s))
		Dim value As Double = 0
		If IsNumber(valStr) Then value = valStr
		' Dim val() As Byte = NumberFormat(value, 1, 0)
		
		Select idx
			Case IDX_POWER_FROM_SOLAR: 	
				hmi.SensorReadoutSetValue(P1SroPowerfromsolar, NumberFormat(value, 1, 0))
			Case IDX_POWER_TO_HOUSE: 	
				hmi.SensorReadoutSetValue(P1SroPowertohouse, NumberFormat(value, 1, 0))
			Case IDX_POWER_TO_GRID:	 	
				hmi.SensorReadoutSetValue(P1SroPowertogrid, NumberFormat(value, 1, 0))
			Case IDX_POWER_FROM_GRID: 	
				hmi.SensorReadoutSetValue(P1SroPowerfromgrid, NumberFormat(value, 1, 0))
			Case IDX_POWER_TO_BAT: 		
				hmi.SensorReadoutSetValue(P1SroPowertobattery, NumberFormat(value, 1, 0))
			Case IDX_POWER_FROM_BAT:	
				hmi.SensorReadoutSetValue(P1SroPowerfrombattery, NumberFormat(value, 1, 0))
			Case IDX_BAT_SOC:
				hmi.SensorReadoutSetValue(P1SroPowerbatterychargestate, NumberFormat(value, 1, 0))
				If value <= 5 Then
					hmi.SensorReadoutStyle(P1SroPowerbatterychargestate, hmi.COLOR_ALARM, hmi.SYM_BATTERY_EMPTY)
				Else If value <= 25 Then
					hmi.SensorReadoutStyle(P1SroPowerbatterychargestate, hmi.COLOR_BORDER, hmi.SYM_BATTERY_1)
				Else If value <= 50 Then
					hmi.SensorReadoutStyle(P1SroPowerbatterychargestate, hmi.COLOR_BORDER, hmi.SYM_BATTERY_2)
				Else If value <= 75 Then
					hmi.SensorReadoutStyle(P1SroPowerbatterychargestate, hmi.COLOR_BORDER, hmi.SYM_BATTERY_3)
				Else If value <= 100 Then
					hmi.SensorReadoutStyle(P1SroPowerbatterychargestate, hmi.COLOR_BORDER, hmi.SYM_BATTERY_1)
				End If
			Case IDX_YTD_POWER:
				hmi.MultiReadoutSetCell(P1MroYtd, 3, "PWR")
				hmi.MultiReadoutSetCell(P1MroYtd, 4, NumberFormat(value, 1, 0))
			Case IDX_YTD_GAS:
				hmi.MultiReadoutSetCell(P1MroYtd, 1, "GAS")
				hmi.MultiReadoutSetCell(P1MroYtd, 2, NumberFormat(value, 1, 0))				
			Case IDX_YTD_WATER:
				hmi.MultiReadoutSetCell(P1MroYtd, 5, "WTR")
				hmi.MultiReadoutSetCell(P1MroYtd, 6, NumberFormat(value, 1, 0))
			Case IDX_DATE: 				
				hmi.SetText(P1LblDate, 0, valStr)
			Case IDX_TIME: 				
				hmi.SetText(P1LblTime, 0, valStr)
		End Select
		
		idx = idx + 1
	Next
End Sub

#Region EEZ
Private Sub LoopEEZ
	eez.Tick
End Sub

Private Sub EEZ_Click(Tag As Int)
	Log("[EEZ_Click] Tag = ", Tag)
	If Tag >= SCREEN_ID_MAIN And Tag <= SCREEN_ID_SETTINGS Then
		' hmi.TakeScreenshot
		eez.LoadScreen(Tag)
		' --- 4. Add to Sub EEZ_Click ---
	Else If Tag = TAG_P2_SLD_BRIGHTNESS_SLD_BTN_VAL Then
		lcd.Brightness = hmi.SliderCardGetValue(P2SldBrightness)
	Else If Tag = TAG_P2_SWI_BACKLIGHT_SWI_BTN_TOGGLE Then
		If hmi.SwitchCardGetState(P2SwiBacklight) Then
			lcd.SetRGBLEDColorBrightness(0, 50, 0, 100)
			hmi.SwitchCardSetSub(P2SwiBacklight, "ON")
		Else
			lcd.SetRGBLEDOff
			hmi.SwitchCardSetSub(P2SwiBacklight, "OFF")
		End If
	End If
End Sub
#End Region

#Region LCD
Private Sub LCD_TOUCHED(X As ULong, Y As ULong)
	eez.SetTouch(X, Y)
	Log("[LCD_TOUCHED] x=", X, ", y=", Y)
End Sub
#End Region

' CHANGED from _main to _hmitiles
#If C
void MapObjects(B4R::Object* o) {
	b4r_hmitiles::_p1main 						 = (ULong)objects.p1_main;
	b4r_hmitiles::_p2settings 					 = (ULong)objects.p2_settings;

	b4r_hmitiles::_p1lbltitle                    = (ULong)objects.p1_lbl_title;
	b4r_hmitiles::_p1lbldate 					 = (ULong)objects.p1_lbl_date;
	b4r_hmitiles::_p1lbltime 					 = (ULong)objects.p1_lbl_time;
	b4r_hmitiles::_p1btnnext                     = (ULong)objects.p1_btn_next;
	b4r_hmitiles::_p1lblsub                      = (ULong)objects.p1_lbl_sub;
	b4r_hmitiles::_p1sropowerfromsolar           = (ULong)objects.p1_sro_powerfromsolar;
	b4r_hmitiles::_p1sropowertohouse             = (ULong)objects.p1_sro_powertohouse;
	b4r_hmitiles::_p1sropowertogrid              = (ULong)objects.p1_sro_powertogrid;
	b4r_hmitiles::_p1sropowerfromgrid            = (ULong)objects.p1_sro_powerfromgrid;
	b4r_hmitiles::_p1sropowertobattery           = (ULong)objects.p1_sro_powertobattery;
	b4r_hmitiles::_p1sropowerfrombattery         = (ULong)objects.p1_sro_powerfrombattery;
	b4r_hmitiles::_p1sropowerbatterychargestate  = (ULong)objects.p1_sro_powerbatterychargestate;
	b4r_hmitiles::_p1mroytd                      = (ULong)objects.p1_mro_ytd;

	b4r_hmitiles::_p2btnhome                     = (ULong)objects.p2_btn_home;
	b4r_hmitiles::_p2lbltitle                    = (ULong)objects.p2_lbl_title;
	b4r_hmitiles::_p2sldbrightness 				 = (ULong)objects.p2_sld_brightness;
	b4r_hmitiles::_p2sldbrightnesssldbtnval 	 = (ULong)objects.p2_sld_brightness__sld_btn_val;
	b4r_hmitiles::_p2swibacklight 				 = (ULong)objects.p2_swi_backlight;
	b4r_hmitiles::_p2swibacklightswibtntoggle 	 = (ULong)objects.p2_swi_backlight__swi_btn_toggle;

}
#End If
