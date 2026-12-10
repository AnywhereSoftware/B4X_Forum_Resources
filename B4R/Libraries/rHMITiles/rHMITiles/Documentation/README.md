# rHMITiles — Reusable Industrial & Smart-Home HMI User Widgets for `rEEZStudio` (B4R / ESP32 CYD)

**rHMITiles** is a B4R add-on library and EEZ Studio User Widget catalog built on **`rEEZStudio`** and **LVGL 9** for ESP32 displays (tested on the Sunton ESP32 2.8" Cheap Yellow Display `ESP32-2432S028`, 320×240 px).

**Version:** `rHMITiles v1.00` (2026-12-08)

---

## Key Features & 10-Tile Catalog

Every tile uses a **1-Handle Root Architecture** (`ULong`) and shares a unified **Industrial Dark Theme** (`hmi.COLOR_BORDER`, crisp square bars, zero scrollbars):

1. **`HMI.SensorReadout` (`sro`):** Telemetry card with optional header symbol icon, title, large value readout, and status/unit footer.
2. **`HMI.DeviationBar` (`dev`):** Center-zero process deviation bar (`PV - SP`) with warning/alarm thresholds, dynamic color shifts, and `PV` / `SP` / `DEV` digital readouts.
3. **`HMI.PIDFaceplate` (`pid`):** Loop controller faceplate featuring a vertical `PV` column with movable `SP` marker line, `PV` / `SP` / `DEV` / `VLV %` readouts, and `+` / `-` buttons.
4. **`HMI.Gauge` (`gag`):** Arc gauge card with title, range-scaled arc indicator, center value readout, and unit footer.
5. **`HMI.Spinbox` (`spb`):** Numeric setpoint control with `-` / `+` buttons, configurable `Min / Max / Step`, title, and unit footer.
6. **`HMI.TrendChart` (`cht`):** Left-to-right rolling trend chart with built-in left Y-axis `lv_scale`, title, footer, and sample counters.
7. **`HMI.SwitchCard` (`swi`):** Toggle switch card with configurable `ON` / `OFF` colors, title, and status footer.
8. **`HMI.ListBox` (`lst`):** Scrollable 3-row selection roller with solid highlight bar, title, and footer.
9. **`HMI.AlarmBanner` (`alm`):** ISA-101 compliant alarm & status banner supporting calm normal state and full-card warning/alarm color states.
10. **`HMI.SliderCard` (`sld`):** Interactive horizontal slider card with live value readout, built-in bottom `lv_scale` (`Min / Mid / Max`), and unit footer.

---

## Required Libraries & Dependencies

`rHMITiles` declares mandatory B4R dependencies (`//~dependson: rEEZStudio` and `//~dependson: rLovyanGFXEx`):
- **`rEEZStudio`** (`v0.41+`) — Core EEZ Studio / LVGL 9 runtime and touch/click bridge.
- **`rLovyanGFXEx`** (`v1.31+`) — LovyanGFX RGB565 display & touch driver.
- **Arduino Libraries:** `lvgl` (`v9.6.0+`) and `LovyanGFX` (`v1.3.1+`).

---

## Folder Structure

```text
<B4R Additional Libraries>/
├── rHMITiles.xml                       # B4R library descriptor (generated via B4Rh2xml)
└── rHMITiles/
    ├── rHMITiles.h                     # Public B4R C++ class, constants & doc comments
    ├── rHMITiles.cpp                   # LVGL 9 styling, getters, setters & TakeScreenshot
    ├── Documentation/
    │   ├─ README.md                    # Library overview & reference
    │   └─ GETTING_STARTED.md           # Step-by-step developer & custom widget guide
    ├── Tools/
    │   ├── CodeBuilder/                # B4J tool: parses screens.h -> generates B4R code
    │   └── ScreenShot/
	│       ├── Python/screenshot.py    # Serial BMP -> PNG screenshot receiver
	│       └── B4J/screenshot.b4j      # Serial BMP -> PNG screenshot receiver
    └── Examples/
        └── 01-HMITiles/
            ├── B4R/                    # Multi-page B4R showcase project (.b4r)
            └── EEZStudio/              # HMITiles.eez-project & HMITiles-Demo.eez-project
```

---

## Quick Start

1. **Design in EEZ Studio:** Import `HMITiles.eez-project` (`Import as: HMI`), place User Widgets on your pages using role prefixes (`p2_dev_1`, `p4_sro_1`, `p8_swi_1`, etc.), and build (`Ctrl+B`).
2. **Generate B4R Code:** Open `screens.h` in **`Tools/CodeBuilder`** and copy the generated `Process_Globals`, `MapObjects`, `SetHMITiles`, and `EEZ_Click` code into B4R.
3. **Run in B4R:** Check `rEEZStudio`, `rHMITiles`, and `rLovyanGFXEx` in B4R's **Libraries** tab and click **Compile & Run**.

See **`GETTING_STARTED.md`** for a full step-by-step tutorial on building your first app and creating custom User Widgets.

---

## API Summary

### Unified Theme Constants
- `hmi.COLOR_BORDER` (`0x475569` — Default Slate Card Border)
- `hmi.COLOR_OK` (`0x22C55E` — Industrial Emerald Green)
- `hmi.COLOR_WARN` (`0xFACC15` — Industrial Amber Yellow)
- `hmi.COLOR_ALARM` (`0xEF4444` — Industrial Signal Red)
- `hmi.COLOR_ACCENT` (`0x0284C7` — Industrial Cyan/Blue)

### Generic Helpers & Utilities
- `SetBorder(tileHandle, borderColor)` — Dynamically updates any tile's card border color.
- `SetText(tileHandle, index, text)` — Sets text on the `N`-th label (`0`-based) inside any tile.
- `SetValue(tileHandle, val)` / `GetValue(tileHandle)` — Uniformly sets or reads the primary integer value, switch state, or list index across compatible tiles.
- `TakeScreenshot()` — Captures the active LVGL screen strip-by-strip (`0` extra heap RAM) and streams a 16-bit RGB565 BMP over `Serial` (`===BMP_START===` ... `===BMP_END===`).

### Tile-Specific Methods
- **SensorReadout:** `SensorReadoutStyle`, `SensorReadoutSetTitle`, `SensorReadoutSetValue`, `SensorReadoutSetSub`, `SensorReadoutGetValue`
- **DeviationBar:** `DeviationBarStyle`, `DeviationBarSetValues`, `DeviationBarGetPV`, `DeviationBarGetSP`, `DeviationBarGetDev`
- **PIDFaceplate:** `PIDFaceplateStyle`, `PIDFaceplateSetValues`, `PIDFaceplateGetPV`, `PIDFaceplateGetSP`, `PIDFaceplateGetDev`, `PIDFaceplateGetValve`
- **Gauge:** `GaugeStyle`, `GaugeSetTitle`, `GaugeSetValue`, `GaugeSetSub`, `GaugeGetValue`
- **Spinbox:** `SpinboxStyle`, `SpinboxSetTitle`, `SpinboxSetSub`, `SpinboxSetValue`, `SpinboxGetValue`, `SpinboxIncrement`, `SpinboxDecrement`, `SpinboxGetMin`, `SpinboxGetMax`
- **TrendChart:** `TrendChartStyle`, `TrendChartSetTitle`, `TrendChartSetSub`, `TrendChartAddValue`, `TrendChartClear`, `TrendChartCount`, `TrendChartSampleCount`
- **SwitchCard:** `SwitchCardStyle`, `SwitchCardSetTitle`, `SwitchCardSetSub`, `SwitchCardSetState`, `SwitchCardGetState`
- **ListBox:** `ListBoxStyle`, `ListBoxSetTitle`, `ListBoxSetSub`, `ListBoxSetItems`, `ListBoxSetSelectedIndex`, `ListBoxGetSelectedIndex`, `ListBoxGetSelectedText`
- **AlarmBanner:** `AlarmBannerStyle`, `AlarmBannerSetTitle`, `AlarmBannerSetSub`, `AlarmBannerSetState`, `AlarmBannerGetState`
- **SliderCard:** `SliderCardStyle`, `SliderCardSetTitle`, `SliderCardSetSub`, `SliderCardSetValue`, `SliderCardGetValue`, `SliderCardGetMin`, `SliderCardGetMax`

---

## Changelog

### v1.00 (2026-12-08)
- **Added:** Complete 10-tile IIoT widget catalog (`SensorReadout`, `DeviationBar`, `PIDFaceplate`, `Gauge`, `Spinbox`, `TrendChart`, `SwitchCard`, `ListBox`, `AlarmBanner`, `SliderCard`).
- **Added:** Unified 1-handle root architecture with `hmi.COLOR_BORDER` and semantic theme constants.
- **Added:** Built-in `lv_scale` axes on `TrendChart` (left Y-axis) and `SliderCard` (bottom `Min / Mid / Max`).
- **Added:** Generic helpers (`SetBorder`, `SetText`, `SetValue`, `GetValue`) and zero-RAM `TakeScreenshot()` Serial capture.
- **Added:** `CodeBuilder` (B4J), `capture_hmi.py` / B4J Console receiver, and `getting_started.md`.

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
- `B4J`: [Anywhere Software](https://www.b4x.com/b4j.html)

---

## License
- `rEEZStudio` released under the **MIT License**. 
- Third-party libraries (`LVGL`, `LovyanGFX`) and `EEZ Studio`-generated code remain under their respective licenses.

