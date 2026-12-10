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
	Private latencyChart As SithasoMPACharts
	Private budgetChart As SithasoMPACharts
End Sub

Public Sub Initialize
End Sub

Private Sub B4XPage_Created(Root1 As B4XView)
	Root = Root1
	Root.RemoveAllViews

	RegisterObsidianTheme
	B4XDaisyVariants.SetActiveTheme("obsidian")

	Dim cCanvas As Int = B4XDaisyVariants.GetTokenColor("--color-base-100", 0xFF0B1120)
	Dim cCard As Int = B4XDaisyVariants.GetTokenColor("--color-base-200", 0xFF131D33)
	Dim cPrimary As Int = B4XDaisyVariants.GetTokenColor("--color-primary", 0xFF06B6D4)
	Dim cAccent As Int = B4XDaisyVariants.GetTokenColor("--color-accent", 0xFF8B5CF6)
	Dim cError As Int = B4XDaisyVariants.GetTokenColor("--color-error", 0xFFF43F5E)
	Dim cInk As Int = B4XDaisyVariants.GetTokenColor("--color-base-content", 0xFFE2E8F0)
	Dim cMuted As Int = B4XDaisyVariants.GetTokenColor("--color-neutral", 0xFF94A3B8)
	Dim cGrid As Int = 0x2894A3B8

	Root.Color = cCanvas

	Dim navH As Int = 56dip
	Dim dockH As Int = 74dip

	Dim navbar As B4XDaisyNavbar
	navbar.Initialize(Me, "navbar")
	navbar.Shadow = "sm"
	navbar.Variant = "base-200"
	navbar.AddToParent(Root, 0, 0, Root.Width, navH)
	navbar.AddTitleToStart("ObsidianGrid")
	navbar.AddButtonToEnd("alertBtn", "1 Alert", "error", 84dip, 32dip, False)

	Dim dock As B4XDaisyDock
	dock.Initialize(Me, "dock")
	dock.Shadow = "sm"
	dock.AddToParent(Root, 0, Root.Height - dockH, Root.Width, dockH)
	dock.AddItem("telemetry", "Telemetry", "stat_bolt.svg")
	dock.AddItem("nodes", "Nodes", "table-cells-solid.svg")
	dock.AddItem("alerts", "Alerts", "triangle-exclamation-solid.svg")
	dock.AddItem("settings", "Config", "dock-settings.svg")
	dock.ActiveIndex = 0

	pageScroll.Initialize(Me, "pageScroll")
	pageScroll.PagePadding = 12
	pageScroll.YGap = 10
	pageScroll.AutoFitHeight = True
	pageScroll.BackgroundColor = cCanvas
	pageScroll.AddToParent(Root, 0, navH, Root.Width, Root.Height - navH - dockH)

	Dim pnlHost As B4XView = pageScroll.Panel
	Dim usableW As Int = pageScroll.UsableWidth
	Dim y As Int = 6dip

	Dim lblTitle As B4XDaisyText
	lblTitle.Initialize(Me, "")
	lblTitle.Text = "CLUSTER TELEMETRY · US-EAST"
	lblTitle.TextSize = 14
	lblTitle.FontBold = True
	lblTitle.Variant = "primary"
	lblTitle.AddToParent(pnlHost, 12dip, y, usableW, 22dip)
	y = y + 22dip

	Dim lblSub As B4XDaisyText
	lblSub.Initialize(Me, "")
	lblSub.Text = "Latency spike detected on edge-03 (sample telemetry)"
	lblSub.TextSize = 12
	lblSub.Variant = "neutral"
	lblSub.AddToParent(pnlHost, 12dip, y, usableW, 20dip)
	y = y + 26dip

	Dim stats As B4XDaisyStat
	stats.Initialize(Me, "stats")
	stats.Orientation = "horizontal"
	stats.Shadow = "md"
	stats.Rounded = "rounded-xl"
	stats.BorderWidth = "1"
	stats.AddToParent(pnlHost, 12dip, y, usableW, 114dip)
	Dim st1 As B4XDaisyStatItem = stats.AddItem2("st1", "Uptime (24h)", "99.94%", "0 cluster drops")
	st1.ValueColor = "success"
	stats.AddItem(st1)
	Dim st2 As B4XDaisyStatItem = stats.AddItem2("st2", "Edge P95", "84ms", "SLA 120ms · 2 alerts")
	st2.ValueColor = "info"
	stats.AddItem(st2)
	stats.Refresh
	y = y + 114dip + 12dip

	' Card 1: Linear Multi-Series Telemetry with SLA Limit Line (custom dark tokens, no Nightfall)
	Dim cardLatency As B4XDaisyCard
	cardLatency.Initialize(Me, "cardLatency")
	cardLatency.AddToParent(pnlHost, 12dip, y, usableW, 0)
	cardLatency.Title = "P95 Latency vs SLA"
	cardLatency.BackgroundColor = cCard
	cardLatency.Style = "border"
	cardLatency.Shadow = "md"
	cardLatency.Rounded = "rounded-xl"
	cardLatency.HideActions
	cardLatency.HideImage

	Dim latHost As B4XView = cardLatency.getBodyContainer
	latencyChart.Initialize("latencyChart")
	latHost.AddView(latencyChart, 0, 0, latHost.Width, 235dip)

	latencyChart.BeginUpdate
	latencyChart.Palette = Array As Int(cPrimary, cAccent)
	latencyChart.BackgroundColor = cCard
	latencyChart.Subtitle = "10:00–10:25 UTC · Dashed red = 120ms SLA"
	latencyChart.ShowSubtitle = True
	latencyChart.SubtitleColor = cMuted
	latencyChart.HeaderPaddingHorizontal = 0
	latencyChart.XAxisPosition = latencyChart.XAXIS_BOTTOM
	latencyChart.DrawAxisLine = False
	latencyChart.DrawXGrid = False
	latencyChart.GridColor = cGrid
	latencyChart.DrawValues = False
	latencyChart.AxisMinimum = 0
	latencyChart.AxisMaximum = 160
	latencyChart.AxisSuffix = "ms"
	latencyChart.LineWidth = 2.5
	latencyChart.FillGradient = True
	latencyChart.PillMarkerEnabled = True
	latencyChart.AvoidFirstLastClipping = True
	latencyChart.LegendTextColor = cInk
	latencyChart.AddLimitLinePosition("", 120, cError, 1.5, True, latencyChart.LIMIT_LINE_POS_LEFT_TOP)
	latencyChart.AllowZoom = False
	latencyChart.DragEnabled = False
	latencyChart.DisableScroll

	Dim dsEdge As Int = latencyChart.AddDataSet("Edge P95", 0)
	latencyChart.SetDataSetFillVisible(dsEdge, True)
	latencyChart.AddValues(dsEdge, Array As Double(62, 74, 68, 134, 96, 84))
	Dim dsCore As Int = latencyChart.AddDataSet("Core P95", 0)
	latencyChart.AddValues(dsCore, Array As Double(44, 48, 46, 58, 52, 49))
	latencyChart.AddLabels(Array As String("10:00", "10:05", "10:10", "10:15", "10:20", "10:25"))
	latencyChart.EndUpdate

	cardLatency.Base_Resize(cardLatency.GetActualWidth, cardLatency.GetActualHeight)
	y = y + cardLatency.GetActualHeight + 12dip

	' Card 2: Horizontal Ranked Error Budget Bars
	Dim cardBudget As B4XDaisyCard
	cardBudget.Initialize(Me, "cardBudget")
	cardBudget.AddToParent(pnlHost, 12dip, y, usableW, 0)
	cardBudget.Title = "Error Budget Burn by Node"
	cardBudget.BackgroundColor = cCard
	cardBudget.Style = "border"
	cardBudget.Shadow = "md"
	cardBudget.Rounded = "rounded-xl"
	cardBudget.HideActions
	cardBudget.HideImage

	Dim budHost As B4XView = cardBudget.getBodyContainer
	budgetChart.Initialize("budgetChart")
	budHost.AddView(budgetChart, 0, 0, budHost.Width, 210dip)

	budgetChart.BeginUpdate
	budgetChart.ChartType = budgetChart.CHART_BAR
	budgetChart.Palette = Array As Int(cPrimary)
	budgetChart.BackgroundColor = cCard
	budgetChart.Subtitle = "Percent of monthly budget consumed"
	budgetChart.ShowSubtitle = True
	budgetChart.SubtitleColor = cMuted
	budgetChart.HeaderPaddingHorizontal = 0
	budgetChart.XAxisPosition = budgetChart.XAXIS_BOTTOM
	budgetChart.DrawAxisLine = False
	budgetChart.DrawXGrid = False
	budgetChart.GridColor = cGrid
	budgetChart.AxisMinimum = 0
	budgetChart.AxisMaximum = 100
	budgetChart.AxisSuffix = "%"
	budgetChart.BarCornerStyle = budgetChart.BAR_CORNER_TIP
	budgetChart.BorderRadius = 6
	budgetChart.FitBars = True
	budgetChart.ValueTextColor = cInk
	budgetChart.ValueFontSize = 10
	budgetChart.LegendEnabled = budgetChart.LEGEND_HIDE
	budgetChart.AllowZoom = False
	budgetChart.DragEnabled = False
	budgetChart.DisableScroll

	Dim dsBurn As Int = budgetChart.AddDataSet("Burn", 0)
	budgetChart.AddLabels(Array As String("cache-01", "auth-01", "api-02", "edge-03"))
	budgetChart.AddValues(dsBurn, Array As Double(12, 24, 42, 78))
	budgetChart.SetDataSetColors(dsBurn, Array As Int(cPrimary, cPrimary, cPrimary, cError))
	budgetChart.EndUpdate

	cardBudget.Base_Resize(cardBudget.GetActualWidth, cardBudget.GetActualHeight)
	y = y + cardBudget.GetActualHeight + 12dip

	Dim btnAck As B4XDaisyButton
	btnAck.Initialize(Me, "btnAck")
	btnAck.Text = "Acknowledge Edge-03 Alert"
	btnAck.Variant = "warning"
	btnAck.Size = "md"
	btnAck.AddToParent(pnlHost, 12dip, y, cardBudget.GetActualWidth, 48dip)
	y = y + 48dip + 16dip

	pageScroll.AutoFit
End Sub

Private Sub RegisterObsidianTheme
	Dim m As Map
	m.Initialize
	m.Put("--color-base-100", 0xFF0B1120)
	m.Put("--color-base-200", 0xFF131D33)
	m.Put("--color-base-300", 0xFF233252)
	m.Put("--color-base-content", 0xFFE2E8F0)
	m.Put("--color-primary", 0xFF06B6D4)
	m.Put("--color-primary-content", 0xFF042F2E)
	m.Put("--color-secondary", 0xFFF59E0B)
	m.Put("--color-secondary-content", 0xFF1F2937)
	m.Put("--color-accent", 0xFF8B5CF6)
	m.Put("--color-accent-content", 0xFFFFFFFF)
	m.Put("--color-neutral", 0xFF94A3B8)
	m.Put("--color-neutral-content", 0xFF0B1120)
	m.Put("--color-info", 0xFF38BDF8)
	m.Put("--color-info-content", 0xFF0B1120)
	m.Put("--color-success", 0xFF10B981)
	m.Put("--color-success-content", 0xFF022C22)
	m.Put("--color-warning", 0xFFF59E0B)
	m.Put("--color-warning-content", 0xFF1F2937)
	m.Put("--color-error", 0xFFF43F5E)
	m.Put("--color-error-content", 0xFFFFFFFF)
	m.Put("--radius-box", "0.75rem")
	m.Put("--border", "1px")
	B4XDaisyVariants.RegisterTheme("obsidian", m)
End Sub
