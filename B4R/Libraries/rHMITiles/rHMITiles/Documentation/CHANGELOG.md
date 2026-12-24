## Changelog

### v1.20 - 20261220
- NEW (`rHMITiles`): Added `HomeReadout` (`hro`) Smart Home readout & navigation tile sharing the `SensorReadout` API (`SetReadOut`, `SetReadOutStyle`, `SetReadOutTitle`, `SetReadOutValue`, `SetReadOutSub`).
- NEW (`rHMITiles`): Added `MultiReadout` (`mro`, `120 × 120`) 3 × 2 tabular string grid tile with `MultiReadoutStyle`, `MultiReadoutSetTitle`, `MultiReadoutSetSub`, `MultiReadoutSetCell`, `MultiReadoutSetCellColor`, `MultiReadoutSetAllCells`, and matching string getters (`MultiReadoutGetTitle`, `MultiReadoutGetSub`, `MultiReadoutGetCell`).
- IMPROVED (`rHMITiles`): Standardized all text setter and getter parameters/returns across `rHMITiles` on `B4RString*` (`setLabelStr` / `getLabelStr`) instead of mixed `ArrayByte*` buffers, eliminating manual `.GetBytes` conversions in B4R.
- IMPROVED (`rHMITiles`): Updated `IndicatorCard` (`ind`) to drive native `lv_led` widgets directly (`getNthLed`), removed non-standard drop shadows/glow halos, and kept full brightness with neutral slate (`COLOR_BORDER`) for `OFF` states so inactive lamps render as crisp slate-gray instead of black.
- IMPROVED (`rHMITiles`): Redesigned `PIDFaceplate` (`pid`) to match industrial operator standards (high-contrast tactile `+` / `-` buttons, subdued neutral valve bar, crisp `38 × 3` setpoint pointer tick, right-aligned numeric column, and `float` 1-decimal formatting for `PV`, `SP`, and `DEV` with individual `PIDFaceplateSetPV` / `SetSP` / `SetDEV` / `SetValve` setters and getters).
- IMPROVED (`rHMITiles`): Made `SensorReadout` / `HomeReadout` cards clickable out of the box (`LV_OBJ_FLAG_CLICKABLE` + `LV_OBJ_FLAG_EVENT_BUBBLE`) so any readout card can act as a page selector or interactive action trigger via `eez.RegisterClick(...)`.
- IMPROVED (`CodeBuilder`): Added full support for `hro` (`HomeReadout`) tiles, including automatic `SetReadOutStyle` / `SetReadOut` initialization and helper generation.
- IMPROVED (`CodeBuilder`): Automatically generates `TAG_*` constants, `eez.RegisterClick(...)` bindings, and `Select Case Tag` handlers in `EEZ_Click` for clickable `sro` and `hro` cards (plus direct page routing for `*_page<N>` menu tiles).
- IMPROVED (`CodeBuilder`): Removed redundant `.GetBytes` calls in generated B4R helpers and `SetEEZButtons` code.
- FIXED (`rHMITiles` / `CodeBuilder`): Aligned `SYM_*` icon constants (`0x00`–`0x38`) 1-to-1 with `mapLVGLSymbol` and resolved `SCREEN_ID_*` bounds dynamically from the actual first screen name (e.g., `p1_menu`) instead of hardcoding `SCREEN_ID_P1_MAIN`.
- NEW (`design-guidelines.md`): Created structured per-tile EEZ Studio specification guide covering all 13 `rHMITiles` UserWidgets, exact child creation indices and screen frame grid positions.
- IMPROVED (Examples): Updated `01-HMITilesEx`, `02-SolarInfo`, `03-HomeReadout`, and `04-MultiPageMenu` to use the standardized `B4RString*` API and updated `design-guidelines.md` layouts.
- NEW (Examples): Added `03-HomeReadout` example project demonstrating a 4-card Smart Home solar dashboard.
- NEW (Examples): Added `04-MultiPageMenu` example project demonstrating how to create a multipage program with clickable `HomeReadout` menu tiles.
- NEW (Examples): Added `05-Indicators` example project demonstrating a 4-state IIoT line monitor (`POWER`, `PUMP`, `ALARM`) using `IndicatorCard` (`ind`).
- NEW (Examples): Added `06-HAThermostat` example project demonstrating live Home Assistant REST `/api/template` polling and thermostat visualization (`PIDFaceplate`, `MultiReadout`, and `SwitchCard`).

### v1.00 - 20261208
- NEW (`rHMITiles`): Complete 10-tile IIoT widget catalog (`SensorReadout`, `DeviationBar`, `PIDFaceplate`, `Gauge`, `Spinbox`, `TrendChart`, `SwitchCard`, `ListBox`, `AlarmBanner`, `SliderCard`).
- NEW (`rHMITiles`): Unified 1-handle root architecture with `hmi.COLOR_BORDER` and semantic theme constants.
- NEW (`rHMITiles`): Built-in `lv_scale` axes on `TrendChart` (left Y-axis) and `SliderCard` (bottom `Min / Mid / Max`).
- NEW (`rHMITiles`): Generic helpers (`SetBorder`, `SetText`, `SetValue`, `GetValue`) and zero-RAM `TakeScreenshot()` Serial capture.
- NEW (`CodeBuilder`): (B4J), `capture_hmi.py` / B4J Console receiver, and `getting_started.md`.
