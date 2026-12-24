//==============================================
// Library:     rHMITiles
// Brief:       Industrial IoT & Smart-Home HMI Tiles for rEEZStudio (LVGL 9 / ESP32)
// Description: Initializes LVGL 9, connects display and touch callbacks to rLovyanGFXEx, runs EEZ Studio ui_init()/ui_tick(), and provides generic widget & event helpers.
// Author:      Robert W.B. Linn (c) 2026 MIT - see LICENSE.
// Date:        20261221
// Software:	B4R 4.10 (64 bit), Arduino Board Manager ESP32 3.3.12, EEZ Studio 0.29.0
// DependsOn:   lvgl (v9.x), rLovyanGFXEx, EEZ Studio generated files (ui.h, screens.c, etc.)
// Hardware:    ESP32-CYD-SUNTON (ESP32 Dev Module), 
//==============================================

#pragma once
#include "B4RDefines.h"
#include <lvgl.h>

//~version: 1.4
//~shortname: HMITiles
namespace B4R {
    class B4RHMITiles {
    public:

		// =====================================================================
        // Initialize
        // =====================================================================

		// Init the instance.
        void Initialize();
		
		// =====================================================================
        // Generic Tile Helpers (Works across all compatible HMITiles)
        // =====================================================================

        // Sets the card border color on any HMITile.
        void SetBorder(ulong tileHandle, ulong borderColor);
        // Sets the top title text on any HMITile with a title label.
        void SetTitle(ulong tileHandle, B4RString* title);
        // Sets the bottom subtitle text on any HMITile with a subtitle label.
        void SetSub(ulong tileHandle, B4RString* sub);
        // Sets the primary numeric value / state / index on any HMITile.
        void SetValue(ulong tileHandle, Long val);
        // Reads the current integer value / state / index from any HMITile.
        Long GetValue(ulong tileHandle);
		// Sets text on the Nth label (0-based index) inside any HMITile.
        void SetText(ulong tileHandle, Int index, B4RString* text);
        // Captures the active LVGL screen as a 16-bit RGB565 BMP and streams it over Serial.
        void TakeScreenshot();

		// HMITILES (USER_WIDGETS)

		// =====================================================================
        // 1. SensorReadout Setters (1 Handle: P4Sr1)
        // =====================================================================

        // Styles the SensorReadout card border, optional symbol icon, and text colors.
        void SensorReadoutStyle(ulong tileHandle, ulong borderColor, Byte symIcon);
        // Sets the top title text of the SensorReadout tile.
        void SensorReadoutSetTitle(ulong tileHandle, B4RString* title);
        // Sets the large center readout text value.
        void SensorReadoutSetValue(ulong tileHandle, B4RString* value);
        // Sets the bottom subtitle or engineering unit text.
        void SensorReadoutSetSub(ulong tileHandle, B4RString* sub);
        // Parses and returns the current integer readout value.
        Int SensorReadoutGetValue(ulong tileHandle);

        // =====================================================================
        // 2. DeviationBar Setters (1 Handle: P2Devbar1)
        // =====================================================================

        // Styles the DeviationBar card border and nominal status color.
        void DeviationBarStyle(ulong tileHandle, ulong borderColor, ulong colOk);
        // Updates PV, SP, deviation bar deflection, and warning/alarm threshold colors.
        void DeviationBarSetValues(ulong tileHandle, Int pv, Int sp, Int dev, Int maxDev, Int warnDev, Int alarmDev, ulong colOk, ulong colWarn, ulong colAlarm);
		// Set the title
		void DeviationBarSetTitle(ulong tileHandle, B4RString* title);
		// Sets PV
		void DeviationBarSetValue(ulong tileHandle, B4RString* value);
		// Sets the sub title
		void DeviationBarSetSub(ulong tileHandle, B4RString* sub);
		// Returns the current Process Variable (PV) value.
		Int DeviationBarGetValue(ulong tileHandle);
        // Returns the current Process Variable (PV) value.
        Int DeviationBarGetPV(ulong tileHandle);
        // Returns the current Setpoint (SP) value.
        Int DeviationBarGetSP(ulong tileHandle);
        // Returns the current signed deviation (PV - SP) value.
        Int DeviationBarGetDev(ulong tileHandle);

        // =====================================================================
        // 3. PIDFaceplate (1 Handle: P3Pidfp1)
        // =====================================================================

        // Applies card, bar, setpoint marker, and button styling to a PIDFaceplate tile.
        void PIDFaceplateStyle(ulong tileHandle, ulong borderColor, ulong colOk, ulong colSp);
        // Sets the top header title text of a PIDFaceplate tile.
        void PIDFaceplateSetTitle(ulong tileHandle, B4RString* title);
        // Sets the bottom footer subtitle text of a PIDFaceplate tile.
        void PIDFaceplateSetSub(ulong tileHandle, B4RString* sub);
        // Updates PV, SP, DEV, and Valve output together on a PIDFaceplate tile.
        void PIDFaceplateSetValues(ulong tileHandle, float pv, float sp, float dev, Int valvePct, float minVal, float maxVal);
        // Sets the Process Value (PV) readout and vertical bar level within [minVal, maxVal].
        void PIDFaceplateSetPV(ulong tileHandle, float pv, float minVal, float maxVal);
        // Sets the Setpoint (SP) readout and aligns the horizontal pointer tick within [minVal, maxVal].
        void PIDFaceplateSetSP(ulong tileHandle, float sp, float minVal, float maxVal);
        // Sets the Deviation (DEV) readout and updates PV bar/deviation status color.
        void PIDFaceplateSetDEV(ulong tileHandle, float dev);
        // Sets the Valve output percentage (0..100%) readout and horizontal progress bar.
        void PIDFaceplateSetValve(ulong tileHandle, Int valvePct);
        // Returns the current Process Value (PV) displayed on the PIDFaceplate tile.
        float PIDFaceplateGetPV(ulong tileHandle);
        // Returns the current Setpoint (SP) displayed on the PIDFaceplate tile.
        float PIDFaceplateGetSP(ulong tileHandle);
        // Returns the current Deviation (DEV) displayed on the PIDFaceplate tile.
        float PIDFaceplateGetDEV(ulong tileHandle);
        // Returns the current Valve output percentage (0..100) displayed on the PIDFaceplate tile.
        Int PIDFaceplateGetValve(ulong tileHandle);
 
        // =====================================================================
        // 4. Gauge Setters (1 Handle: P5Gag1)
        // =====================================================================

        // Styles the Gauge card border and active arc indicator color.
        void GaugeStyle(ulong tileHandle, ulong borderColor, ulong arcColor);
        // Sets the top title text of the Gauge tile.
        void GaugeSetTitle(ulong tileHandle, B4RString* title);
        // Sets the Gauge value, min/max range, and arc indicator color.
        void GaugeSetValue(ulong tileHandle, Int val, Int minVal, Int maxVal, ulong arcColor);
        // Sets the bottom subtitle or unit text of the Gauge tile.
        void GaugeSetSub(ulong tileHandle, B4RString* unit);
        // Returns the current integer value of the Gauge.
        Int GaugeGetValue(ulong tileHandle);

        // =====================================================================
        // 5. Spinbox Setters & Step Actions (1 Handle: P6Spb1)
        // =====================================================================

        // Styles the Spinbox card border, button color, min/max range, and step size.
        void SpinboxStyle(ulong tileHandle, ulong borderColor, ulong btnColor, Int minVal, Int maxVal, Int stepVal);
        // Sets the top title text of the Spinbox tile.
        void SpinboxSetTitle(ulong tileHandle, B4RString* title);
        // Sets the bottom subtitle / unit text of the Spinbox tile.
        void SpinboxSetSub(ulong tileHandle, B4RString* sub);
        // Sets the current integer value of the Spinbox.
        void SpinboxSetValue(ulong tileHandle, Int val);
        // Returns the current integer value of the Spinbox.
        Int  SpinboxGetValue(ulong tileHandle);
        // Increments the Spinbox value by one step and returns the new value.
        Int  SpinboxIncrement(ulong tileHandle);
        // Decrements the Spinbox value by one step and returns the new value.
        Int  SpinboxDecrement(ulong tileHandle);
        // Returns the configured minimum value of the Spinbox.
        Int  SpinboxGetMin(ulong tileHandle);
        // Returns the configured maximum value of the Spinbox.
        Int  SpinboxGetMax(ulong tileHandle);

        // =====================================================================
        // 6. TrendChart Setters & Getters (1 Handle: P7Cht1)
        // =====================================================================

        // Styles the TrendChart card border, line color, and Y-axis range.
        void TrendChartStyle(ulong tileHandle, ulong borderColor, ulong lineColor, Int minVal, Int maxVal);
        // Sets the top title text of the TrendChart tile.
        void TrendChartSetTitle(ulong tileHandle, B4RString* title);
        // Sets the bottom subtitle / unit text of the TrendChart tile.
        void TrendChartSetSub(ulong tileHandle, B4RString* sub);
        // Appends a new sample value and scrolls the TrendChart left.
        void TrendChartAddValue(ulong tileHandle, Int val);
        // Clears all points on the TrendChart back to LV_CHART_POINT_NONE.
        void TrendChartClear(ulong tileHandle);
        // Returns the most recently added point value on the TrendChart.
        Int  TrendChartGetLastValue(ulong tileHandle);
        // Returns the number of points configured on the TrendChart.
        Int TrendChartCount(ulong tileHandle);
        // Sets the rolling number of sample points displayed on the TrendChart.
        void TrendChartSetCount(ulong tileHandle, Int count);
        // Copies the TrendChart Y-values into an Int() array and returns the count copied.
        Int TrendChartGetPoints(ulong tileHandle, ArrayInt* outPoints);
		// Returns the number of actual plotted samples currently on the TrendChart.
		Int TrendChartSampleCount(ulong tileHandle);
		
        // =====================================================================
        // 7. SwitchCard Setters & Getters (1 Handle: P8Swi1)
        // =====================================================================

        // Styles the SwitchCard border and ON/OFF switch colors.
        void SwitchCardStyle(ulong tileHandle, ulong borderColor, ulong onColor, ulong offColor);
        // Sets the top title text of the SwitchCard tile.
        void SwitchCardSetTitle(ulong tileHandle, B4RString* title);
        // Sets the bottom subtitle / state text of the SwitchCard tile.
        void SwitchCardSetSub(ulong tileHandle, B4RString* sub);
		// Sets the switch state (True = ON, False = OFF) using the colors configured in SwitchCardStyle.
		void SwitchCardSetState(ulong tileHandle, bool isOn);
		// Returns True if the SwitchCard is currently ON (Checked), otherwise False.
        bool SwitchCardGetState(ulong tileHandle);

        // =====================================================================
        // 8. ListBox Setters & Getters (1 Handle: P1Lst1)
        // =====================================================================

        // Styles the ListBox card border and selected row highlight color.
        void ListBoxStyle(ulong tileHandle, ulong borderColor, ulong selectColor);
        // Sets the top title text of the ListBox tile.
        void ListBoxSetTitle(ulong tileHandle, B4RString* title);
        // Sets the bottom subtitle / hint text of the ListBox tile.
        void ListBoxSetSub(ulong tileHandle, B4RString* sub);
        // Sets the ListBox items from a B4R String array (Array As String(...)).
        void ListBoxSetItems(ulong tileHandle, ArrayObject* items);
        // Selects an item by 0-based index.
        void ListBoxSetSelectedIndex(ulong tileHandle, Int index);
        // Returns the currently selected 0-based item index.
        Int  ListBoxGetSelectedIndex(ulong tileHandle);
        // Returns the currently selected item text.
        B4RString* ListBoxGetSelectedText(ulong tileHandle);
		// Clears all items from the ListBox.
		void ListBoxClear(ulong tileHandle);

        // =====================================================================
        // 9. AlarmBanner Setters & Getters (1 Handle: P10Alm1)
        // =====================================================================

        // Styles the AlarmBanner card border for normal state.
        void AlarmBannerStyle(ulong tileHandle, ulong borderColor);
        // Sets the top title text of the AlarmBanner tile.
        void AlarmBannerSetTitle(ulong tileHandle, B4RString* title);
        // Sets the bottom subtitle / detail message of the AlarmBanner tile.
        void AlarmBannerSetSub(ulong tileHandle, B4RString* sub);
        // Sets alarm level (0=OK, 1=WARN, 2=ALARM), badge text, and active color.
        void AlarmBannerSetState(ulong tileHandle, Int level, B4RString* stateText, ulong stateColor);
        // Returns the current alarm level (0=OK, 1=WARN, 2=ALARM).
        Int  AlarmBannerGetState(ulong tileHandle);

        // =====================================================================
		// 10. SliderCard Setters & Getters (1 Handle: P11Sld1)
        // =====================================================================

        // Styles the SliderCard border, fill color, and min/max range.
        void SliderCardStyle(ulong tileHandle, ulong borderColor, ulong fillColor, Int minVal, Int maxVal);
        // Sets the top title text of the SliderCard tile.
        void SliderCardSetTitle(ulong tileHandle, B4RString* title);
        // Sets the bottom subtitle / unit text of the SliderCard tile.
        void SliderCardSetSub(ulong tileHandle, B4RString* sub);
        // Sets the SliderCard value and updates its center value label.
        void SliderCardSetValue(ulong tileHandle, Int val);
        // Returns the current integer value of the SliderCard and syncs its label.
        Int  SliderCardGetValue(ulong tileHandle);

		// =========================================================================
		// 11. INDICATOR CARD (ind) — Single-LED Status Beacon & Tactile Button
		// =========================================================================

		void IndicatorCardStyle(ulong tileHandle, ulong borderColor, ulong ledOnColor, Byte symIcon);
		void IndicatorCardSetTitle(ulong tileHandle, B4RString* title);
		void IndicatorCardSetState(ulong tileHandle, bool isOn, B4RString* subText);
		void IndicatorCardSetSub(ulong tileHandle, B4RString* subText);
		bool IndicatorCardGetState(ulong tileHandle);

		// =========================================================================
		// 12. MultiReadout (mro) — 120x120 3x2 String Grid
		// =========================================================================

		void MultiReadoutStyle(ulong tileHandle, ulong borderColor, Byte symIcon);
		void MultiReadoutSetTitle(ulong tileHandle, B4RString* text);
		void MultiReadoutSetSub(ulong tileHandle, B4RString* text);
		void MultiReadoutSetCell(ulong tileHandle, Byte cellIndex, B4RString* text);
		void MultiReadoutSetCellColor(ulong tileHandle, Byte cellIndex, ulong color);
		void MultiReadoutSetAllCells(ulong tileHandle, B4RString* c1, B4RString* c2, B4RString* c3, B4RString* c4, B4RString* c5, B4RString* c6);
		B4RString* MultiReadoutGetTitle(ulong tileHandle);
		B4RString* MultiReadoutGetSub(ulong tileHandle);
		B4RString* MultiReadoutGetCell(ulong tileHandle, Byte cellIndex);

        // =====================================================================
        // CONSTANTS
        // =====================================================================

        // Light Palette Constants (24-bit RGB with 0xFF alpha)
		static const ULong COLOR_NONE   	= 0x00000000; // No Border / Transparent
        static const ULong COLOR_BORDER 	= 0xFF94A3B8; // Neutral Slate
        static const ULong COLOR_OK     	= 0xFF0F766E; // Muted Teal
        static const ULong COLOR_WARN   	= 0xFFD97706; // Amber
        static const ULong COLOR_ALARM  	= 0xFFDC2626; // Signal Red
        static const ULong COLOR_INFO   	= 0xFF0369A1; // Deep Industrial Blue
        static const ULong COLOR_BLACK  	= 0xFF000000; // Pure Black
        static const ULong COLOR_WHITE  	= 0xFFFFFFFF; // Pure White

		// Standard IIoT Status Colors
		static const ULong COLOR_GREEN		= 0xFF22C55E;
		static const ULong COLOR_AMBER		= 0xFFF59E0B;
		static const ULong COLOR_RED		= 0xFFEF4444;
		static const ULong COLOR_CYAN		= 0xFF38BDF8;

		// LVGL Built-in Symbol Constants (Matches mapLVGLSymbol in rHMITiles.cpp)
		static const Byte SYM_AUDIO         = 0x00;
		static const Byte SYM_VIDEO         = 0x01;
		static const Byte SYM_LIST          = 0x02;
		static const Byte SYM_OK            = 0x03;
		static const Byte SYM_CLOSE         = 0x04;
		static const Byte SYM_POWER         = 0x05;
		static const Byte SYM_SETTINGS      = 0x06;
		static const Byte SYM_HOME          = 0x07;
		static const Byte SYM_DOWNLOAD      = 0x08;
		static const Byte SYM_DRIVE         = 0x09;
		static const Byte SYM_REFRESH       = 0x0A;
		static const Byte SYM_MUTE          = 0x0B;
		static const Byte SYM_VOLUME_MID    = 0x0C;
		static const Byte SYM_VOLUME_MAX    = 0x0D;
		static const Byte SYM_IMAGE         = 0x0E;
		static const Byte SYM_TINT          = 0x0F;
		static const Byte SYM_PREV          = 0x10;
		static const Byte SYM_PLAY          = 0x11;
		static const Byte SYM_PAUSE         = 0x12;
		static const Byte SYM_STOP          = 0x13;
		static const Byte SYM_NEXT          = 0x14;
		static const Byte SYM_EJECT         = 0x15;
		static const Byte SYM_LEFT          = 0x16;
		static const Byte SYM_RIGHT         = 0x17;
		static const Byte SYM_PLUS          = 0x18;
		static const Byte SYM_MINUS         = 0x19;
		static const Byte SYM_EYE_OPEN      = 0x1A;
		static const Byte SYM_EYE_CLOSE     = 0x1B;
		static const Byte SYM_WARNING       = 0x1C;
		static const Byte SYM_SHUFFLE       = 0x1D;
		static const Byte SYM_UP            = 0x1E;
		static const Byte SYM_DOWN          = 0x1F;
		static const Byte SYM_LOOP          = 0x20;
		static const Byte SYM_DIRECTORY     = 0x21;
		static const Byte SYM_UPLOAD        = 0x22;
		static const Byte SYM_CALL          = 0x23;
		static const Byte SYM_CUT           = 0x24;
		static const Byte SYM_COPY          = 0x25;
		static const Byte SYM_CHARGE        = 0x26;
		static const Byte SYM_PASTE         = 0x27;
		static const Byte SYM_BELL          = 0x28;
		static const Byte SYM_KEYBOARD      = 0x29;
		static const Byte SYM_GPS           = 0x2A;
		static const Byte SYM_FILE          = 0x2B;
		static const Byte SYM_WIFI          = 0x2C;
		static const Byte SYM_BATTERY_FULL  = 0x2D;
		static const Byte SYM_BATTERY_3     = 0x2E;
		static const Byte SYM_BATTERY_2     = 0x2F;
		static const Byte SYM_BATTERY_1     = 0x30;
		static const Byte SYM_BATTERY_EMPTY = 0x31;
		static const Byte SYM_USB           = 0x32;
		static const Byte SYM_BLUETOOTH     = 0x33;
		static const Byte SYM_TRASH         = 0x34;
		static const Byte SYM_EDIT          = 0x35;
		static const Byte SYM_BACKSPACE     = 0x36;
		static const Byte SYM_SD_CARD       = 0x37;
		static const Byte SYM_NEW_LINE      = 0x38;
		static const Byte SYM_NONE          = 0xFF;

 };
}
