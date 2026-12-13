# rEEZStudio — Using EEZ Studio (LVGL 9) with B4R on ESP32 CYD (ESP32-2432S028)

**rEEZStudio** is an open-source B4R wrapper library that connects EEZ Studio (visual LVGL 9 C/C++ UI designer) with B4R (Basic4Arduino) and tested with an Sunton ESP32 2.8" Cheap Yellow Display (CYD) (ESP32-2432S028).

Version: rEEZStudio v0.43 built 20261210.

## Purpose

Designing rich embedded GUIs directly in C or B4R code is time-consuming. 
`EEZ Studio` solves this with a drag-and-drop visual editor that generates standard LVGL 9 C/C++ source files (ui.h, ui.c, screens.h, screens.c).
However, B4R deletes and rebuilds its Objects folder on every compilation, wiping any generated C/C++ files placed inside `Objects\src`. 
`rEEZStudio` solves this by acting as a persistent B4R library container for EEZ Studio's output while bridging LVGL 9's display flushing, resistive touch input, widget manipulation, and event callbacks directly to B4R.

---

## Hardware & Software Environment
- OS: Windows 11
- UI Designer: EEZ Studio (LVGL 9.x)
- IDE: B4R 4.10 (64-bit) on `ESP32 Dev Module` (Arduino Board Manager `4.0.0`, `#StackBufferSize: 4096`)
- Display: Sunton ESP32 2.8" TFT (`ESP32-2432S028`, 320×240 px, ILI9341, Resistive Touch)

## Memory Footprint (ESP32 SRAM & Flash)

Because LVGL renders directly on the ESP32 rather than an external display processor, the UI state resides in internal SRAM. On a standard ESP32 (520 KB SRAM / ~320 KB usable heap), the footprint is compact and predictable:

- **Display Draw Buffer:** **15 KB** (`320 × 24 × 2 bytes`, 1/10th screen RGB565 partial buffer allocated dynamically in `Initialize`).
- **LVGL Object & Style Pool (`LV_MEM_SIZE`):** **48–64 KB** (each widget consumes only ~40–80 bytes inside this pool, so multi-page UIs easily fit).
- **Fonts, Bitmaps & Static Texts:** Stored in **Flash (PROGMEM)** via `const` arrays (`lv_label_set_text_static`), consuming **0 bytes of SRAM**.

In total, a typical multi-page UI uses roughly **65–85 KB of SRAM**, leaving **230+ KB of free heap** on a standard ESP32 for Wi-Fi, HTTP, MQTT, and B4R logic (and even more headroom on ESP32-S3 or ESP32-WROVER boards equipped with PSRAM).

*Tip:* You can check available memory at runtime in B4R using `Log("Available RAM: ", AvailableRAM)`.

## Required Libraries
- **IDE & Toolchain:**
	- B4R 4.20 (64-bit), Arduino Board Manager ESP32 4.0.0 (`3.3.12+`)
- **Arduino Libraries:**
	- `lvgl` (v9.6.0+) — configured via the pre-configured `lv_conf.h` included in the release archive (`LV_COLOR_DEPTH 16`, `LV_USE_TFT_ESPI 0`, and required `LV_FONT_MONTSERRAT_*` fonts enabled).
	- `LovyanGFX` (v1.3.1+ required for Arduino ESP32 Core 4.0.0 / ESP-IDF 6.x compatibility).
- **B4R Libraries:** 
	- `rLovyanGFXEx`
		- v1.22+ with ESP32 4.0.0 `SPI3_HOST`/`SPI2_HOST` compatibility.
		- configured for Sunton CYD with `PushImage` RGB565 support.
		- Display Interface: Uses a custom `PushImage` RGB565 block-write method to flush LVGL frames to the ILI9341 display.
	- `rEEZStudio` (v0.41).
		- Container for EEZ Studio generated code and LVGL bridge.
		- Wrapper API: Handles `lv_init()`, tick callbacks, buffer allocation, display/touch registration, and loopers (`Tick`). Maps touch input with a 200ms window via `SetTouch(X, Y)`.
		- Event Bridges & Helpers: Provides generic `RegisterClick` and `RegisterValueChanged` methods to forward LVGL events to B4R Subroutines by numeric `Tag` ID, alongside helpers for labels, positions, visibility, and sliders.

## Hardware Wiring
The Sunton ESP32-2432S028 (CYD) features pre-wired internal connections managed via rLovyanGFXEx:
- ILI9341 TFT (HSPI): MOSI/MISO/SCLK on GPIO 13/12/14; Control CS/DC/RST/BL on GPIO 15/2/EN/21.
- XPT2046 Touch (VSPI): MOSI/MISO/CLK/CS on GPIO 32/39/25/33; IRQ on GPIO 36.

## Installation & Setup

### 1. Arduino IDE Libraries & Configuration
- **Install Required Libraries:** Using the Arduino IDE Library Manager, install **`LovyanGFX`** (`1.3.1+`) and **`lvgl`** (`9.6.0+`).
- **Configure LVGL (`lv_conf.h`):** Copy the pre-configured **`lv_conf.h`** included in the release archive directly into the **root** of your Arduino libraries folder (for example, `Documents\Arduino\libraries\lv_conf.h`, alongside—not inside—the `lvgl` folder). It is already set up with `LV_COLOR_DEPTH 16`, `LV_USE_TFT_ESPI 0`, and the required Montserrat fonts enabled.

### 2. B4R Libraries
- Copy **`rLovyanGFXEx`** (including its RGB565 `PushImage` helper) and **`rEEZStudio`** into your **B4R Additional Libraries** folder, then right-click the **Libraries** tab in B4R and select **Refresh**.

### 3. EEZ Studio Project Setup
- Create an **LVGL 9.x** project with canvas dimensions set to **`320×240`** (landscape).
- In **Project Settings > Build**, set the **Build Destination** to your B4R Additional Libraries **`rEEZStudio`** folder and set the LVGL include path to **`lvgl.h`**.
- Click **Build** in EEZ Studio whenever you modify the UI so `screens.h`, `screens.c`, `ui.h`, and `ui.c` update before compiling in B4R.

## Project & Folder Structure

Because B4R rebuilds its `Objects` folder on every compile—and because `rEEZStudio` compiles whichever EEZ Studio C/C++ files are currently inside 
the library folder—separate the **active library build folder** from your **archived example projects**:
Abbreviation `B4RAddLib` for your `B4R Additional Libraries` folder.

```text
../B4RAddLib/
├── rEEZStudio.xml                  # B4R library descriptor (generated via B4Rh2xml)
└── rEEZStudio/                     # Active library & current EEZ Studio build target
    ├── rEEZStudio.h                # B4R C++ wrapper header
    ├── rEEZStudio.cpp              # B4R C++ wrapper implementation
    ├── ui.h / ui.c                 # EEZ Studio generated files (active project)
    ├── screens.h / screens.c       # EEZ Studio generated screens (active project)
    ├── styles.*, actions.*, vars.* # Additional EEZ Studio generated files
    ├── README.md
    └── LICENSE

└── rEEZStudio/Examples/<ProjectName>/
├── CYDBasic/						# Full path ../B4RAddLib/rEEZStudio/Examples/CYDBasic/
│   ├── B4R/                        # B4R project source (.b4r)
│   └── EEZStudio/                  # Master .eez-project file & backup of generated C/C++ files
└── CYDHomeControl/					# Full path ../B4RAddLib/rEEZStudio/Examples/CYDHomeControl/
    ├── B4R/                        # B4R project source (.b4r)
    └── EEZStudio/                  # Master .eez-project file & backup of generated C/C++ files
```

### Workflow for Switching Between Projects
1. Keep each project's master `.eez-project` file (and a backup copy of its generated C/C++ files) inside `../rEEZStudio/Examples/<ProjectName>/EEZStudio/`.
2. In **EEZ Studio > Settings > Build**, point **Destination Folder** to `../B4RAddLib/rEEZStudio/`.
3. When switching projects, clear any old EEZ-generated `.c`/`.h` files from `../B4RAddLib/rEEZStudio/` (keeping `rEEZStudio.h` and `rEEZStudio.cpp`), open the target project's `.eez-project` in EEZ Studio, click **Build (Wrench)**, and compile in B4R.

---

## Functions 

### Core Lifecycle & Input

- Initialize(lcd as Object, ClickSub As SubVoidInt, Width As UInt, Height As UInt)
Initializes LVGL (lv_init()), binds millis as the LVGL tick source, allocates the RGB565 draw buffer (Width × 20 × 2 bytes), registers the Width × Height display flush callback (b4r_main::_lcd->PushImage), creates the LV_INDEV_TYPE_POINTER touch driver, and initializes the EEZ Studio UI (ui_init()).
- Tick()
Must be called continuously via AddLooper. Executes lv_timer_handler() and EEZ Studio's ui_tick().
- SetTouch(X As ULong, Y As ULong)
Passes touch coordinates from rLovyanGFXEx into LVGL's pointer input driver (with a 200 ms hold/release window so taps and slider drags work smoothly).
- LoadScreen(ScreenIndex As Int)
Switches to another EEZ Studio screen by its 1-based index (1 = Main screen, 2 = Page 2, etc., matching ScreensEnum in screens.h).

### Generic Event Bridges

- RegisterClick(Obj As ULong, Tag As Int)
Subscribes an LVGL object to LV_EVENT_CLICKED and forwards clicks to B4R's Click(Tag As Int) sub.
- RegisterValueChanged(ValueChangedSub As SubVoidTwoInts, Obj As ULong, Tag As Int)
Subscribes an LVGL Slider, Arc, Spinbox, Dropdown, Roller, Switch, Checkbox, or Toggle Button to LV_EVENT_VALUE_CHANGED and forwards updates to B4R's ValueChanged(Tag As Int, Value As Int) sub.

### Widget Helpers

- SetLabelText(Obj As ULong, Text() As Byte) — Updates the text of an LVGL label (Text.GetBytes).
- SetLabelColor(Obj As ULong, Color As ULong) — Sets the text color of an LVGL label.
  *Note on Colors:* On displays with BGR channel ordering (such as certain ESP32 CYD revisions), raw `0xRRGGBB` hex literals will swap Red and Blue channels. Use the panel-calibrated color constants provided by the `rLovyanGFXEx` `lcd` object directly (e.g., `lcd.COLOR_RED`, `lcd.COLOR_DARKGREEN`, `lcd.COLOR_BLACK`) to ensure accurate colors.
- SetPos(Obj As ULong, X As Int, Y As Int) — Sets the (X, Y) coordinates of any LVGL widget.
- SetVisible(Obj As ULong, Visible As Boolean) — Shows or hides any LVGL widget (LV_OBJ_FLAG_HIDDEN).
- SetSliderValue(Obj As ULong, Value As Int, Animated As Boolean) — Sets an LVGL slider's value with optional animation.
- GetSliderValue(Obj As ULong) As Int — Reads an LVGL slider's current integer value.
- SetCheckable(Obj As ULong, Checkable As Boolean) — Enables or disables checkable (toggle) mode on an LVGL button object.
- SetChecked(Obj As ULong, Checked As Boolean) — Sets the checked (ON/OFF) state of a Toggle Button, Switch, or Checkbox.
- GetChecked(Obj As ULong) As Boolean — Gets the current checked (ON/OFF) state of a Toggle Button, Switch, or Checkbox.
- SetArcValue(Obj As ULong, Value As Int) — Sets the integer value of an LVGL arc dial/gauge.
- GetArcValue(Obj As ULong) As Int — Gets the current integer value of an LVGL arc object.
- SetBarValue(Obj As ULong, Value As Int, Animated As Boolean) — Sets the integer value of an LVGL bar gauge with optional smooth animation.
- SetScaleNeedleValue(ScaleObj As ULong, NeedleLineObj As ULong, NeedleLength As Int, Value As Int) — Updates the needle position on an LVGL 9 Round Scale (`ROUND_INNER` / `ROUND_OUTER`) using a child `Line` object (negative `NeedleLength` subtracts from the scale radius, e.g. `-15`).
- SetDropdownOptions(Obj As ULong, Options() As Byte) — Sets newline-separated (`Array As Byte(10)`) options on an LVGL dropdown (e.g., `"Auto\nHeat\nCool\nOff"`).
- SetDropdownSelected(Obj As ULong, Index As UInt) — Selects an item in an LVGL dropdown by 0-based index.
- GetDropdownSelected(Obj As ULong) As UInt — Gets the currently selected 0-based index of an LVGL dropdown.
- SetRollerOptions(Obj As ULong, Options() As Byte, Infinite As Boolean) — Sets newline-separated options on an LVGL roller (with optional infinite wrap-around scrolling).
- SetRollerSelected(Obj As ULong, Index As UInt, Animated As Boolean) — Selects an item in an LVGL roller by 0-based index with optional smooth animation.
- GetRollerSelected(Obj As ULong) As UInt — Gets the currently selected 0-based index of an LVGL roller.
- SetLedOn(Obj As ULong, On As Boolean) — Turns an LVGL LED object ON or OFF.
- SetLedBrightness(Obj As ULong, Brightness As Byte) — Sets the brightness of an LVGL LED (0..255).
- SetLedColor(Obj As ULong, Color As ULong) — Sets the color of an LVGL LED using 24-bit RGB hex (`0xRRGGBB`).
- SetSpinboxValue(Obj As ULong, Value As Int) / GetSpinboxValue(Obj As ULong) As Int — Sets or reads an LVGL spinbox (stepper) value.
- SpinboxIncrement(Obj As ULong) / SpinboxDecrement(Obj As ULong) — Steps an LVGL spinbox value up or down by one step.
- SetTextareaText(Obj As ULong, Text() As Byte) / GetTextareaText(Obj As ULong) As Byte() — Sets or reads the text of an LVGL textarea.
- SetKeyboardTextarea(KeyboardObj As ULong, TextareaObj As ULong) — Binds an LVGL on-screen keyboard to a target textarea.
- AddChartSeries(ChartObj As ULong, Color As ULong) As ULong — Adds a colored data series to an LVGL chart and returns its series pointer.
- SetChartNextValue(ChartObj As ULong, SeriesObj As ULong, Value As Int) — Appends the next integer data point to an LVGL chart series.
- SetTabActive(TabviewObj As ULong, Index As UInt, Animated As Boolean) — Switches the active tab of an LVGL tabview by 0-based index.
- SetStyleRadius(Obj As ULong, Radius As Int) — Sets the corner radius (in pixels) for `MAIN`, `INDICATOR`, and `KNOB` parts (use `0` for sharp rectangular sliders, panels, or buttons).
- SetStyleBorder(Obj As ULong, Width As Int, Color As ULong) — Sets the border width (in pixels) and border color (e.g., `lcd.COLOR_RED`) of a panel or widget.

## Usage
B4R Examples included:
- CYDWidgetShowcase — Comprehensive 5-page showcase covering Buttons, Toggles, Switches, Checkboxes, Sliders, Bars, Arcs, LEDs, Round Scales, Spinboxes, Dropdowns, Rollers, Charts, Textareas, and Keyboards.
- CYDSolarInfo — 3-page Solar Telemetry & Settings dashboard featuring colored border cards, dynamic threshold font/border colors, Battery Arc readout, LVGL built-in navigation symbols, and rectangular Brightness/Backlight sliders.

### Project Attributes & Globals

In B4R, set 
```
#StackBufferSize: 4096
#DefineExtra: #define ESP32_2432S028
```
Declare 
```
Private eez As EEZStudio
Private lcd As LovyanGFXEx
```
and a ULong pointer variable for each EEZ Studio widget to control (lblTitle, btnTest, sldTest).

### Startup & Event Handling Overview

Initialize the display, LVGL, and EEZ Studio within AppStart, map C object pointers to B4R, and set up event loops and touch handlers to manage UI interactions and widget states.

---

## Roadmap
- Core LVGL 9 Widget Suite: Completed in v0.40 (Labels, Buttons, Toggles, Switches, Checkboxes, Sliders, Bars, Arcs, LEDs, Round Scales, Spinboxes, Dropdowns, Rollers, Charts, Tabviews, Textareas, Keyboards, and Multi-Screen Navigation).
- Screenshot Capture: Optional TakeScreenshot helper using lv_snapshot_take.

---

## Changelog

### v0.43 (2026-12-10)
- NEW: Initialize with additional LCD driver argument

### v0.41 (2026-11-30)
- NEW: `SetStyleRadius(Obj, Radius)` to configure corner radius across `MAIN`, `INDICATOR`, and `KNOB` parts (e.g., `0` for rectangular sliders).
- NEW: `SetStyleBorder(Obj, Width, Color)` to dynamically update panel/widget border width and color at runtime.
- NEW: `CYDSolarInfo` 3-page example project with zero-`JoinStrings` telemetry formatting and threshold-based color alerts.
- NEW: Documentation added ESP32 SRAM/Flash memory footprint guide and `rLovyanGFXEx` `lcd.COLOR_*` panel color-order note.
- UPD: Full compatibility with B4R 4.20 (64-bit), Arduino ESP32 Core 4.0.0, `LovyanGFX` 1.3.1, and `LVGL` 9.6.0 (`LV_USE_TFT_ESPI 0`).

### v0.40 (2026-11-29)
- NEW: `SetLedOn`, `SetLedBrightness`, `SetLedColor`, `SetSpinboxValue`, `GetSpinboxValue`, `SpinboxIncrement`, `SpinboxDecrement`, `SetTextareaText`, `GetTextareaText`, `SetKeyboardTextarea`, `AddChartSeries`, `SetChartNextValue`, and `SetTabActive`.
- UPD: `RegisterValueChanged` extended to support Spinboxes, Dropdowns, Rollers, Switches, Checkboxes, and Toggle Buttons.
- NEW: `CYDWidgetShowcase` 5-page full widget showcase example.

---

## Disclaimer
- `rEEZStudio` is an independent, community-driven open-source wrapper for B4R and is not affiliated with, endorsed by, or maintained by Envox / EEZ, LVGL, or Anywhere Software. All trademarks belong to their respective owners.
- All product names, logos, protocols, and brands are property of their respective owners.
- This library is **not intended for professional, commercial, or critical industrial application**.

---

## Credits
- `EEZ Studio`: [Envox / EEZ](https://envox.eu)
- `LVGL`: [Gábor Kiss-Vámosi (kisvegabor)](https://lvgl.io)
- `LovyanGFX`: [lovyan03](https://github.com)
- `B4R`: [Anywhere Software](https://www.b4x.com/b4r.html) and community members for bringing `EEZ Studio` to attention

---

## License
- `rEEZStudio` released under the **MIT License**. 
- Third-party libraries (`LVGL`, `LovyanGFX`) and `EEZ Studio`-generated code remain under their respective licenses.
