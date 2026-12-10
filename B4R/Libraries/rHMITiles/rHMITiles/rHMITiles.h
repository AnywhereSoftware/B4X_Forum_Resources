#pragma once
#include "B4RDefines.h"
#include <lvgl.h>

//~version: 1.00
//~shortname: HMITiles
namespace B4R {
    class B4RHMITiles {
    public:
		
		// Unified Default Theme Colors for B4R (24-bit RGB888)
        static const ulong COLOR_BORDER = 0x475569; // Default Slate Card Border
        static const ulong COLOR_OK     = 0x22C55E; // Industrial Emerald Green
        static const ulong COLOR_WARN   = 0xFACC15; // Industrial Amber Yellow
        static const ulong COLOR_ALARM  = 0xEF4444; // Industrial Signal Red
        static const ulong COLOR_ACCENT = 0x0284C7; // Industrial Cyan/Blue

        void Initialize();

		// =====================================================================
        // Generic Tile Helpers (Works across all compatible HMITiles)
        // =====================================================================

        // Sets the card border color on any HMITile.
        void SetBorder(ulong tileHandle, ulong borderColor);
        // Sets the top title text on any HMITile with a title label.
        void SetTitle(ulong tileHandle, ArrayByte* title);
        // Sets the bottom subtitle text on any HMITile with a subtitle label.
        void SetSub(ulong tileHandle, ArrayByte* sub);
        // Sets the primary numeric value / state / index on any HMITile.
        void SetValue(ulong tileHandle, Int val);
        // Reads the current integer value / state / index from any HMITile.
        Int  GetValue(ulong tileHandle);
		// Sets text on the Nth label (0-based index) inside any HMITile.
        void SetText(ulong tileHandle, Int index, ArrayByte* text);

        // Captures the active LVGL screen as a 16-bit RGB565 BMP and streams it over Serial.
        void TakeScreenshot();

		// =====================================================================
        // 1. SensorReadout Setters (1 Handle: P4Sr1)
        // =====================================================================

        // Styles the SensorReadout card border, optional symbol icon, and text colors.
        void SensorReadoutStyle(ulong tileHandle, ulong borderColor, Byte symIcon);
        // Sets the top title text of the SensorReadout tile.
        void SensorReadoutSetTitle(ulong tileHandle, ArrayByte* title);
        // Sets the large center readout text value.
        void SensorReadoutSetValue(ulong tileHandle, ArrayByte* value);
        // Sets the bottom subtitle or engineering unit text.
        void SensorReadoutSetSub(ulong tileHandle, ArrayByte* sub);
        // Parses and returns the current integer readout value.
        Int SensorReadoutGetValue(ulong tileHandle);

        // =====================================================================
        // 2. DeviationBar Setters (1 Handle: P2Devbar1)
        // =====================================================================

        // Styles the DeviationBar card border and nominal status color.
        void DeviationBarStyle(ulong tileHandle, ulong borderColor, ulong colOk);
        // Updates PV, SP, deviation bar deflection, and warning/alarm threshold colors.
        void DeviationBarSetValues(ulong tileHandle, Int pv, Int sp, Int dev, Int maxDev, Int warnDev, Int alarmDev, ulong colOk, ulong colWarn, ulong colAlarm);
        // Returns the current Process Variable (PV) value.
        Int DeviationBarGetPV(ulong tileHandle);
        // Returns the current Setpoint (SP) value.
        Int DeviationBarGetSP(ulong tileHandle);
        // Returns the current signed deviation (PV - SP) value.
        Int DeviationBarGetDev(ulong tileHandle);

        // =====================================================================
        // 3. PIDFaceplate Setters (1 Handle: P3Pidfp1)
        // =====================================================================

        // Styles the PIDFaceplate card border, PV bar color, and SP bar color.
        void PIDFaceplateStyle(ulong tileHandle, ulong borderColor, ulong colOk, ulong colSp);
        // Updates PV, SP, deviation readout, and output valve percentage (0-100%).
        void PIDFaceplateSetValues(ulong tileHandle, Int pv, Int sp, Int dev, Int valvePct, Int minVal, Int maxVal);
        // Returns the current Process Variable (PV) value.
        Int PIDFaceplateGetPV(ulong tileHandle);
        // Returns the current Setpoint (SP) value.
        Int PIDFaceplateGetSP(ulong tileHandle);
        // Returns the current signed deviation value.
        Int PIDFaceplateGetDev(ulong tileHandle);
        // Returns the current control valve output percentage (0-100%).
        Int PIDFaceplateGetValve(ulong tileHandle);
 
        // =====================================================================
        // 4. Gauge Setters (1 Handle: P5Gag1)
        // =====================================================================

        // Styles the Gauge card border and active arc indicator color.
        void GaugeStyle(ulong tileHandle, ulong borderColor, ulong arcColor);
        // Sets the top title text of the Gauge tile.
        void GaugeSetTitle(ulong tileHandle, ArrayByte* title);
        // Sets the Gauge value, min/max range, and arc indicator color.
        void GaugeSetValue(ulong tileHandle, Int val, Int minVal, Int maxVal, ulong arcColor);
        // Sets the bottom subtitle or unit text of the Gauge tile.
        void GaugeSetSub(ulong tileHandle, ArrayByte* unit);
        // Returns the current integer value of the Gauge.
        Int GaugeGetValue(ulong tileHandle);

        // =====================================================================
        // 5. Spinbox Setters & Step Actions (1 Handle: P6Spb1)
        // =====================================================================

        // Styles the Spinbox card border, button color, min/max range, and step size.
        void SpinboxStyle(ulong tileHandle, ulong borderColor, ulong btnColor, Int minVal, Int maxVal, Int stepVal);
        // Sets the top title text of the Spinbox tile.
        void SpinboxSetTitle(ulong tileHandle, ArrayByte* title);
        // Sets the bottom subtitle / unit text of the Spinbox tile.
        void SpinboxSetSub(ulong tileHandle, ArrayByte* sub);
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
        void TrendChartSetTitle(ulong tileHandle, ArrayByte* title);
        // Sets the bottom subtitle / unit text of the TrendChart tile.
        void TrendChartSetSub(ulong tileHandle, ArrayByte* sub);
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
        void SwitchCardSetTitle(ulong tileHandle, ArrayByte* title);
        // Sets the bottom subtitle / state text of the SwitchCard tile.
        void SwitchCardSetSub(ulong tileHandle, ArrayByte* sub);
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
        void ListBoxSetTitle(ulong tileHandle, ArrayByte* title);
        // Sets the bottom subtitle / hint text of the ListBox tile.
        void ListBoxSetSub(ulong tileHandle, ArrayByte* sub);
        // Sets the ListBox items from a B4R String array (Array As String(...)).
        void ListBoxSetItems(ulong tileHandle, ArrayObject* items);
        // Selects an item by 0-based index.
        void ListBoxSetSelectedIndex(ulong tileHandle, Int index);
        // Returns the currently selected 0-based item index.
        Int  ListBoxGetSelectedIndex(ulong tileHandle);
        // Copies the currently selected item text into outText and returns its length.
        Int  ListBoxGetSelectedText(ulong tileHandle, ArrayByte* outText);
		// Clears all items from the ListBox.
		void ListBoxClear(ulong tileHandle);

        // =====================================================================
        // 9. AlarmBanner Setters & Getters (1 Handle: P10Alm1)
        // =====================================================================

        // Styles the AlarmBanner card border for normal state.
        void AlarmBannerStyle(ulong tileHandle, ulong borderColor);
        // Sets the top title text of the AlarmBanner tile.
        void AlarmBannerSetTitle(ulong tileHandle, ArrayByte* title);
        // Sets the bottom subtitle / detail message of the AlarmBanner tile.
        void AlarmBannerSetSub(ulong tileHandle, ArrayByte* sub);
        // Sets alarm level (0=OK, 1=WARN, 2=ALARM), badge text, and active color.
        void AlarmBannerSetState(ulong tileHandle, Int level, ArrayByte* stateText, ulong stateColor);
        // Returns the current alarm level (0=OK, 1=WARN, 2=ALARM).
        Int  AlarmBannerGetState(ulong tileHandle);

        // =====================================================================
		// 10. SliderCard Setters & Getters (1 Handle: P11Sld1)
        // =====================================================================

        // Styles the SliderCard border, fill color, and min/max range.
        void SliderCardStyle(ulong tileHandle, ulong borderColor, ulong fillColor, Int minVal, Int maxVal);
        // Sets the top title text of the SliderCard tile.
        void SliderCardSetTitle(ulong tileHandle, ArrayByte* title);
        // Sets the bottom subtitle / unit text of the SliderCard tile.
        void SliderCardSetSub(ulong tileHandle, ArrayByte* sub);
        // Sets the SliderCard value and updates its center value label.
        void SliderCardSetValue(ulong tileHandle, Int val);
        // Returns the current integer value of the SliderCard and syncs its label.
        Int  SliderCardGetValue(ulong tileHandle);

        // =====================================================================
 };
}
