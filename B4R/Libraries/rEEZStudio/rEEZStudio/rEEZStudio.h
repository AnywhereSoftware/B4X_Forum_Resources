//==============================================
// Library:     rEEZStudio
// Brief:       B4R Wrapper & LVGL 9 Bridge for EEZ Studio C/C++ Bindings
// Description: Initializes LVGL 9, connects display and touch callbacks to rLovyanGFXEx, runs EEZ Studio ui_init()/ui_tick(), and provides generic widget & event helpers.
// Author:      Robert W.B. Linn (c) 2026 MIT — see LICENSE file.
// Date:        20261210
// DependsOn:   lvgl (v9.x), rLovyanGFXEx, EEZ Studio generated files (ui.h, screens.c, etc.)
// Hardware:    ESP32-CYD-SUNTON, B4R 4.10 (64 bit), IDE ESP32 Dev Module, Arduino Board Manager ESP32 3.3.12.
// Changelog:
// 20261129: v0.40 Initial realease
// 20261210: v0.43 Initialize with additional LCD driver argument
//==============================================

#pragma once
#include "B4RDefines.h"
#include "ui.h"

//~Author: Robert W.B. Linn
//~Version: 0.43
//~Event: Click (Tag As Int)
//~Event: ValueChanged (Tag As Int, Value As Int)
namespace B4R
{
	typedef void (*SubVoidInt)(Int Tag);
	typedef void (*SubVoidIntInt)(Int Tag, Int Value);

	//~shortname: EEZStudio
	class B4REEZStudio
	{
		private:
			static SubVoidInt ClickSub;
			static SubVoidIntInt ValueChangedSub;
			static void OnObjClicked(lv_event_t * e);
			static void OnObjValueChanged(lv_event_t * e);

		public:
			/**
			* Initializes LVGL 9, display driver, registers display/touch/click callbacks, and calls EEZ Studio ui_init().
			* Note: Call lcd.Initialize() BEFORE eez.Initialize().
			*/
			void Initialize(Object* Lcd, SubVoidInt ClickSub, Int Width, Int Height);

			/**
			* Updates LVGL timers and EEZ Studio UI/flow state. Call inside B4R AddLooper.
			*/
			void Tick();

			/**
			* Feeds touch coordinates from LCD_TOUCHED(x, y) into LVGL 9.
			*/
			void SetTouch(ULong X, ULong Y);

			/**
			* Registers an LVGL widget for LV_EVENT_CLICKED, forwarding Tag to the B4R Click event.
			*/
			void RegisterClick(ULong Obj, Int Tag);

			/**
			* Registers an LVGL Slider/Switch/Checkbox/Toggle Button for LV_EVENT_VALUE_CHANGED, forwarding Tag and Value (integer or 0/1) to the B4R ValueChanged event.
			*/
			void RegisterValueChanged(SubVoidIntInt ValueChangedSub, ULong Obj, Int Tag);

			/**
			* Sets the text of an LVGL label object.
			*/
			void SetLabelText(ULong Obj, ArrayByte* Text);

			/**
			* Sets the text color of an LVGL label object using a 24-bit RGB hex value (e.g. 0xFF0000).
			*/
			void SetLabelColor(ULong Obj, ULong Color);

			/**
			* Sets the X, Y position of any LVGL object.
			*/
			void SetPos(ULong Obj, int X, int Y);

			/**
			* Shows or hides any LVGL object.
			*/
			void SetVisible(ULong Obj, bool Visible);

			/**
			* Sets the value of an LVGL slider object (with optional smooth animation).
			*/
			void SetSliderValue(ULong Obj, Int Value, bool Animated);

			/**
			* Gets the current integer value of an LVGL slider object.
			*/
			Int GetSliderValue(ULong Obj);

			/**
			* Enables or disables checkable (toggle) mode on an LVGL button object.
			*/
			void SetCheckable(ULong Obj, bool Checkable);

			/**
			* Sets the checked (ON/OFF) state of a Toggle Button, Switch, or Checkbox.
			*/
			void SetChecked(ULong Obj, bool Checked);

			/**
			* Gets the checked (ON/OFF) state of a Toggle Button, Switch, or Checkbox.
			*/
			bool GetChecked(ULong Obj);

			/**
			* Switches to another EEZ Studio screen by 1-based screen index (1 = Main screen, 2 = Page 2, etc.).
			*/
			void LoadScreen(Int ScreenIndex);

			/**
			* Sets the value of an LVGL arc object.
			*/
			void SetArcValue(ULong Obj, Int Value);

			/**
			* Gets the current integer value of an LVGL arc object.
			*/
			Int GetArcValue(ULong Obj);

			/**
			* Sets the value of an LVGL bar object (with optional smooth animation).
			*/
			void SetBarValue(ULong Obj, Int Value, bool Animated);

			/**
			* Sets the needle value on an LVGL 9 Round Scale (Meter) using a child Line object.
			* NeedleLength is the distance in pixels from the center (use negative value to shorten from outer edge, e.g. -15).
			*/
			void SetScaleNeedleValue(ULong ScaleObj, ULong NeedleLineObj, Int NeedleLength, Int Value);

			/**
			* Sets the newline-separated options string of an LVGL dropdown (e.g. "Auto\nHeat\nCool\nOff").
			*/
			void SetDropdownOptions(ULong Obj, ArrayByte* Options);

			/**
			* Sets the selected 0-based index of an LVGL dropdown.
			*/
			void SetDropdownSelected(ULong Obj, UInt Index);

			/**
			* Gets the currently selected 0-based index of an LVGL dropdown.
			*/
			UInt GetDropdownSelected(ULong Obj);

			/**
			* Sets the newline-separated options string of an LVGL roller (e.g. "Living\nBedroom\nKitchen").
			*/
			void SetRollerOptions(ULong Obj, ArrayByte* Options, bool Infinite);

			/**
			* Sets the selected 0-based index of an LVGL roller (with optional smooth animation).
			*/
			void SetRollerSelected(ULong Obj, UInt Index, bool Animated);

			/**
			* Gets the currently selected 0-based index of an LVGL roller.
			*/
			UInt GetRollerSelected(ULong Obj);

			/**
			* Turns an LVGL LED object ON or OFF.
			*/
			void SetLedOn(ULong Obj, bool On);

			/**
			* Sets the brightness of an LVGL LED object (0 = OFF, 255 = full brightness).
			*/
			void SetLedBrightness(ULong Obj, Byte Brightness);

			/**
			* Sets the color of an LVGL LED object using a 24-bit RGB hex value (e.g. 0x00FF00).
			*/
			void SetLedColor(ULong Obj, ULong Color);

			/**
			* Sets the integer value of an LVGL spinbox (stepper) object.
			*/
			void SetSpinboxValue(ULong Obj, Int Value);

			/**
			* Gets the current integer value of an LVGL spinbox (stepper) object.
			*/
			Int GetSpinboxValue(ULong Obj);

			/**
			* Increments an LVGL spinbox (stepper) value by one step.
			*/
			void SpinboxIncrement(ULong Obj);

			/**
			* Decrements an LVGL spinbox (stepper) value by one step.
			*/
			void SpinboxDecrement(ULong Obj);

			/**
			* Sets the text of an LVGL textarea object.
			*/
			void SetTextareaText(ULong Obj, ArrayByte* Text);

			/**
			* Gets the current text of an LVGL textarea object as a B4R byte array.
			*/
			ArrayByte* GetTextareaText(ULong Obj);

			/**
			* Binds an LVGL keyboard object to a target textarea object.
			*/
			void SetKeyboardTextarea(ULong KeyboardObj, ULong TextareaObj);

			/**
			* Adds a new series to an LVGL chart object (using 24-bit RGB hex color) and returns its pointer as ULong.
			*/
			ULong AddChartSeries(ULong ChartObj, ULong Color);

			/**
			* Appends the next integer data point to an LVGL chart series.
			*/
			void SetChartNextValue(ULong ChartObj, ULong SeriesObj, Int Value);

			/**
			* Switches the active tab of an LVGL tabview object by 0-based tab index.
			*/
			void SetTabActive(ULong TabviewObj, UInt Index, bool Animated);

			/**
			* Sets the corner radius (in pixels) for MAIN, INDICATOR, and KNOB parts (e.g., 0 for sharp rectangular sliders/panels).
			*/
			void SetStyleRadius(ULong Obj, Int Radius);

			/**
			* Sets the border width (in pixels) and 24-bit RGB border color (e.g., lcd.COLOR_RED or 0xFF0000) of an object/panel.
			*/
			void SetStyleBorder(ULong Obj, Int Width, ULong Color);

			/**
			 * Sets the background fill color (24-bit RGB, e.g., lcd.COLOR_DARKGREEN) of an object/panel.
			 */
			void SetStyleBgColor(ULong Obj, ULong Color);

			/**
			 * Sets a vertical background gradient (TopColor -> BottomColor) on an object/panel.
			 */
			void SetStyleBgGrad(ULong Obj, ULong TopColor, ULong BottomColor);

			/**
			 * Sets an outer outline frame (Width, 24-bit RGB Color, and Gap Pad in pixels) for double-border cards.
			 */
			void SetStyleOutline(ULong Obj, Int Width, ULong Color, Int Pad);

			/**
			 * Sets the source of an LVGL Image widget (pass pointer to an EEZ Studio LVGL image descriptor).
			 */
			void SetImageSrc(ULong Obj, ULong ImgSrc);

			/**
			 * Sets a label's text to a built-in LVGL Symbol by ID (0..58), with optional suffix text (e.g., " Connected").
			 */
			void SetLabelSymbol(ULong Obj, Byte SymbolId, ArrayByte* Text);


			/**
			 * Built-in LVGL Symbol constants (IDs 0..58) for SetLabelSymbol.
			 */
			static const Byte SYM_AUDIO         = 0;
			static const Byte SYM_VIDEO         = 1;
			static const Byte SYM_LIST          = 2;
			static const Byte SYM_OK            = 3;
			static const Byte SYM_CLOSE         = 4;
			static const Byte SYM_POWER         = 5;
			static const Byte SYM_SETTINGS      = 6;
			static const Byte SYM_HOME          = 7;
			static const Byte SYM_DOWNLOAD      = 8;
			static const Byte SYM_DRIVE         = 9;
			static const Byte SYM_REFRESH       = 10;
			static const Byte SYM_MUTE          = 11;
			static const Byte SYM_VOLUME_MID    = 12;
			static const Byte SYM_VOLUME_MAX    = 13;
			static const Byte SYM_IMAGE         = 14;
			static const Byte SYM_TINT          = 15;
			static const Byte SYM_PREV          = 16;
			static const Byte SYM_PLAY          = 17;
			static const Byte SYM_PAUSE         = 18;
			static const Byte SYM_STOP          = 19;
			static const Byte SYM_NEXT          = 20;
			static const Byte SYM_EJECT         = 21;
			static const Byte SYM_LEFT          = 22;
			static const Byte SYM_RIGHT         = 23;
			static const Byte SYM_PLUS          = 24;
			static const Byte SYM_MINUS         = 25;
			static const Byte SYM_EYE_OPEN      = 26;
			static const Byte SYM_EYE_CLOSE     = 27;
			static const Byte SYM_WARNING       = 28;
			static const Byte SYM_SHUFFLE       = 29;
			static const Byte SYM_UP            = 30;
			static const Byte SYM_DOWN          = 31;
			static const Byte SYM_LOOP          = 32;
			static const Byte SYM_DIRECTORY     = 33;
			static const Byte SYM_UPLOAD        = 34;
			static const Byte SYM_CALL          = 35;
			static const Byte SYM_CUT           = 36;
			static const Byte SYM_COPY          = 37;
			static const Byte SYM_SAVE          = 38;
			static const Byte SYM_CHARGE        = 39;
			static const Byte SYM_PASTE         = 40;
			static const Byte SYM_BELL          = 41;
			static const Byte SYM_KEYBOARD      = 42;
			static const Byte SYM_GPS           = 43;
			static const Byte SYM_FILE          = 44;
			static const Byte SYM_WIFI          = 45;
			static const Byte SYM_BATTERY_FULL  = 46;
			static const Byte SYM_BATTERY_3     = 47;
			static const Byte SYM_BATTERY_2     = 48;
			static const Byte SYM_BATTERY_1     = 49;
			static const Byte SYM_BATTERY_EMPTY = 50;
			static const Byte SYM_USB           = 51;
			static const Byte SYM_BLUETOOTH     = 52;
			static const Byte SYM_TRASH         = 53;
			static const Byte SYM_EDIT          = 54;
			static const Byte SYM_BACKSPACE     = 55;
			static const Byte SYM_SD_CARD       = 56;
			static const Byte SYM_NEW_LINE      = 57;
			static const Byte SYM_DUMMY         = 58;


			/**
			 * CUSTOM WIDGETS see rHMITiles
			 */

	};
}
