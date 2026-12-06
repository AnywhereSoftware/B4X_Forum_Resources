//==============================================
// Library:     rEEZStudio
// Brief:       B4R Wrapper & LVGL 9 Bridge for EEZ Studio C/C++ Bindings
// Description: Initializes LVGL 9, connects display and touch callbacks to rLovyanGFXEx, runs EEZ Studio ui_init()/ui_tick(), and provides generic widget & event helpers.
// Author:      Robert W.B. Linn (c) 2026 MIT — see LICENSE file.
// Date:        20261129
// DependsOn:   lvgl (v9.x), rLovyanGFXEx, EEZ Studio generated files (ui.h, screens.c, etc.)
// Hardware:    ESP32-CYD-SUNTON, B4R 4.10 (64 bit), IDE ESP32 Dev Module, Arduino Board Manager ESP32 3.3.12.
// Changelog:
// 20261125: v0.10 Initial placeholder
// 20261126: v0.20 Added LVGL 9 display flush bridge to rLovyanGFXEx::PushImage and Tick()
// 20261126: v0.21 Dynamic Width/Height in Initialize(Width, Height)
// 20261127: v0.22 Added SetTouch(X, Y) LVGL 9 pointer input bridge
// 20261127: v0.23 Increased touch release window to 200ms and added SetLabelText, SetLabelColor, SetPos, SetVisible
// 20261127: v0.24 Added generic click event bridge Initialize(ClickSub, Width, Height) and RegisterClick(Obj, Tag)
// 20261127: v0.25 Added Slider support: SetSliderValue, GetSliderValue, and RegisterValueChanged -> ValueChanged(Tag, Value)
// 20261128: v0.26 Added Toggle Button / Switch / Checkbox support: SetCheckable, SetChecked, GetChecked, and type-aware OnObjValueChanged
//==============================================

#pragma once
#include "B4RDefines.h"
#include "ui.h"

//~Author: Robert W.B. Linn
//~Version: 0.40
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
			* Initializes LVGL 9, registers display/touch/click callbacks, and calls EEZ Studio ui_init().
			* Note: Call lcd.Initialize() BEFORE eez.Initialize().
			*/
			void Initialize(SubVoidInt ClickSub, UInt Width, UInt Height);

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

	};
}
