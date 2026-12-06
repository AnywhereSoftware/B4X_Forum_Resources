B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: ShowValues, DisplayName: Numbers in the cells, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Animated, DisplayName: Animated, FieldType: Boolean, DefaultValue: True
#DesignerProperty: Key: Title, DisplayName: Title (for screen readers), FieldType: String, DefaultValue: Heatmap
#Event: CellSelected (Row As Int, Column As Int)

'ModernUI heatmap: a grid of cells (rows by columns) whose color goes from soft to strong with the value, for
'activity by day and hour, correlations or a calendar of effort. The cells appear one after the other on a
'diagonal when the chart scrolls into view, and move to new values with SetData. Tap a cell for its value. A screen
'reader gets one stop per cell ("Mon, 9h, 12") when the grid has up to 120 cells, and a summary always.
'  heat.SetData(Array As String("Mon", "Tue"), Array As String("9h", "10h", "11h"), Rows)   'Rows: a List of Double()
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEvent As String
	Private picture, proxies, hit, tip As B4XView
	Private pictureJo As JavaObject
	Private cv As MUCanvas
	Private enterClock, morphClock As MUTween
	Private visibility As MUVisibility
	Private rowNames, colNames As List
	Private source(,), target(,) As Double
	Private mRows, mCols As Int
	Private mShowValues, mAnimated, mDisposed, mRefreshQueued, mSetColors As Boolean
	Private mTitle As String = "Heatmap"
	Private mLow, mHigh As Int
	Private mFormat As String
	Private mSelRow As Int = -1
	Private mSelCol As Int = -1
	Private mEnter As Float = 1
	Private mMorph As Float = 1
	Private surfaceW, surfaceH As Int
	Private gridL, gridT, cellW, cellH, gap As Float
	Private colText, colMuted, colCard As Int
	Private touchX, touchY As Float
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
	rowNames.Initialize
	colNames.Initialize
	enterClock.Initialize(Me, "enter")
	morphClock.Initialize(Me, "morph")
	visibility.Initialize(Me, "visible")
End Sub

Public Sub AddToParent (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim b As B4XView = xui.CreatePanel("")
	Parent.AddView(b, Left, Top, Width, Height)
	Dim props As Map
	props.Initialize
	DesignerCreateView(b, Null, props)
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	mShowValues = Props.GetDefault("ShowValues", False)
	mAnimated = Props.GetDefault("Animated", True)
	mTitle = Props.GetDefault("Title", mTitle)
	mBase.Color = xui.Color_Transparent
	Dim iv As ImageView
	iv.Initialize("")
	picture = iv
	pictureJo = iv
	mBase.AddView(picture, 0, 0, 1dip, 1dip)
	proxies = xui.CreatePanel("")
	proxies.Color = xui.Color_Transparent
	mBase.AddView(proxies, 0, 0, 1dip, 1dip)
	hit = xui.CreatePanel("hit")
	hit.Color = xui.Color_Transparent
	mBase.AddView(hit, 0, 0, 1dip, 1dip)
	MUNative.SetDecorative(hit)
	MUNative.SetClipChildren(mBase, False)
	Dim empty(1, 1) As Double
	source = empty
	target = empty
	RefreshColors
	If mBase.Width > 0 Then RequestRefresh
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	RequestRefresh
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	RefreshColors
	Rebuild
End Sub

Private Sub RefreshColors
	colText = MUTheme.GetColor(MUTheme.FOREGROUND)
	colMuted = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	colCard = MUTheme.GetColor(MUTheme.CARD)
End Sub

'-------------------------------------------------------------------------------------------------
' Data and properties
'-------------------------------------------------------------------------------------------------

'The grid: a name for each row, a name for each column and the values as a List with one Double() per row (each with
'one number per column).
Public Sub SetData (Rows() As String, Columns() As String, Values As List)
	Dim r As Int = Rows.Length
	Dim c As Int = Columns.Length
	Dim grid(Max(1, r), Max(1, c)) As Double
	For i = 0 To Min(r, Values.Size) - 1
		Dim line() As Double = Values.Get(i)
		For j = 0 To Min(c, line.Length) - 1
			grid(i, j) = line(j)
		Next
	Next
	Dim sameShape As Boolean = (r = mRows And c = mCols And cv.IsInitialized)
	If sameShape Then source = Displayed Else source = grid
	rowNames.Clear
	colNames.Clear
	For Each n As String In Rows
		rowNames.Add(n)
	Next
	For Each n2 As String In Columns
		colNames.Add(n2)
	Next
	mRows = r
	mCols = c
	target = grid
	mSelRow = -1
	mSelCol = -1
	If sameShape Then
		mMorph = 0
		morphClock.Start(IIf(mAnimated, MUNative.Duration(600), 0), 0)
	Else
		source = grid
		mMorph = 1
	End If
	RequestRefresh
End Sub

Private Sub Displayed As Double(,)
	Dim v(Max(1, mRows), Max(1, mCols)) As Double
	For i = 0 To mRows - 1
		For j = 0 To mCols - 1
			Dim a As Double = target(i, j)
			a = source(i, j)
			v(i, j) = a + (target(i, j) - a) * mMorph
		Next
	Next
	Return v
End Sub

'Colors of the lowest and the highest value (the cells in between blend them). Default: the card color and the first
'chart color of the theme.
Public Sub SetColors (LowColor As Int, HighColor As Int)
	mSetColors = True
	mLow = LowColor
	mHigh = HighColor
	Render
End Sub

Public Sub ResetColors
	mSetColors = False
	Render
End Sub

'Numbers inside the cells (when they fit).
Public Sub setShowValues (Value As Boolean)
	mShowValues = Value
	Render
End Sub

Public Sub getShowValues As Boolean
	Return mShowValues
End Sub

Public Sub setAnimated (Value As Boolean)
	mAnimated = Value
End Sub

Public Sub getAnimated As Boolean
	Return mAnimated
End Sub

Public Sub setTitle (Value As String)
	mTitle = Value
	RequestRefresh
End Sub

Public Sub getTitle As String
	Return mTitle
End Sub

'Number format of the values in the cells and in the tooltip (see MUChart.YFormat).
Public Sub setValueFormat (Value As String)
	mFormat = Value
	RequestRefresh
End Sub

Public Sub getValueFormat As String
	Return mFormat
End Sub

Public Sub getRowCount As Int
	Return mRows
End Sub

Public Sub getColumnCount As Int
	Return mCols
End Sub

Public Sub ValueAt (Row As Int, Column As Int) As Double
	If Row < 0 Or Row >= mRows Or Column < 0 Or Column >= mCols Then Return 0
	Return target(Row, Column)
End Sub

'Selects a cell: it is outlined and its value is shown.
Public Sub SelectCell (Row As Int, Column As Int)
	SelectInternal(Row, Column, True)
End Sub

Public Sub ClearSelection
	SelectInternal(-1, -1, False)
End Sub

Public Sub getSelectedRow As Int
	Return mSelRow
End Sub

Public Sub getSelectedColumn As Int
	Return mSelCol
End Sub

Private Sub SelectInternal (Row As Int, Column As Int, Raise As Boolean)
	If Row < 0 Or Row >= mRows Or Column < 0 Or Column >= mCols Then
		Row = -1
		Column = -1
	End If
	mSelRow = Row
	mSelCol = Column
	UpdateTip
	Render
	If Row >= 0 And Raise Then
		MUNative.Announce(mBase, CellText(Row, Column))
		If MUNative.HasSub(mCallback, mEvent & "_CellSelected", 2) Then CallSub3(mCallback, mEvent & "_CellSelected", Row, Column)
	End If
End Sub

Public Sub Replay
	PlayEntrance
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	visibility.StopWatching
	enterClock.Cancel
	morphClock.Cancel
	If cv.IsInitialized Then cv.Release
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub

'-------------------------------------------------------------------------------------------------
' Layout
'-------------------------------------------------------------------------------------------------

Private Sub RequestRefresh
	If mRefreshQueued Or mDisposed Then Return
	mRefreshQueued = True
	Sleep(1)
	mRefreshQueued = False
	If mDisposed Or mBase.IsInitialized = False Then Return
	Dim first As Boolean = (cv.IsInitialized = False)
	Rebuild
	If first And mRows > 0 Then PlayEntrance
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim w As Int = mBase.Width
	Dim h As Int = mBase.Height
	If w < 40 Or h < 40 Then Return
	If cv.IsInitialized = False Or w <> surfaceW Or h <> surfaceH Then
		If cv.IsInitialized Then cv.Release
		cv.Initialize(w, h)
		surfaceW = w
		surfaceH = h
		picture.SetLayoutAnimated(0, 0, 0, w, h)
		picture.SetBitmap(cv.Bitmap)
	End If
	Dim fontPx As Float = MUChartKit.Sp(12)
	Dim rowLabelW As Float = 0
	For Each n As String In rowNames
		rowLabelW = Max(rowLabelW, cv.TextWidth(n, fontPx, 400))
	Next
	gap = MUChartKit.Dp(3)
	gridL = IIf(rowLabelW > 0, rowLabelW + MUChartKit.Dp(10), 0)
	gridT = MUChartKit.Dp(2)
	Dim labelsH As Float = MUChartKit.Dp(24)
	If mCols = 0 Or mRows = 0 Then
		MUNative.SetContentDescription(picture, Summary)
		Render
		Return
	End If
	cellW = (surfaceW - gridL - gap * (mCols - 1)) / mCols
	cellH = (surfaceH - labelsH - gridT - gap * (mRows - 1)) / mRows
	hit.SetLayoutAnimated(0, gridL, gridT, surfaceW - gridL, surfaceH - labelsH - gridT)
	MUNative.SetContentDescription(picture, Summary)
	BuildProxies
	UpdateTip
	Render
End Sub

Private Sub FormatCell (Value As Double) As String
	Return MUChartKit.FormatValue(Value, mFormat, False)
End Sub

Private Sub CellText (Row As Int, Column As Int) As String
	Return rowNames.Get(Row) & ", " & colNames.Get(Column) & ", " & FormatCell(target(Row, Column))
End Sub

Private Sub Summary As String
	If mRows = 0 Or mCols = 0 Then Return mTitle & ". No data."
	Dim lo As Double = target(0, 0)
	Dim hi As Double = target(0, 0)
	Dim loR, loC, hiR, hiC As Int
	For i = 0 To mRows - 1
		For j = 0 To mCols - 1
			If target(i, j) < lo Then
				lo = target(i, j)
				loR = i
				loC = j
			End If
			If target(i, j) > hi Then
				hi = target(i, j)
				hiR = i
				hiC = j
			End If
		Next
	Next
	Return mTitle & ". " & mRows & " rows by " & mCols & " columns. Highest " & FormatCell(hi) & " at " & rowNames.Get(hiR) & ", " & colNames.Get(hiC) & ". Lowest " & FormatCell(lo) & " at " & rowNames.Get(loR) & ", " & colNames.Get(loC) & ". Touch a cell to read it."
End Sub

Private Sub BuildProxies
	proxies.RemoveAllViews
	proxies.SetLayoutAnimated(0, 0, 0, surfaceW, surfaceH)
	If mRows * mCols > 120 Then Return
	For i = 0 To mRows - 1
		For j = 0 To mCols - 1
			Dim p As B4XView = xui.CreatePanel("proxy")
			p.Color = xui.Color_Transparent
			p.Tag = i * 1000 + j
			proxies.AddView(p, gridL + j * (cellW + gap), gridT + i * (cellH + gap), cellW, cellH)
			MUNative.SetContentDescription(p, CellText(i, j))
			MUNative.SetClickable(p, True)
		Next
	Next
End Sub

Private Sub proxy_Click
	Dim p As B4XView = Sender
	Dim code As Int = p.Tag
	SelectInternal(Floor(code / 1000), code Mod 1000, True)
End Sub
#if B4J
Private Sub proxy_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then proxy_Click
End Sub
#end if

'-------------------------------------------------------------------------------------------------
' Animation
'-------------------------------------------------------------------------------------------------

Private Sub PlayEntrance
	If mDisposed Or mRows = 0 Then Return
	visibility.StopWatching
	If mAnimated = False Or MUNative.IsReducedMotion Then
		mEnter = 1
		Render
		Return
	End If
	enterClock.Cancel
	mEnter = 0
	Render
	visibility.Watch(mBase)
End Sub

Private Sub visible_Seen
	If mDisposed Then Return
	enterClock.Start(MUNative.Duration(1100), 0)
End Sub

Private Sub enter_Frame (Fraction As Float)
	mEnter = Fraction
	Render
End Sub

Private Sub morph_Frame (Fraction As Float)
	mMorph = MUChartKit.Ease(Fraction)
	If Fraction >= 1 Then
		mMorph = 1
		source = target
		MUNative.SetContentDescription(picture, Summary)
		BuildProxies
	End If
	Render
End Sub

'-------------------------------------------------------------------------------------------------
' Drawing
'-------------------------------------------------------------------------------------------------

Private Sub Render
	If mDisposed Or cv.IsInitialized = False Or cv.IsReady = False Then Return
	cv.Clear
	If mRows = 0 Or mCols = 0 Then
		cv.DrawText("No data", surfaceW / 2, surfaceH / 2, MUChartKit.Sp(14), 400, "center", colMuted)
		cv.Present(picture)
		Return
	End If
	Dim v(,) As Double = Displayed
	Dim lo As Double = v(0, 0)
	Dim hi As Double = v(0, 0)
	For i = 0 To mRows - 1
		For j = 0 To mCols - 1
			lo = Min(lo, v(i, j))
			hi = Max(hi, v(i, j))
		Next
	Next
	If hi - lo < 0.0000001 Then hi = lo + 1
	Dim lowColor As Int = colCard
	Dim highColor As Int = MUTheme.ChartColor(0, 1)
	If mSetColors Then
		lowColor = mLow
		highColor = mHigh
	End If
	Dim fontPx As Float = MUChartKit.Sp(12)
	Dim radius As Float = MUChartKit.Dp(4)
	'Row and column names.
	For i = 0 To mRows - 1
		cv.DrawText(rowNames.Get(i), gridL - MUChartKit.Dp(10), gridT + i * (cellH + gap) + cellH / 2 + fontPx * 0.36, fontPx, 400, "right", colMuted)
	Next
	Dim every As Int = 1
	Dim widest As Float = 0
	For Each n As String In colNames
		widest = Max(widest, cv.TextWidth(n, fontPx, 400))
	Next
	every = Max(1, Ceil((widest + MUChartKit.Dp(6)) / (cellW + gap)))
	For j = 0 To mCols - 1
		If j Mod every = 0 Then cv.DrawText(colNames.Get(j), gridL + j * (cellW + gap) + cellW / 2, surfaceH - MUChartKit.Dp(6), fontPx, 400, "center", colMuted)
	Next
	'Cells, the selected one last so its outline is on top.
	For pass = 0 To 1
		For i = 0 To mRows - 1
			For j = 0 To mCols - 1
				Dim isSel As Boolean = (i = mSelRow And j = mSelCol)
				If (pass = 1) <> isSel Then Continue
				Dim e As Float = 1
				If mEnter < 1 Then e = MUChartKit.Ease(MUChartKit.Slice(mEnter, 0.5 * (i + j) / Max(1, mRows + mCols - 2), 0.5))
				If e <= 0.01 Then Continue
				Dim t As Float = (v(i, j) - lo) / (hi - lo)
				Dim fillColor As Int = MUTheme.Blend(highColor, lowColor, 0.1 + 0.9 * t)
				If mSetColors = False And t < 0.02 Then fillColor = MUTheme.Blend(MUTheme.GetColor(MUTheme.MUTED), colCard, 0.6)
				Dim x As Float = gridL + j * (cellW + gap)
				Dim y As Float = gridT + i * (cellH + gap)
				Dim inX As Float = cellW * (1 - e) / 2
				Dim inY As Float = cellH * (1 - e) / 2
				If isSel Then cv.RoundRect(x - MUChartKit.Dp(2), y - MUChartKit.Dp(2), x + cellW + MUChartKit.Dp(2), y + cellH + MUChartKit.Dp(2), radius + 2, radius + 2, radius + 2, radius + 2, colText)
				cv.RoundRect(x + inX, y + inY, x + cellW - inX, y + cellH - inY, radius, radius, radius, radius, MUTheme.WithAlpha(fillColor, e))
				If mShowValues And e >= 1 And cellW > MUChartKit.Dp(28) And cellH > MUChartKit.Dp(18) Then
					Dim ink As Int = 0xFFFFFFFF
					If MUTheme.Contrast(0xFF0A0A0A, fillColor) > MUTheme.Contrast(0xFFFFFFFF, fillColor) Then ink = 0xFF0A0A0A
					cv.DrawText(FormatCell(v(i, j)), x + cellW / 2, y + cellH / 2 + fontPx * 0.36, fontPx * 0.9, 500, "center", ink)
				End If
			Next
		Next
	Next
	cv.Present(picture)
End Sub

'-------------------------------------------------------------------------------------------------
' Touch and tooltip
'-------------------------------------------------------------------------------------------------

Private Sub hit_Touch (Action As Int, X As Float, Y As Float)
	Select Action
		Case 0
			touchX = X
			touchY = Y
		Case 1
			If Abs(X - touchX) < MUChartKit.Dp(10) And Abs(Y - touchY) < MUChartKit.Dp(10) Then
				Dim col As Int = Floor(X / (cellW + gap))
				Dim row As Int = Floor(Y / (cellH + gap))
				If row = mSelRow And col = mSelCol Then SelectInternal(-1, -1, False) Else SelectInternal(row, col, True)
			End If
	End Select
End Sub

Private Sub UpdateTip
	If tip.IsInitialized Then tip.RemoveViewFromParent
	If mSelRow < 0 Or cv.IsInitialized = False Then Return
	Dim valueText As String = FormatCell(target(mSelRow, mSelCol))
	Dim nameText As String = rowNames.Get(mSelRow) & ", " & colNames.Get(mSelCol)
	Dim sp12 As Float = MUChartKit.Sp(12)
	Dim w As Float = Max(cv.TextWidth(valueText, sp12, 500), cv.TextWidth(nameText, MUChartKit.Sp(11), 400)) + MUChartKit.Dp(20)
	Dim h As Int = 40dip
	tip = xui.CreatePanel("")
	tip.SetColorAndBorder(colText, 0, 0, MUTheme.ControlRadius)
	Dim vl As Label
	vl.Initialize("")
	Dim valueLbl As B4XView = vl
	valueLbl.Font = MUTheme.Font(13, 600)
	valueLbl.Text = valueText
	valueLbl.TextColor = colCard
	valueLbl.SetTextAlignment("CENTER", "CENTER")
	Dim nl As Label
	nl.Initialize("")
	Dim nameLbl As B4XView = nl
	nameLbl.Font = MUTheme.Font(11, 400)
	nameLbl.Text = nameText
	nameLbl.TextColor = MUTheme.Blend(colCard, colText, 0.7)
	nameLbl.SetTextAlignment("CENTER", "CENTER")
	mBase.AddView(tip, 0, 0, w, h)
	tip.AddView(valueLbl, 0, 3dip, w, 20dip)
	tip.AddView(nameLbl, 0, 20dip, w, 16dip)
	MUNative.SetDecorative(tip)
	MUNative.SetDecorative(valueLbl)
	MUNative.SetDecorative(nameLbl)
	Dim cx As Float = gridL + mSelCol * (cellW + gap) + cellW / 2
	Dim cy As Float = gridT + mSelRow * (cellH + gap)
	Dim left As Float = Max(0, Min(surfaceW - w, cx - w / 2))
	Dim top As Float = cy - h - MUChartKit.Dp(6)
	If top < 0 Then top = cy + cellH + MUChartKit.Dp(6)
	tip.SetLayoutAnimated(0, left, top, w, h)
End Sub
