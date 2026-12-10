# rHMITiles — Getting Started for B4R & EEZ Studio

`rHMITiles` is a modular Industrial IoT (IIoT) widget library for **B4R (ESP32 / ESP32-CYD)** built on **LVGL 9**, **EEZ Studio**, and **rLovyanGFXEx**.

Each HMI tile is designed once in **EEZ Studio** as a reusable **User Widget** (`Title / Component / Sub`) and controlled in B4R using a **single root handle** (`ULong`)—eliminating boilerplate widget mapping and keeping microcontroller RAM usage minimal.

---

## 1. Requirements

* **Hardware:** ESP32 with SPI TFT touchscreen (e.g., ESP32-2432S028R "Cheap Yellow Display" 320×240).
* **B4R:** B4R v4.00+ with **ESP32 Board Manager** (`esp32` Arduino core) installed.
* **Arduino Libraries:**
  * `lvgl` (v9.6.0+, with `lv_conf.h` configured for your display)
  * `LovyanGFX` (v1.3.1+)
* **B4R Libraries (in your B4R Additional Libraries folder):**
  * `rLovyanGFXEx` (v1.22+)
  * `rEEZStudio` (v0.41+, LVGL + EEZ bridge & touch handler)
  * `rHMITiles` (`rHMITiles.h`, `rHMITiles.cpp`, `rHMITiles.xml`)
* **Tools:**
  * **EEZ Studio** (for visual UI layout & C code generation)
  * **B4Rh2xml** (generates `rHMITiles.xml` from `rHMITiles.h`)
  * **CodeBuilder** (B4J helper tool that parses EEZ Studio's `screens.h` and generates ready-to-paste B4R code)

---

## 2. Folder Structure (B4R Additional Libraries)

Place the `rHMITiles` library files in your configured **B4R Additional Libraries** folder (check **Tools → Configure Paths → Additional Libraries** in B4R):

```text
<B4R Additional Libraries>/
├── rHMITiles.xml              <-- Generated from rHMITiles.h using B4Rh2xml
└── rHMITiles/
    ├── rHMITiles.h            <-- Public B4R C++ class, constants & comments
    ├── rHMITiles.cpp          <-- LVGL 9 styling, getters, setters & TakeScreenshot
    ├── README.md              <-- Library overview & API reference
    ├── getting_started.md     <-- This developer guide
    ├── Tools/
    │   ├── CodeBuilder/       <-- B4J helper app for generating B4R starter code
    │   └── capture_hmi.py     <-- Serial BMP -> PNG screenshot receiver
    └── Examples/
        └── 01-HMITiles/
            ├── B4R/           <-- B4R project (.b4r + generated screens.h / screens.c)
            └── EEZStudio/     <-- EEZ Studio project (.eez-project)
```

> **Tip:** Whenever you edit `rHMITiles.h`, re-run **`B4Rh2xml`** to update `rHMITiles.xml`, then right-click **Libraries → Refresh** in the B4R IDE.

---

## 3. Naming Convention & `1-Handle` Architecture

`CodeBuilder` and `rHMITiles` rely on simple, consistent widget prefixes in EEZ Studio:

| Tile Type | EEZ User Widget Name | Instance Prefix on Screen | Example Handle in B4R |
| :--- | :--- | :--- | :--- |
| Deviation Bar | `DeviationBar` | `p1_dev_1` | `P1Dev1` |
| PID Faceplate | `PIDFaceplate` | `p2_pid_1` | `P2Pid1` |
| Sensor Readout | `SensorReadout` | `p3_sro_1` | `P3Sro1` |
| Arc Gauge | `Gauge` | `p4_gag_1` | `P4Gag1` |
| Numeric Spinbox | `Spinbox` | `p5_spb_1` | `P5Spb1` |
| Rolling Trend Chart | `TrendChart` | `p6_cht_1` | `P6Cht1` |
| Toggle Switch Card | `SwitchCard` | `p7_swi_1` | `P7Swi1` |
| Scrollable ListBox | `ListBox` | `p8_lst_1` | `P8Lst1` |
| ISA-101 Alarm Banner | `AlarmBanner` | `p9_alm_1` | `P9Alm1` |
| Slider Card + Scale | `SliderCard` | `p10_sld_1` | `P10Sld1` |

* **Standard Card Layout (`CardW × 130`):**
  * Background Panel: `X = 0, Y = 0, W = CardW, H = 130`
  * Top Title Label: `X = 0, Y = 4, W = CardW, H = 18, Align = CENTER`
  * Center Component: `Y = 26..98`
  * Bottom Subtitle Label: `X = 0, Y = 104, W = CardW, H = 18, Align = CENTER`
* **Important Label Order Rule:** Keep labels ordered **top-to-bottom** inside the EEZ Studio widget tree so `getNthLabel` indexes (`0`, `1`, `2`, ...) map predictably.
* **Interactive Buttons / Controls:** Any child widget whose name contains `btn` (e.g., `swi_btn_toggle`, `sld_btn_val`, `p1_btn_next`) is automatically registered by `CodeBuilder` for `EEZ_Click`.

---

## 3.1 Styling Architecture & Overriding Default Styles

Every `rHMITiles` widget comes with a built-in **Industrial Dark Theme** applied automatically when you call its `*Style(...)` method in `SetHMITiles`.

* **What EEZ Studio Controls:** Position, size, child widget order, and font sizes (`Montserrat 14/20/28`).
* **What `rHMITiles` `*Style(...)` Controls:** Unified dark slate card backgrounds, border width/radius (`hmi.COLOR_BORDER`), sharp square industrial bar corners (`radius = 0`), scrollbar suppression, and axis scales (`TrendChart`, `SliderCard`).
* **How Developers Can Override Styling at Runtime:**
  1. **Unified Theme Constants (`rHMITiles.h`):** Pass `hmi.COLOR_BORDER` (default `#475569`) or any `lcd.COLOR_*` constant into `*Style(...)`.
  2. **Dynamic Border & State Overrides:** Call `hmi.SetBorder(tileHandle, lcd.COLOR_YELLOW)` (or `lcd.COLOR_RED`) anytime at runtime to highlight a tile border without re-initializing the widget.
  3. **Custom EEZ Studio Styling:** If you want EEZ Studio's own colors, gradients, or rounded corners to take full priority on a tile, simply omit its `*Style(...)` call in `SetHMITiles` (note: dynamic scales on `TrendChart` and `SliderCard` are created inside `*Style(...)`).
  4. **Direct LVGL Overrides:** Because every tile handle (`ULong`) is a standard `lv_obj_t*` root pointer, you can pass it into `rEEZStudio` or inline C (`lv_obj_set_style_*`) to customize any property directly.

---

## 4. Using `CodeBuilder`

1. In **EEZ Studio**, build your UI (`Ctrl+B`) so `screens.h` and `screens.c` are exported into your B4R project's `Objects/src/` (or `B4R/`) folder.
2. Open **CodeBuilder** and load `screens.h` (your selected folder is saved automatically in `CodeBuilder.set`).
3. Choose your output mode:
   * **`[ ALL COMPONENTS ]`:** Generates a complete B4R starter module (`Process_Globals`, `MapObjects`, `SetHMITiles`, `RegisterClick`, and `EEZ_Click`).
   * **Single Component (e.g., `p3_sro_1 [SensorReadout]`):** Generates only the `Dim` handle, initialization lines, and click handler for that tile so you can paste it into an existing B4R app.
4. Click **Copy to Clipboard** and paste into B4R.

---

## 5. Step-by-Step: Your First B4R Program (`SensorReadout`)

### Step 1: Design the Screen in EEZ Studio
1. Create a new **LVGL 9** project (`320 × 240`).
2. Add a User Widget named **`SensorReadout`** (`Width = 140, Height = 130`) containing 5 child widgets in order:
   1. `sro_pnl_bg` (`Panel`): `X = 0, Y = 0, W = 140, H = 130`
   2. `sro_lbl_icon` (`Label`): `X = 8, Y = 4, W = 20, H = 18`
   3. `sro_lbl_title` (`Label`): `X = 0, Y = 4, W = 140, H = 18`, `Align = CENTER`
   4. `sro_lbl_value` (`Label`): `X = 0, Y = 44, W = 140, H = 36`, `Align = CENTER`, `Font = Montserrat 28`
   5. `sro_lbl_sub` (`Label`): `X = 0, Y = 104, W = 140, H = 18`, `Align = CENTER`
3. On your main screen (`Main`), drag **`SensorReadout`** onto the canvas and name the instance **`p1_sro_1`**.
4. Press **`Ctrl+B`** to generate `screens.h` and `screens.c`.

### Step 2: Generate Code with `CodeBuilder` & Run in B4R
1. Open `screens.h` in **CodeBuilder**, select **`[ ALL COMPONENTS ]`**, and copy the generated B4R code.
2. In **B4R**, enable `rLovyanGFXEx`, `rEEZStudio`, and `rHMITiles` in the **Libraries** tab.
3. Paste the generated code and update `SetHMITiles` (and a `Timer_Tick` sub) to display live sensor values:

```vb
Sub Process_Globals
	Public Serial1 As Serial
	Private lcd As LovyanGFXEx
	Private eez As EEZStudio
	Private hmi As HMITiles

	' Single root handle for the SensorReadout tile
	Private P1Sro1 As ULong
	Private tmrSensor As Timer
End Sub

Private Sub AppStart
	Serial1.Initialize(115200)
	lcd.Initialize("LCD_TOUCHED")
	eez.Initialize("EEZ_Click", 320, 240)
	AddLooper("LoopEEZ")
	RunNative("MapObjects", Null)

	SetHMITiles
	tmrSensor.Initialize("tmrSensor_Tick", 1000)
	tmrSensor.Enabled = True
End Sub

Private Sub SetHMITiles
	hmi.SensorReadoutStyle(P1Sro1, hmi.COLOR_BORDER, eez.SYM_CHARGE)
	hmi.SensorReadoutSetTitle(P1Sro1, "REACTOR TEMP".GetBytes)
	hmi.SensorReadoutSetValue(P1Sro1, "24.5".GetBytes)
	hmi.SensorReadoutSetSub(P1Sro1, "deg C".GetBytes)
End Sub

Private Sub tmrSensor_Tick
	Dim temp As Double = Rnd(220, 285) / 10.0
	hmi.SensorReadoutSetValue(P1Sro1, NumberFormat(temp, 1, 1).GetBytes)
End Sub
```

4. Click **Compile & Run**—your live temperature readout tile appears on screen!

---

## 6. Step-by-Step: Creating Your Own Custom `HMITile`

Follow these 4 steps whenever you want to add a brand-new tile (for example, `TankLevel` with prefix `tnk`):

### Step 1: Create the User Widget in EEZ Studio
1. Create a new User Widget (e.g., **`TankLevel`**, `140 × 130`).
2. Add child widgets top-to-bottom using a consistent 3-letter prefix (`tnk_`):
   * `tnk_pnl_bg` (`Panel`, `0, 0, 140, 130`)
   * `tnk_lbl_title` (`Label`, `0, 4, 140, 18`, `Align = CENTER`)
   * `tnk_bar_level` (`Bar`, `45, 28, 50, 70`)
   * `tnk_lbl_sub` (`Label`, `0, 104, 140, 18`, `Align = CENTER`)

### Step 2: Declare Methods in `rHMITiles.h`
Add single-line `//` comments so `B4Rh2xml` generates IDE tooltips in B4R:

```cpp
// Custom TankLevel Setters & Getters (1 Handle: P1Tnk1)
// Styles the TankLevel card border and liquid fill color.
void TankLevelStyle(ulong tileHandle, ulong borderColor, ulong fillColor, Int minVal, Int maxVal);
// Sets the top title text.
void TankLevelSetTitle(ulong tileHandle, ArrayByte* title);
// Sets the bottom subtitle text.
void TankLevelSetSub(ulong tileHandle, ArrayByte* sub);
// Sets the current tank level value.
void TankLevelSetValue(ulong tileHandle, Int val);
```

### Step 3: Implement in `rHMITiles.cpp`
Use `styleDarkCard`, `styleSquareBar`, `getNthLabel`, and `getNthBar` so your tile works with a single `tileHandle` and all `lcd.COLOR_*` constants:

```cpp
Verwende Code mit Vorsicht.
void B4RHMITiles::TankLevelStyle(ulong tileHandle, ulong borderColor, ulong fillColor, Int minVal, Int maxVal) {
lv_obj_t* root = (lv_obj_t*)tileHandle;
if (!root) return;
styleDarkCard(getNthPanel(root, 0), borderColor);
styleCardTitleSub(root);
lv_obj_t* bar = getNthBar(root, 0);
if (bar) {
lv_bar_set_range(bar, minVal, maxVal);
styleSquareBar(bar, fillColor);
}
}
void B4RHMITiles::TankLevelSetTitle(ulong tileHandle, ArrayByte* title) {
setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 0), title);
}
void B4RHMITiles::TankLevelSetSub(ulong tileHandle, ArrayByte* sub) {
setLabelStr(getNthLabel((lv_obj_t*)tileHandle, 1), sub);
}
void B4RHMITiles::TankLevelSetValue(ulong tileHandle, Int val) {
lv_obj_t* bar = getNthBar((lv_obj_t*)tileHandle, 0);
if (bar) lv_bar_set_value(bar, val, LV_ANIM_OFF);
}
```

### Step 4: Regenerate XML & Register in CodeBuilder

1. Run `B4Rh2xml` on rHMITiles.h to update rHMITiles.xml, then click Refresh in B4R's Libraries tab.
2. In `CodeBuilder` (B4XMainPage.bas), add Case "tnk" to BuildTileInitLines and GetTileFriendlyName so new TankLevel tiles auto-generate initialization code.

## 7. Capturing Screenshots (hmi.TakeScreenshot)

`rHMITiles` includes a built-in zero-RAM screen capture helper (hmi.TakeScreenshot) that renders the active LVGL screen strip-by-strip and streams a 16-bit RGB565 BMP over Serial—ideal for documentation, bug reports, or presentations without taking photos of the screen.

### Step 1: Call hmi.TakeScreenshot in B4R

Set Serial1 to 921600 baud for fast ~1.5-second captures and call hmi.TakeScreenshot from a button click or timer:
```vb
Private Sub AppStart
Serial1.Initialize(921600)
' ... initialize lcd, eez, and tiles ...
End Sub
Private Sub btnSnap_Click
hmi.TakeScreenshot
End Sub
```

### Step 2: Receive & Save PNGs on Your PC

1. Close the B4R Serial Monitor so the COM port is available.
2. Run either:
	• Python (Tools/capture_hmi.py): Install pip install pyserial pillow, set PORT = "COM4" and BAUD = 921600, and run python capture_hmi.py.
	• B4J Console Receiver: Run the Non-UI B4J Serial receiver (Ctrl+Q + Enter to stop).
3. Each time hmi.TakeScreenshot runs on the ESP32, a timestamped lossless PNG (hmi_YYYYMMDD_HHMMSS.png) is saved automatically.

