### rHMITiles by rwblinn
### 12/21/2026
[B4X Forum - B4R - Libraries](https://www.b4x.com/android/forum/threads/172771/)

**rHMITiles** Industrial IoT & Smart-Home HMI Tiles add-on for rEEZStudio (LVGL 9 / ESP32).  
  
**rHMITiles**, an open-source Industrial IoT (IIoT) and Smart-Home HMI widget library built on rEEZStudio (LVGL 9) and rLovyanGFXEx for ESP32 touchscreen displays (tested on the CYDs Sunton ESP32-2432S028 2.8" (320×240) and Freenove ESP32 4.0" TFT (320x480).).  
Instead of mapping dozens of individual labels, bars, and buttons per screen, every tile in rHMITiles is designed once in EEZ Studio as a reusable User Widget and controlled in B4R through a single root handle (ULong) with a unified Industrial Dark Theme.  
  
**HMITile Catalog (#13)**  
  
[TABLE width="100%"]  
[TR]  
[td width="15.412%"]**SensorReadout (`sro`)**[/td][td width="84.588%"]Compact `120 × 120` telemetry card with optional header symbol icon, title, large value readout, and unit/status footer.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**HomeReadout (`hro`)**[/td][td width="84.588%"]Wide `210 × 120` primary telemetry card with optional header symbol icon, title, extra-large `MONTSERRAT\_32` value readout, and unit/status footer.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**MultiReadout (`mro`)**[/td][td width="84.588%"]Compact `120 × 120` `3 × 2` (6-cell) string readout grid with optional header symbol icon, title, individual cell color highlighting, and status footer.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**IndicatorCard (`ind`)**[/td][td width="84.588%"]`120 × 120` pilot lamp card with optional header symbol icon, title, flat matte circular LED indicator, and status footer.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**DeviationBar (`dev`)**[/td][td width="84.588%"]Center-zero process deviation bar (`PV - SP`) with warning/alarm thresholds and `PV` / `SP` / `DEV` readouts.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**PIDFaceplate (`pid`)**[/td][td width="84.588%"]Loop controller faceplate with vertical `PV` bar, movable `SP` marker line, `PV` / `SP` / `DEV` / `VLV %` readouts, and `+` / `-` buttons.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**Gauge (`gag`)**[/td][td width="84.588%"]Arc gauge card with range-scaled arc indicator, center readout, and unit footer.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**Spinbox (`spb`)**[/td][td width="84.588%"]Numeric setpoint control with `-` / `+` buttons and configurable `Min` / `Max` / `Step`.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**TrendChart (`cht`)**[/td][td width="84.588%"]Rolling left-to-right trend chart with built-in left Y-axis `lv\_scale` and sample counters.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**SwitchCard (`swi`)**[/td][td width="84.588%"]Toggle switch card with configurable `ON` / `OFF` colors and status footer.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**ListBox (`lst`)**[/td][td width="84.588%"]Scrollable 3-row selection roller with solid highlight bar.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**AlarmBanner (`alm`)**[/td][td width="84.588%"]Alarm & status banner with calm normal state and full-card warning/alarm color states.[/td]  
[/TR]  
[TR]  
[td width="15.412%"]**SliderCard (`sld`)**[/td][td width="84.588%"]Horizontal slider card with live readout and built-in bottom `lv\_scale` (`Min` / `Mid` / `Max`).[/td]  
[/TR]  
[/TABLE]  
  
**Screenshot Selected HMITiles - Sunton ESP32-2432S028 2.8" (320×240)**  
  
![](https://www.b4x.com/android/forum/attachments/175609)  
  
  
**Key Highlights**  

- 1-Handle Root API: Initialize, style, update, and read any tile using a single ULong handle plus generic helpers (SetBorder, SetText, SetValue, GetValue).
- B4J CodeBuilder Tool Included: Parses EEZ Studio's generated screens.h and outputs ready-to-paste B4R code (Process\_Globals, MapObjects, SetHMITiles, RegisterClick, and EEZ\_Click) for all components or individual tiles.
- Built-In Zero-RAM Screenshot Capture: Call hmi.TakeScreenshot in B4R to stream pixel-perfect 16-bit RGB565 screenshots over Serial to the included B4J Console or Python PNG receiver.

**Screenshot B4J CodeBuilder**  
  
![](https://www.b4x.com/android/forum/attachments/175610)  
*B4J 10.7 B4XPages Project*  
  
**Dependencies**  

- rEEZStudio (v0.41+)
- rLovyanGFXEx (v1.31+)
- Arduino Libraries: lvgl (v9.6.0+), LovyanGFX (v1.3.1+)

**Attached Package**  

- rHMITiles.zip — Library files (rHMITiles.h, rHMITiles.cpp, rHMITiles.xml), EEZ Studio User Widget catalog (HMITiles.eez-project), multi-page demo project (Examples/01-HMITiles), and Tools/ (CodeBuilder B4J project + Serial screenshot receiver).
- README.md — Full API summary and folder layout.
- GETTING\_STARTED.md — Step-by-step tutorial for your first B4R app and creating custom User Widgets.

**Disclaimer**  

- rEEZStudio is an independent, community-driven open-source wrapper for B4R and is not affiliated with, endorsed by, or maintained by Envox / EEZ, LVGL, or Anywhere Software. All trademarks belong to their respective owners.
- All product names, logos, protocols, and brands are property of their respective owners.
- This library is **not intended for professional, commercial, or critical industrial application**.

**Credits**  

- [Envox / EEZ](https://envox.eu)
- [LVGL Gábor Kiss-Vámosi (kisvegabor)](https://lvgl.io)
- [LovyanGFX (lovyan03)](https://github.com)
- [B4R Anywhere Software](https://www.b4x.com/b4r.html) and community members for bringing EEZ Studio to attention

**License**  

- rHMITiles released under the MIT License.
- Third-party libraries (LVGL, LovyanGFX) and EEZ Studio (generated code) remain under their respective licenses.