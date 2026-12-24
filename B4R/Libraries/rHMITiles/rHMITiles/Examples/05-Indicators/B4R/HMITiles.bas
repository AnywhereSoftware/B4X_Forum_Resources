B4R=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=4.2
@EndOfDesignText@
' =========================================================================
' Auto-generated B4R Skeleton by CodeBuilder (12/20/2026 11:37:51)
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

	' Screen Handles
	Public P1Main As ULong 'ignore

	' Page & Tile Handles (1 Root Handle per UserWidget)
	Public P1LblTitle As ULong 'ignore
	Public P1Ind1 As ULong 'ignore
	Public P1Ind2 As ULong 'ignore
	Public P1Ind3 As ULong 'ignore
	Public P1LblSub As ULong 'ignore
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
End Sub

Private Sub LoopEEZ
	eez.Tick
End Sub

Private Sub LCD_TOUCHED(X As ULong, Y As ULong)
	eez.SetTouch(X, Y)
End Sub

Private Sub EEZ_Click(Tag As Int)
	Log("[EEZ_Click] Tag = ", Tag)
	If Tag >= SCREEN_ID_P1_MAIN And Tag <= SCREEN_ID_P1_MAIN Then
		eez.LoadScreen(Tag)
	Else
		Select Case Tag
		End Select
	End If
End Sub

#If C
void MapObjects(B4R::Object* o) {
	b4r_hmitiles::_p1main      = (ULong)objects.p1_main;
	b4r_hmitiles::_p1lbltitle  = (ULong)objects.p1_lbl_title;
	b4r_hmitiles::_p1ind1      = (ULong)objects.p1_ind1;
	b4r_hmitiles::_p1ind2      = (ULong)objects.p1_ind2;
	b4r_hmitiles::_p1ind3      = (ULong)objects.p1_ind3;
	b4r_hmitiles::_p1lblsub    = (ULong)objects.p1_lbl_sub;
}
#End If
