### B4XDaisyUIKit - ObsidianGrid via OPTA i.e. One-Prompt-To-Final-App by Mashiane
### 12/06/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172743/)

Hi  
  
*This tutorial is a continuation of this one* [*here*](https://www.b4x.com/android/forum/threads/b4xdaisyuikit-meadowmind-via-opta-i-e-one-prompt-to-final-app.172742/)*.*   
  
To test our AI skills, a second approach was needed to have a contrasting theme app, thus this 2nd example.  
  
Anyway…  
  
[B4XDaisyUIKit](https://www.b4x.com/android/forum/threads/b4x-b4a-b4xdaisyuikit-native-components-inspired-by-daisyui-tailwind.170352/) is a b4x UI framework, its mainly built with AI in mind however you can use the abstract designer. This tutorial looks at how we can use One-Prompt-To-Final-App approaches in creating an app. The reason I followed this approach is testing whether the AI skills I have created can work top to bottom and create a working app. I am including the source code of the app here.  
  
**What is One-Prompt-To-Final-App?  
  
One-Prompt-To-Final-App (OPTA)** describes an AI-assisted software development approach in which you give an AI coding agent a comprehensive natural-language prompt describing an application, and the agent takes responsibility for building the application through to a working, deployable product.  
  
  
**These are the screens of the app.  
![](https://www.b4x.com/android/forum/attachments/175348) ![](https://www.b4x.com/android/forum/attachments/175349)  

```B4X
Create a complete, runnable single-screen native B4A / B4XPages dark telemetry console app named "ObsidianGrid" (project App2_ObsidianOps, package com.sithaso.test.obsidianops) using B4XDaisyUIKit and SithasoMPACharts (DataSet API only, no ApplyNightfallTheme).  
  
1. Project Setup & Theme  
- Portrait orientation, #IncludeTitle: False, targetSdkVersion 35, #AdditionalJar: mpChartLib and kotlin-stdlib-2.0.21, plus icon.png and Files/ dock-settings.svg, stat_bolt.svg, table-cells-solid.svg, triangle-exclamation-solid.svg.  
- Register and activate a custom B4XDaisyVariants theme named "obsidian" before creating any UI views:  
  –color-base-100: 0xFF0B1120 (deep slate canvas)  
  –color-base-200: 0xFF131D33 (elevated slate card surface)  
  –color-base-300: 0xFF233252 (steel border)  
  –color-base-content: 0xFFE2E8F0  
  –color-primary: 0xFF06B6D4 (electric cyan), –color-secondary: 0xFFF59E0B (amber), –color-accent: 0xFF8B5CF6 (violet)  
  –color-neutral: 0xFF94A3B8, –color-info: 0xFF38BDF8, –color-success: 0xFF10B981, –color-warning: 0xFFF59E0B, –color-error: 0xFFF43F5E  
  –radius-box: "0.75rem", –border: "1px".  
- Resolve colors via B4XDaisyVariants.GetTokenColor and use cGrid = 0x2894A3B8.  
  
2. Layout & UI Chrome (B4XDaisyUIKit)  
- Top B4XDaisyNavbar (height 56dip, Shadow "sm", Variant "base-200"): AddTitleToStart("ObsidianGrid") and AddButtonToEnd("alertBtn", "1 Alert", "error", 84dip, 32dip, False).  
- Bottom B4XDaisyDock (height 74dip at Root.Height - 74dip to clear the gesture bar, Shadow "sm"): 4 items ("Telemetry" -> stat_bolt.svg, "Nodes" -> table-cells-solid.svg, "Alerts" -> triangle-exclamation-solid.svg, "Config" -> dock-settings.svg), ActiveIndex = 0.  
- Center B4XDaisyPageScroll (top 56dip, height Root.Height - 56dip - 74dip, PagePadding = 12, YGap = 10, AutoFitHeight = True, BackgroundColor = canvas).  
- Inside pageScroll.Panel:  
  a) Compact header B4XDaisyText "CLUSTER TELEMETRY · US-EAST" (TextSize = 14, FontBold = True, Variant = "primary", height 22dip) + subtitle "Latency spike detected on edge-03 (sample telemetry)" (TextSize = 12, Variant = "neutral", height 20dip).  
  b) Horizontal 2-item B4XDaisyStat (height 114dip, Shadow = "md", Rounded = "rounded-xl", BorderWidth = "1", 2 items so nothing clips horizontally on a 360dp phone):  
     - "Uptime (24h)": "99.94%" / "0 cluster drops" (ValueColor = "success")  
     - "Edge P95": "84ms" / "SLA 120ms · 2 alerts" (ValueColor = "info")  
  
3. Charts & Bottom CTA (mounted inside B4XDaisyCard with BackgroundColor = cCard, Style = "border", Shadow = "md", Rounded = "rounded-xl", card.getBodyContainer, ShowTitle left False, HeaderPaddingHorizontal = 0, AllowZoom = False, DragEnabled = False, DisableScroll, card.Base_Resize)  
- IMPORTANT dark-card rule: set Chart.BackgroundColor = cCard on both charts (do not leave BackgroundColor transparent) so SithasoMPACharts renders light, high-contrast axis tick labels on dark surfaces.  
- Card 1 ("P95 Latency vs SLA", chart height 235dip):  
  - Multi-series linear CHART_LINE (keep default linear LineMode so spikes stay honest, not bezier-smoothed), Palette = Array As Int(cPrimary, cAccent), Subtitle = "10:00–10:25 UTC · Dashed red = 120ms SLA" (ShowSubtitle = True), XAxisPosition = XAXIS_BOTTOM, DrawAxisLine = False, DrawXGrid = False, GridColor = cGrid, DrawValues = False, AxisMinimum = 0, AxisMaximum = 160, AxisSuffix = "ms", LineWidth = 2.5, FillGradient = True, PillMarkerEnabled = True, AvoidFirstLastClipping = True, LegendTextColor = cInk.  
  - AddLimitLinePosition("", 120, cError, 1.5, True, LIMIT_LINE_POS_LEFT_TOP) with an empty label (stated in Subtitle instead of dark text over dark slate).  
  - Labels: ("10:00", "10:05", "10:10", "10:15", "10:20", "10:25").  
  - Series "Edge P95" (with SetDataSetFillVisible(dsEdge, True)): (62, 74, 68, 134, 96, 84); Series "Core P95": (44, 48, 46, 58, 52, 49).  
- Card 2 ("Error Budget Burn by Node", chart height 210dip):  
  - Horizontal ranked CHART_BAR, Palette = Array As Int(cPrimary), BackgroundColor = cCard, Subtitle = "Percent of monthly budget consumed" (ShowSubtitle = True), XAxisPosition = XAXIS_BOTTOM, DrawAxisLine = False, DrawXGrid = False, GridColor = cGrid, AxisMinimum = 0, AxisMaximum = 100, AxisSuffix = "%", BarCornerStyle = BAR_CORNER_TIP, BorderRadius = 6, FitBars = True, ValueTextColor = cInk, ValueFontSize = 10, LegendEnabled = LEGEND_HIDE.  
  - Labels: ("cache-01", "auth-01", "api-02", "edge-03"), values: (12, 24, 42, 78) with SetDataSetColors highlighting edge-03 in cError and others in cPrimary.  
- Bottom CTA B4XDaisyButton: "Acknowledge Edge-03 Alert" (Variant = "warning", Size = "md", width = cardBudget.GetActualWidth, height = 48dip), followed by pageScroll.AutoFit.  
  
4. Verification  
- Compile with B4ABuilder, install and launch on emulator-5554, verify 0 AndroidRuntime errors in LogCat, and inspect top and scrolled-bottom screenshots to confirm bright readable axis ticks, zero clipped stat items, aligned CTA width, and smooth scroll.
```**