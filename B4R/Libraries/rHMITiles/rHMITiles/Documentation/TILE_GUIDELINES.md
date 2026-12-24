# TILE_GUIDELINES.md

# rHMITiles Design Guidelines

Layout, sizing, and EEZ Studio widget standards for **rHMITiles** UserWidgets.

---

## 1. Screen Frame (480 × 320 Landscape)

- **Header:** `Y = 0`, `H = 24`
- **Content Area:** `Y = 24` to `288` (`H = 264`)
- **Footer:** `Y = 288`, `H = 32` (holds 32 px navigation buttons: Home, Prev, Next)

---

## 2. Standard Tile Sizes & Grid Placement

| Tier | Size (`W × H`) | Row Fit (`480 × 320`) | Tiles |
| :--- | :--- | :--- | :--- |
| **Small (Square)** | `120 × 120` | 3 per row (`X = 30, 180, 330`) | `SensorReadout` (`sro`), `MultiReadout` (`mro`), `IndicatorCard` (`ind`), `SwitchCard` (`swi`), `Gauge` (`gag`) |
| **Medium (1.5× Wide)** | `180 × 120` | 2 per row (`X = 40, 260`) | `Spinbox` (`spb`) |
| **Wide (Double)** | `210 × 120` | 2 per row (`X = 20, 250`) | `HomeReadout` (`hro`), `SliderCard` (`sld`), `DeviationBar` (`dev`), `AlarmBanner` (`alm`), `TrendChart` (`cht`) |
| **Tall / Faceplate** | `120 × 160` / `210 × 180` | Custom placement in Content Area | `ListBox` (`lst`, `120 × 160`), `PidFaceplate` (`pid`, `210 × 180`) |

### Vertical Row Positions (`H = 120` Tiles)
- **Row 1:** `Y = 32` (`Y = 32` to `152`)
- **Row 2:** `Y = 160` (`Y = 160` to `280`, `8 px` vertical gap)

---

## 3. Common Inner Elements & Theme Palette

Every tile uses a top Title band (`Y = 4`), centered Content area, and bottom Sub band (`Y = TileH - 20`).

| Element | Position & Size | Font (LVGL Montserrat) | Alignment & Color |
| :--- | :--- | :--- | :--- |
| **Background Panel** (`*_pnl_bg`) | `X = 0, Y = 0, W = 100%, H = 100%` | — | BG `#1E293B`, Border `#475569`, Radius `8` |
| **Icon** (`*_lbl_icon`, optional) | `X = 6, Y = 4, W = 14, H = 16..20` | `MONTSERRAT_14` | Text `#94A3B8` (tinted by `Style()` border color) |
| **Title** (`*_lbl_title`) | `X = 0, Y = 4, W = 100%, H = Content` | `MONTSERRAT_14` | Align `CENTER`, Color `#94A3B8` |
| **Primary Value** (`*_lbl_value`) | `X = 0, Y = 42..49, W = 100%, H = Content` | `MONTSERRAT_20` / `24` / `32` | Align `CENTER`, Color `#FFFFFF` |
| **Subtitle** (`*_lbl_sub`) | `X = 0, Y = 100` *(or `TileH - 20`)*, `W = 100%, H = Content` | `MONTSERRAT_12` | Align `CENTER`, Color `#64748B` or `#94A3B8` |

---

## 4. EEZ Studio & `rHMITiles` Rules

- **Root Container:** Same dimensions as the background panel, `Clickable = ON`, transparent background.
- **Background Panel (`Panel 0`):** `X = 0, Y = 0, W = 100%, H = 100%`, `Scrollable = OFF`, `Scrollbar = OFF`.
- **Widget Creation Order Matters:** `rHMITiles` resolves child widgets by creation index (`getNthPanel`, `getNthLabel`, etc.). Always keep the exact child order listed in each tile specification below.
- **Unused Icons:** Hidden automatically when `symIcon = hmi.SYM_NONE` (`0xFF`).
- **String Parameters:** All text setters and getters in `rHMITiles` use B4R `String` (`B4RString*`).

---

##	Tile Name		Prefix	Size (W × H)	Core Purpose
1	SensorReadout	sro		120 × 120		Single sensor value with optional icon, title, and subtitle
2	MultiReadout	mro		120 × 120		6-cell (3 × 2) compact string readout grid
3	DeviationBar	dev		210 × 120		Symmetrical PV vs. SP deviation bar with min/max/dev readouts
4	PidFaceplate	pid		210 × 180		Full PID controller card with PV bar, SP/DEV/VLV readouts, and +/- buttons
5	Gauge			gag		120 × 120		Circular arc gauge with centered numeric value
6	Spinbox			spb		180 × 120		Numeric spinbox input with - and + adjustment buttons
7	TrendChart		cht		210 × 120		Live trend line/bar chart card
8	SwitchCard		swi		120 × 120		On/off toggle switch card
9	ListBox			lst		120 × 160		Scrollable roller selection list
10	AlarmBanner		alm		210 × 120		Wide alarm state display banner
11	SliderCard		sld		210 × 120		Interactive horizontal slider with live value display
12	HomeReadout		hro		210 × 120		Wide primary readout card with large montserrat_32 value and optional icon
13	IndicatorCard	ind		120 × 120		Status LED indicator card with optional icon

---

### SensorReadout
- Base
	- Name: SensorReadout
	- Prefix: sro
	- Position & Size: x=0, y=0, w=120, h=120

- Panel Background
	- Name: sro_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B
	- Border: Color=#475569, Width=1
	- Flags: Scrollable OFF

- Label icon (Label 0)
	- Name: sro_lbl_icon
	- Position & Size: x=6, y=4, w=14, h=14
	- Text: Color=###94A3B8, Opacity=255, Font=MONTSERRAT_14
	- Misc: Radius=0 
	- Flags: Scrollable OFF
	
- Label Title (Label 1)
	- Name: sro_lbl_title
	- Position & Size: x=0, y=0, w=100%, h=Content
	- Text: Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF

- Label Value (Label 2)
	- Name: sro_lbl_value
	- Position & Size: x=0, y=42, w=100%, h=Content
	- Text: Color=#FFFFFF, Font=MONTSERRAT_24, Align=CENTER
	- Flags: Scrollable OFF

- Label Sub (Label 3)
	- Name: sro_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: Color=#64748B, Font=MONTSERRAT_12, Align=CENTER
	- Flags: Scrollable OFF

---

### MultiReadout
- Base
	- Name: MultiReadout
	- Prefix: mro
	- Position & Size: x=0, y=0, w=120, h=120

- Panel Background
	- Name: mro_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B
	- Border: Color=#475569, Width=1
	- Misc: Radius=8
	- Flags: Scrollable OFF

- Label Icon (Label 0)
	- Name: mro_lbl_icon
	- Position & Size: x=6, y=4, w=14, h=14
	- Text: Color=#94A3B8, Opacity=255, Font=MONTSERRAT_14
	- Misc: Radius=0
	- Flags: Scrollable OFF

- Label Title (Label 1)
	- Name: mro_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF

- Label Cell 1 (Label 2)
	- Name: mro_lbl_c1
	- Position & Size: x=4, y=25, w=54, h=22
	- Text: Color=#64748B, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF

- Label Cell 2 (Label 3)
	- Name: mro_lbl_c2
	- Position & Size: x=60, y=25, w=54, h=22
	- Text: Color=#64748B, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF

- Label Cell 3 (Label 4)
	- Name: mro_lbl_c3
	- Position & Size: x=4, y=50, w=54, h=22
	- Text: Color=#64748B, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF

- Label Cell 4 (Label 5)
	- Name: mro_lbl_c4
	- Position & Size: x=60, y=50, w=54, h=22
	- Text: Color=#64748B, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF

- Label Cell 5 (Label 6)
	- Name: mro_lbl_c5
	- Position & Size: x=4, y=75, w=54, h=22
	- Text: Color=#64748B, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF

- Label Cell 6 (Label 7)
	- Name: mro_lbl_c6
	- Position & Size: x=60, y=75, w=54, h=22
	- Text: Color=#64748B, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF

- Label Sub (Label 8)
	- Name: mro_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: Color=#64748B, Font=MONTSERRAT_12, Align=CENTER
	- Flags: Scrollable OFF

---

### DeviationBar
- Base
	- Name: DeviationBar
	- Prefix: dev
	- Position & Size: x=0, y=0, w=210, h=120

- Panel Background
	- Name: dev_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B
	- Border: Color=#475569, Width=1, Opacity=255
	- Misc: Radius=8
	- Flags: Scrollable OFF, Scrollbar OFF

- Bar Deviation
	- Name: dev_bar_dev
	- Position & Size: x=11, y=50, w=90%, h=20
	- Mode: SYMMETRICAL
	- Background: Color=#0F172A, Opacity=255
	- Border: Color=#475569, Width=1
	- Misc: Radius=0
	- Flags: Scrollbar OFF

- Panel Deviation Indicator
	- Name: dev_pnl_dev_ind
	- Position & Size: x=105, y=50, w=2, h=22
	- Background: Color=#22C55E

- Label Min (Label 0)
	- Name: dev_lbl_min
	- Position & Size: x=5, y=33, w=36, h=20
	- Text: "-50", Color=#94A3B8, Font=MONTSERRAT_12, Align=LEFT

- Label SP (Label 1)
	- Name: dev_lbl_sp
	- Position & Size: x=87, y=33, w=36, h=20
	- Text: "SP", Color=#FFFFFF, Font=MONTSERRAT_12, Align=CENTER

- Label Max (Label 2)
	- Name: dev_lbl_max
	- Position & Size: x=170, y=33, w=36, h=20
	- Text: "+50", Color=#94A3B8, Font=MONTSERRAT_12, Align=RIGHT

- Label PV Value (Label 3)
	- Name: dev_lbl_pv
	- Position & Size: x=5, y=73, w=60, h=20
	- Text: "PV: 150", Color=#FFFFFF, Font=MONTSERRAT_12, Align=LEFT
	- Flags: Scrollable OFF, Scrollbar OFF

- Label SP Value (Label 4)
	- Name: dev_lbl_sp_val
	- Position & Size: x=70, y=73, w=70, h=20
	- Text: "SP: 150", Color=#94A3B8, Font=MONTSERRAT_12, Align=CENTER
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Deviation Value (Label 5)
	- Name: dev_lbl_dev_val
	- Position & Size: x=145, y=73, w=60, h=20
	- Text: "DEV: 150", Color=#22C55E, Font=MONTSERRAT_12, Align=RIGHT
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Title (Label 6)
	- Name: dev_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Sub (Label 7)
	- Name: dev_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: "Sub", Color=#64748B, Font=MONTSERRAT_12, Align=CENTER
	- Flags: Scrollable OFF, Scrollbar OFF

---

### PidFaceplate
- Base
	- Name: PidFaceplate
	- Prefix: pid
	- Position & Size: x=0, y=0, w=210, h=180

- Panel Background
	- Name: pid_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B, Opacity=255
	- Border: Color=#475569, Width=1
	- Flags: Scrollable OFF, Scrollbar OFF

- Bar PV
	- Name: pid_bar_pv
	- Position & Size: x=13, y=25, w=32, h=130
	- Range: Min=100, Max=220, Value=150
	- Background: Color=#0F172A, Opacity=255
	- Border: Color=#475569, Width=1, Opacity=255
	- Misc: Radius=0
	- Flags: Scrollbar OFF

- Panel PV Bar Indicator
	- Name: pid_pnl_pv_bar_ind
	- Position & Size: x=13, y=90, w=32, h=2
	- Background: Color=#22C55E, Opacity=255
	- Flags: Scrollbar OFF

- Label PV Tag (Label 0)
	- Name: pid_lbl_pv_tag
	- Position & Size: x=55, y=26, w=45, h=16
	- Text: "PV", Color=#94A3B8, Font=MONTSERRAT_12

- Label PV Value (Label 1)
	- Name: pid_lbl_pv
	- Position & Size: x=55, y=44, w=85, h=32
	- Text: "150.0", Color=#FFFFFF, Font=MONTSERRAT_24

- Label SP Tag (Label 2)
	- Name: pid_lbl_sp_tag
	- Position & Size: x=55, y=79, w=45, h=16
	- Text: "SP", Color=#94A3B8, Font=MONTSERRAT_12

- Label SP Value (Label 3)
	- Name: pid_lbl_sp
	- Position & Size: x=90, y=79, w=60, h=20
	- Text: "150.0", Color=#38BDF8, Font=MONTSERRAT_14

- Label Dev Tag (Label 4)
	- Name: pid_lbl_dev_tag
	- Position & Size: x=55, y=104, w=40, h=16
	- Text: "DEV", Color=#94A3B8, Font=MONTSERRAT_12

- Label Dev Value (Label 5)
	- Name: pid_lbl_dev
	- Position & Size: x=90, y=104, w=50, h=20
	- Text: "0", Color=#22C55E, Font=MONTSERRAT_14

- Label Valve Tag (Label 6)
	- Name: pid_lbl_vlv_tag
	- Position & Size: x=55, y=129, w=40, h=16
	- Text: "VLV", Color=#94A3B8, Font=MONTSERRAT_12

- Label Valve Value (Label 7)
	- Name: pid_lbl_vlv
	- Position & Size: x=90, y=129, w=60, h=20
	- Text: "50%", Color=#FFFFFF, Font=MONTSERRAT_14

- Bar Valve
	- Name: pid_bar_vlv
	- Position & Size: x=57, y=146, w=93, h=10
	- Range: Value=50
	- Flags: Scrollbar OFF

- Button SP Up
	- Name: pid_btn_sp_up
	- Position & Size: x=158, y=31, w=40, h=40
	- Flags: Scrollbar OFF
	- Child Label: Text="+", Align=CENTER, Font=MONTSERRAT_20, Size=Content

- Button SP Down
	- Name: pid_btn_sp_dn
	- Position & Size: x=158, y=91, w=40, h=40
	- Flags: Scrollbar OFF
	- Child Label: Text="-", Align=CENTER, Font=MONTSERRAT_20, Size=Content

- Label Title (Label 8)
	- Name: pid_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=20
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Sub (Label 9)
	- Name: pid_lbl_sub
	- Position & Size: x=0, y=162, w=100%, h=Content
	- Text: "Sub", Color=#64748B, Font=MONTSERRAT_12, Align=CENTER
	- Flags: Scrollable OFF, Scrollbar OFF

### Gauge
- Base
	- Name: Gauge
	- Prefix: gag
	- Position & Size: x=0, y=0, w=120, h=120

- Panel Background
	- Name: gag_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B
	- Border: Color=#475569, Width=2
	- Misc: Radius=8
	- Flags: Scrollable OFF

- Arc Value
	- Name: gag_arc_val
	- Position & Size: x=24, y=21, w=73, h=78
	- Range: Value=25
	- Flags: Clickable OFF

- Label Title (Label 0)
	- Name: gag_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER

- Label Value (Label 1)
	- Name: gag_lbl_value
	- Position & Size: x=0, y=47, w=100%, h=Content
	- Text: "0", Color=#FFFFFF, Font=MONTSERRAT_20, Align=CENTER

- Label Sub (Label 2)
	- Name: gag_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: "SUB", Color=#94A3B8, Font=MONTSERRAT_12, Align=CENTER

---

### Spinbox
- Base
	- Name: Spinbox
	- Prefix: spb
	- Position & Size: x=0, y=0, w=180, h=120

- Panel Background
	- Name: spb_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B, GradDir=NONE
	- Border: Color=#475569
	- Misc: Radius=8
	- Flags: Scrollable OFF

- Label Title (Label 0)
	- Name: spb_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER

- Label Sub (Label 1)
	- Name: spb_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: "SUB", Color=#94A3B8, Font=MONTSERRAT_12, Align=CENTER

- Spinbox Value
	- Name: spb_box_val
	- Position & Size: x=52, y=38, w=76, h=40
	- Format: Digits=3, SeparatorPos=0
	- Range: Min=0, Max=100, Rollover=OFF, Step=1, Value=0
	- Text: Font=MONTSERRAT_20

- Button Down
	- Name: spb_btn_dn
	- Position & Size: x=10, y=38, w=38, h=40
	- Child Label: Text="-", Align=CENTER, Font=MONTSERRAT_16, Size=Content

- Button Up
	- Name: spb_btn_up
	- Position & Size: x=132, y=38, w=38, h=40
	- Child Label: Text="+", Align=CENTER, Font=MONTSERRAT_16, Size=Content

---

### TrendChart
- Base
	- Name: TrendChart
	- Prefix: cht
	- Position & Size: x=0, y=0, w=210, h=120

- Panel Background
	- Name: cht_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B, GradDir=NONE
	- Border: Color=#475569
	- Misc: Radius=8
	- Flags: Scrollable OFF

- Label Title (Label 0)
	- Name: cht_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER

- Chart Trend
	- Name: cht_val_trend
	- Position & Size: x=11, y=24, w=90%, h=73

- Label Sub (Label 1)
	- Name: cht_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: "SUB", Color=#94A3B8, Font=MONTSERRAT_12, Align=CENTER

### SwitchCard
- Base
	- Name: SwitchCard
	- Prefix: swi
	- Position & Size: x=0, y=0, w=120, h=120

- Panel Background
	- Name: swi_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B, GradDir=NONE
	- Border: Color=#475569
	- Misc: Radius=8
	- Flags: Scrollable OFF

- Label Title (Label 0)
	- Name: swi_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER

- Label Sub (Label 1)
	- Name: swi_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: "SUB", Color=#94A3B8, Font=MONTSERRAT_12, Align=CENTER

- Switch Toggle
	- Name: swi_btn_toggle
	- Position & Size: x=25, y=42, w=70, h=36
	- Border: Width=0
	- Outline: Width=0

---

### ListBox
- Base
	- Name: ListBox
	- Prefix: lst
	- Position & Size: x=0, y=0, w=120, h=160

- Panel Background
	- Name: lst_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B, GradDir=NONE
	- Border: Color=#475569
	- Misc: Radius=8
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Title (Label 0)
	- Name: lst_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER

- Label Sub (Label 1)
	- Name: lst_lbl_sub
	- Position & Size: x=0, y=142, w=100%, h=Content
	- Text: "SUB", Color=#94A3B8, Font=MONTSERRAT_12, Align=CENTER

- Roller Select
	- Name: lst_btn_select
	- Position & Size: x=5, y=25, w=110, h=115
	- Options: "", Mode=NORMAL
	- Text: Font=MONTSERRAT_14
	- Misc: Radius=0, RadialOffset=0
	- Flags: Scrollbar OFF

---

### AlarmBanner
- Base
	- Name: AlarmBanner
	- Prefix: alm
	- Position & Size: x=0, y=0, w=210, h=120

- Panel Background
	- Name: alm_pnl_bg
	- Position & Size: x=0, y=0, w=210, h=120
	- Background: Color=#1E293B, GradDir=NONE
	- Border: Color=#475569
	- Misc: Radius=8
	- Flags: Scrollable OFF

- Label Title (Label 0)
	- Name: alm_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER

- Label Sub (Label 1)
	- Name: alm_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: "SUB", Color=#94A3B8, Font=MONTSERRAT_12, Align=CENTER

- Label State (Label 2)
	- Name: alm_lbl_state
	- Position & Size: x=0, y=49, w=100%, h=Content
	- Text: "NORMAL", Color=#FFFFFF, Font=MONTSERRAT_20, Align=CENTER
	- Flags: Scrollable OFF, Scrollbar OFF

### SliderCard
- Base
	- Name: SliderCard
	- Prefix: sld
	- Position & Size: x=0, y=0, w=210, h=120

- Panel Background
	- Name: sld_pnl_bg
	- Position & Size: x=0, y=0, w=210, h=120
	- Background: Color=#1E293B, GradDir=NONE
	- Border: Color=#475569
	- Misc: Radius=8
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Title (Label 0)
	- Name: sld_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollbar OFF

- Label Value (Label 1)
	- Name: sld_lbl_value
	- Position & Size: x=0, y=28, w=100%, h=26
	- Text: "VALUE\n", Color=#FFFFFF, Font=MONTSERRAT_20, Align=CENTER
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Sub (Label 2)
	- Name: sld_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: "SUB", Color=#94A3B8, Font=MONTSERRAT_12, Align=CENTER
	- Flags: Scrollable OFF, Scrollbar OFF

- Slider Value
	- Name: sld_btn_val
	- Position & Size: x=15, y=65, w=85%, h=16
	- Range: Value=25
	- Flags: Scrollbar OFF

---

### HomeReadout
- Base
	- Name: HomeReadout
	- Prefix: hro
	- Position & Size: x=0, y=0, w=210, h=120

- Panel Background
	- Name: hro_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B
	- Border: Color=#475569, Width=4
	- Misc: Radius=8
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Icon (Label 0)
	- Name: hro_lbl_icon
	- Position & Size: x=6, y=4, w=14, h=14
	- Text: Color=#94A3B8, Opacity=255, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Title (Label 1)
	- Name: hro_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER, PadLeft=0
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Value (Label 2)
	- Name: hro_lbl_value
	- Position & Size: x=0, y=42, w=100%, h=36
	- Text: "Value", Color=#FFFFFF, Font=MONTSERRAT_32, Align=CENTER, PadTop=0
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Sub (Label 3)
	- Name: hro_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: "SUB", Color=#64748B, Font=MONTSERRAT_12, Align=CENTER
	- Flags: Scrollable OFF, Scrollbar OFF

### IndicatorCard
- Base
	- Name: IndicatorCard
	- Prefix: ind
	- Position & Size: x=0, y=0, w=120, h=120

- Panel Background
	- Name: ind_pnl_bg
	- Position & Size: x=0, y=0, w=100%, h=100%
	- Background: Color=#1E293B
	- Border: Color=#475569, Width=4
	- Misc: Radius=8
	- Flags: Scrollable OFF, Scrollbar OFF

- Label Icon (Label 0)
	- Name: ind_lbl_icon
	- Position & Size: x=6, y=4, w=14, h=14
	- Text: Color=#94A3B8, Opacity=255, Font=MONTSERRAT_14
	- Flags: Scrollable OFF

- Label Title (Label 1)
	- Name: ind_lbl_title
	- Position & Size: x=0, y=4, w=100%, h=Content
	- Text: "TITLE", Color=#94A3B8, Font=MONTSERRAT_14, Align=CENTER
	- Flags: Scrollable OFF

- LED Indicator
	- Name: ind_led
	- Position & Size: x=42, y=42, w=36, h=36
	- LED: Color=#0000FF, Brightness=255
	- Flags: Clickable OFF

- Label Sub (Label 2)
	- Name: ind_lbl_sub
	- Position & Size: x=0, y=100, w=100%, h=Content
	- Text: "SUB", Color=#64748B, Font=MONTSERRAT_12, Align=CENTER
	- Flags: Scrollable OFF

