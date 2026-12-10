### B4XDaisyUIKit - MeadowMind via OPTA i.e One-Prompt-To-Final-App by Mashiane
### 12/06/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172742/)

Hi  
  
[B4XDaisyUIKit](https://www.b4x.com/android/forum/threads/b4x-b4a-b4xdaisyuikit-native-components-inspired-by-daisyui-tailwind.170352/) is a b4x UI framework, its mainly built with AI in mind however you can use the abstract designer. This tutorial looks at how we can use One-Prompt-To-Final-App approaches in creating an app. The reason I followed this approach is testing whether the AI skills I have created can work top to bottom and create a working app. I am including the source code of the app here.  
  
**What is One-Prompt-To-Final-App?  
  
One-Prompt-To-Final-App (OPTA)** describes an AI-assisted software development approach in which you give an AI coding agent a comprehensive natural-language prompt describing an application, and the agent takes responsibility for building the application through to a working, deployable product.  
  
**These are the screens of the app.**  
  
![](https://www.b4x.com/android/forum/attachments/175344) ![](https://www.b4x.com/android/forum/attachments/175345)  
  
**The OTPA**  
  

```B4X
Create a complete, runnable single-screen native B4A / B4XPages wellness and sleep journal app named "MeadowMind" (project App1_MeadowJournal, package com.sithaso.test.meadowmind) using B4XDaisyUIKit and SithasoMPACharts (DataSet API only, no ApplyNightfallTheme).  
  
1. Project Setup & Theme  
- Portrait orientation, #IncludeTitle: False, targetSdkVersion 35, #AdditionalJar: mpChartLib and kotlin-stdlib-2.0.21, plus icon.png and Files/ dock-home.svg, calendar-solid.svg, heart-solid.svg.  
- Register and activate a custom B4XDaisyVariants theme named "meadow" before creating any UI views:  
  –color-base-100: 0xFFFAF7F2 (warm cream canvas)  
  –color-base-200: 0xFFFFFFFF (card paper)  
  –color-base-300: 0xFFE6DFD3 (linen hairline)  
  –color-base-content: 0xFF1F2933  
  –color-primary: 0xFF2D6A4F (deep botanical sage), –color-primary-content: 0xFFFFFFFF  
  –color-secondary: 0xFFD97706 (amber ochre), –color-accent: 0xFFE07A5F (terracotta)  
  –color-neutral: 0xFF52606D, –color-success: 0xFF2D6A4F, –color-warning: 0xFFD97706, –color-error: 0xFFDC2626  
  –radius-box: "1rem", –border: "1px".  
- Resolve colors via B4XDaisyVariants.GetTokenColor and pass them directly to the charts so UI and charts share one visual system.  
  
2. Layout & UI Chrome (B4XDaisyUIKit)  
- Top B4XDaisyNavbar (height 56dip, Shadow "none", Variant "base-100"): AddTitleToStart("MeadowMind") and AddButtonToEnd("streak", "7d Streak", "success", 92dip, 32dip, False) with Style = "soft".  
- Bottom B4XDaisyDock (height 74dip at Root.Height - 74dip so labels clear the Android gesture bar, Shadow "none"): 3 items ("Journal" -> dock-home.svg, "Trends" -> calendar-solid.svg, "Goals" -> heart-solid.svg), ActiveIndex = 0.  
- Center B4XDaisyPageScroll (top 56dip, height Root.Height - 56dip - 74dip, PagePadding = 16, YGap = 14, AutoFitHeight = True, BackgroundColor = canvas).  
- Inside pageScroll.Panel:  
  a) Heading B4XDaisyText "Morning Reflection" (TextSize = 22, FontBold = True, Variant = "base-content", height 36dip) + subtitle "Sleep quality up +8% this week (sample wellness log)" (TextSize = 13, Variant = "neutral", height 22dip).  
  b) Horizontal 2-item B4XDaisyStat (height 114dip, Shadow = "none", Rounded = "rounded-xl", BorderWidth = "1"):  
     - "Sleep Avg": "7h 48m" / "+24m vs goal" (ValueColor = "primary")  
     - "Resting HR": "56 bpm" / "Calm baseline" (ValueColor = "accent")  
  
3. Charts (mounted inside B4XDaisyCard via card.getBodyContainer with ShowTitle left False, HeaderPaddingHorizontal = 0, AllowZoom = False, DragEnabled = False, DisableScroll, card.Base_Resize, and final pageScroll.AutoFit)  
- Card 1 ("Recovery & Sleep Balance", Style = "border", Shadow = "none", Rounded = "rounded-2xl", chart height 250dip):  
  - CHART_RADIAL with Palette = Array As Int(cPrimary, cAccent, cSecondary), Subtitle = "Last night vs 100% readiness target" (ShowSubtitle = True).  
  - RingWidth = 13, RingGap = 6, RingGradient = True, CenterText = "84%", CenterSubtext = "Recovery" (keep rings thin enough that center text has clean clearance).  
  - Compact bottom legend (~8-16dip gap): SelectionShift = 0, MinOffset = 0, LegendDrawInside = True, ExtraBottomOffset = 6, LegendTextColor = cInk.  
  - 3 datasets via AddDataSet + AddValues + AddLabels: Deep (86), REM (78), Calm (90).  
- Card 2 ("7-Day Sleep Duration", Style = "border", Shadow = "none", Rounded = "rounded-2xl", chart height 225dip):  
  - CHART_COLUMN with Subtitle = "Hours per night (peak Thu 8.4h)" (ShowSubtitle = True), XAxisPosition = XAXIS_BOTTOM, DrawAxisLine = False, DrawXGrid = False, GridColor = cHairline, AxisMinimum = 0, AxisMaximum = 10, Decimals = 1, BarCornerStyle = BAR_CORNER_TIP, BorderRadius = 10, FitBars = True, ValueFontSize = 10, ValueTextColor = cInk, LegendEnabled = LEGEND_HIDE.  
  - Dashed goal line: AddLimitLinePosition("Goal 8h", 8.0, cSecondary, 1.5, True, LIMIT_LINE_POS_LEFT_TOP).  
  - Data (Mon..Sun): (7.2, 7.6, 7.4, 8.4, 7.8, 8.1, 8.1) with SetDataSetColors highlighting Thu in cPrimary and all other days in 0xFFA3C9B8.  
  
4. Verification  
- Compile with B4ABuilder, install and launch on emulator-5554, verify 0 AndroidRuntime errors in LogCat, and inspect top and scrolled-bottom screenshots to confirm zero clipped text, ~8-16dip ring-to-legend spacing, clean center-ring clearance, and unclipped dock labels.
```

  
  
#SharingTheGoodness