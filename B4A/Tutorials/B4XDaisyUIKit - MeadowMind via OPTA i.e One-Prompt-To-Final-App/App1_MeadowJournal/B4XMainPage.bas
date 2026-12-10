B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=9.85
@EndOfDesignText@
#IgnoreWarnings:12,9
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private pageScroll As B4XDaisyPageScroll
	Private radialChart As SithasoMPACharts
	Private barChart As SithasoMPACharts
End Sub

Public Sub Initialize
End Sub

Private Sub B4XPage_Created(Root1 As B4XView)
	Root = Root1
	Root.RemoveAllViews

	RegisterMeadowTheme
	B4XDaisyVariants.SetActiveTheme("meadow")

	Dim cCanvas As Int = B4XDaisyVariants.GetTokenColor("--color-base-100", 0xFFFAF7F2)
	Dim cPrimary As Int = B4XDaisyVariants.GetTokenColor("--color-primary", 0xFF2D6A4F)
	Dim cSecondary As Int = B4XDaisyVariants.GetTokenColor("--color-secondary", 0xFFD97706)
	Dim cAccent As Int = B4XDaisyVariants.GetTokenColor("--color-accent", 0xFFE07A5F)
	Dim cInk As Int = B4XDaisyVariants.GetTokenColor("--color-base-content", 0xFF1F2933)
	Dim cMuted As Int = B4XDaisyVariants.GetTokenColor("--color-neutral", 0xFF52606D)
	Dim cHairline As Int = B4XDaisyVariants.GetTokenColor("--color-base-300", 0xFFE6DFD3)

	Root.Color = cCanvas

	Dim navH As Int = 56dip
	Dim dockH As Int = 74dip

	Dim navbar As B4XDaisyNavbar
	navbar.Initialize(Me, "navbar")
	navbar.Shadow = "none"
	navbar.Variant = "base-100"
	navbar.AddToParent(Root, 0, 0, Root.Width, navH)
	navbar.AddTitleToStart("MeadowMind")
	Dim btnStreak As B4XDaisyButton = navbar.AddButtonToEnd("streak", "7d Streak", "success", 92dip, 32dip, False)
	btnStreak.Style = "soft"

	Dim dock As B4XDaisyDock
	dock.Initialize(Me, "dock")
	dock.Shadow = "none"
	dock.AddToParent(Root, 0, Root.Height - dockH, Root.Width, dockH)
	dock.AddItem("journal", "Journal", "dock-home.svg")
	dock.AddItem("trends", "Trends", "calendar-solid.svg")
	dock.AddItem("goals", "Goals", "heart-solid.svg")
	dock.ActiveIndex = 0

	pageScroll.Initialize(Me, "pageScroll")
	pageScroll.PagePadding = 16
	pageScroll.YGap = 14
	pageScroll.AutoFitHeight = True
	pageScroll.BackgroundColor = cCanvas
	pageScroll.AddToParent(Root, 0, navH, Root.Width, Root.Height - navH - dockH)

	Dim pnlHost As B4XView = pageScroll.Panel
	Dim usableW As Int = pageScroll.UsableWidth
	Dim y As Int = 8dip

	Dim lblTitle As B4XDaisyText
	lblTitle.Initialize(Me, "")
	lblTitle.Text = "Morning Reflection"
	lblTitle.TextSize = 22
	lblTitle.FontBold = True
	lblTitle.Variant = "base-content"
	lblTitle.AddToParent(pnlHost, 16dip, y, usableW, 36dip)
	y = y + 36dip

	Dim lblSub As B4XDaisyText
	lblSub.Initialize(Me, "")
	lblSub.Text = "Sleep quality up +8% this week (sample wellness log)"
	lblSub.TextSize = 13
	lblSub.Variant = "neutral"
	lblSub.AddToParent(pnlHost, 16dip, y, usableW, 22dip)
	y = y + 30dip

	Dim stats As B4XDaisyStat
	stats.Initialize(Me, "stats")
	stats.Orientation = "horizontal"
	stats.Shadow = "none"
	stats.Rounded = "rounded-xl"
	stats.BorderWidth = "1"
	stats.AddToParent(pnlHost, 16dip, y, usableW, 114dip)
	Dim st1 As B4XDaisyStatItem = stats.AddItem2("st1", "Sleep Avg", "7h 48m", "+24m vs goal")
	st1.ValueColor = "primary"
	stats.AddItem(st1)
	Dim st2 As B4XDaisyStatItem = stats.AddItem2("st2", "Resting HR", "56 bpm", "Calm baseline")
	st2.ValueColor = "accent"
	stats.AddItem(st2)
	stats.Refresh
	y = y + 114dip + 14dip

	' Card 1: Hero Radial Recovery Rings (custom botanical palette, no Nightfall)
	Dim cardHero As B4XDaisyCard
	cardHero.Initialize(Me, "cardHero")
	cardHero.AddToParent(pnlHost, 16dip, y, usableW, 0)
	cardHero.Title = "Recovery & Sleep Balance"
	cardHero.Style = "border"
	cardHero.Shadow = "none"
	cardHero.Rounded = "rounded-2xl"
	cardHero.HideActions
	cardHero.HideImage

	Dim heroHost As B4XView = cardHero.getBodyContainer
	radialChart.Initialize("radialChart")
	heroHost.AddView(radialChart, 0, 0, heroHost.Width, 250dip)

	radialChart.BeginUpdate
	radialChart.ChartType = radialChart.CHART_RADIAL
	radialChart.Palette = Array As Int(cPrimary, cAccent, cSecondary)
	radialChart.Subtitle = "Last night vs 100% readiness target"
	radialChart.ShowSubtitle = True
	radialChart.SubtitleColor = cMuted
	radialChart.HeaderPaddingHorizontal = 0
	radialChart.RingWidth = 13
	radialChart.RingGap = 6
	radialChart.RingGradient = True
	radialChart.CenterText = "84%"
	radialChart.CenterSubtext = "Recovery"
	radialChart.SelectionShift = 0
	radialChart.MinOffset = 0
	radialChart.LegendDrawInside = True
	radialChart.ExtraBottomOffset = 6
	radialChart.LegendTextColor = cInk
	radialChart.AllowZoom = False
	radialChart.DragEnabled = False
	radialChart.DisableScroll

	Dim dsDeep As Int = radialChart.AddDataSet("Deep", 0)
	radialChart.AddValues(dsDeep, Array As Double(86))
	Dim dsRem As Int = radialChart.AddDataSet("REM", 0)
	radialChart.AddValues(dsRem, Array As Double(78))
	Dim dsCalm As Int = radialChart.AddDataSet("Calm", 0)
	radialChart.AddValues(dsCalm, Array As Double(90))
	radialChart.AddLabels(Array As String("Deep", "REM", "Calm"))
	radialChart.EndUpdate

	cardHero.Base_Resize(cardHero.GetActualWidth, cardHero.GetActualHeight)
	y = y + cardHero.GetActualHeight + 14dip

	' Card 2: 7-Day Sleep Duration Columns with focal highlight + 8h goal line
	Dim cardBars As B4XDaisyCard
	cardBars.Initialize(Me, "cardBars")
	cardBars.AddToParent(pnlHost, 16dip, y, usableW, 0)
	cardBars.Title = "7-Day Sleep Duration"
	cardBars.Style = "border"
	cardBars.Shadow = "none"
	cardBars.Rounded = "rounded-2xl"
	cardBars.HideActions
	cardBars.HideImage

	Dim barHost As B4XView = cardBars.getBodyContainer
	barChart.Initialize("barChart")
	barHost.AddView(barChart, 0, 0, barHost.Width, 225dip)

	barChart.BeginUpdate
	barChart.ChartType = barChart.CHART_COLUMN
	barChart.Palette = Array As Int(cPrimary)
	barChart.Subtitle = "Hours per night (peak Thu 8.4h)"
	barChart.ShowSubtitle = True
	barChart.SubtitleColor = cMuted
	barChart.HeaderPaddingHorizontal = 0
	barChart.XAxisPosition = barChart.XAXIS_BOTTOM
	barChart.DrawAxisLine = False
	barChart.DrawXGrid = False
	barChart.GridColor = cHairline
	barChart.AxisMinimum = 0
	barChart.AxisMaximum = 10
	barChart.Decimals = 1
	barChart.BarCornerStyle = barChart.BAR_CORNER_TIP
	barChart.BorderRadius = 10
	barChart.FitBars = True
	barChart.ValueFontSize = 10
	barChart.ValueTextColor = cInk
	barChart.LegendEnabled = barChart.LEGEND_HIDE
	barChart.AddLimitLinePosition("Goal 8h", 8.0, cSecondary, 1.5, True, barChart.LIMIT_LINE_POS_LEFT_TOP)
	barChart.AllowZoom = False
	barChart.DragEnabled = False
	barChart.DisableScroll

	Dim dsSleep As Int = barChart.AddDataSet("Sleep", 0)
	barChart.AddLabels(Array As String("Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"))
	barChart.AddValues(dsSleep, Array As Double(7.2, 7.6, 7.4, 8.4, 7.8, 8.1, 8.1))
	Dim softSage As Int = 0xFFA3C9B8
	barChart.SetDataSetColors(dsSleep, Array As Int(softSage, softSage, softSage, cPrimary, softSage, softSage, softSage))
	barChart.EndUpdate

	cardBars.Base_Resize(cardBars.GetActualWidth, cardBars.GetActualHeight)
	y = y + cardBars.GetActualHeight + 16dip

	pageScroll.AutoFit
End Sub

Private Sub RegisterMeadowTheme
	Dim m As Map
	m.Initialize
	m.Put("--color-base-100", 0xFFFAF7F2)
	m.Put("--color-base-200", 0xFFFFFFFF)
	m.Put("--color-base-300", 0xFFE6DFD3)
	m.Put("--color-base-content", 0xFF1F2933)
	m.Put("--color-primary", 0xFF2D6A4F)
	m.Put("--color-primary-content", 0xFFFFFFFF)
	m.Put("--color-secondary", 0xFFD97706)
	m.Put("--color-secondary-content", 0xFFFFFFFF)
	m.Put("--color-accent", 0xFFE07A5F)
	m.Put("--color-accent-content", 0xFFFFFFFF)
	m.Put("--color-neutral", 0xFF52606D)
	m.Put("--color-neutral-content", 0xFFFAF7F2)
	m.Put("--color-info", 0xFF3B82F6)
	m.Put("--color-info-content", 0xFFFFFFFF)
	m.Put("--color-success", 0xFF2D6A4F)
	m.Put("--color-success-content", 0xFFFFFFFF)
	m.Put("--color-warning", 0xFFD97706)
	m.Put("--color-warning-content", 0xFFFFFFFF)
	m.Put("--color-error", 0xFFDC2626)
	m.Put("--color-error-content", 0xFFFFFFFF)
	m.Put("--radius-box", "1rem")
	m.Put("--border", "1px")
	B4XDaisyVariants.RegisterTheme("meadow", m)
End Sub
