B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: ViewMode, DisplayName: View mode, FieldType: String, DefaultValue: auto, List: auto|table|cards
#DesignerProperty: Key: Density, DisplayName: Density, FieldType: String, DefaultValue: comfortable, List: comfortable|compact
#DesignerProperty: Key: Selection, DisplayName: Selection, FieldType: String, DefaultValue: none, List: none|single|multiple
#DesignerProperty: Key: PageSize, DisplayName: Rows per page, FieldType: Int, DefaultValue: 10, MinRange: 1, MaxRange: 100
#DesignerProperty: Key: Toolbar, DisplayName: Toolbar (search, filters, options), FieldType: Boolean, DefaultValue: True
#Event: RowClick (Key As String, Row As Map)
#Event: SelectionChanged (Keys As List)
#Event: ActionClick (ActionId As String, Key As String)
#Event: CellEdited (Change As Map)
#Event: DataChanged (Total As Int, Filtered As Int)
#Event: ExportRequested (Csv As String)
#Event: Error (Message As String)

'ModernUI data table (ReUI "data table"): search, column filters, sorting from the headers, row selection,
'paging, inline editing, totals, row actions and CSV, over the ModernUI theme. On a wide screen it is a table
'with a fixed header and horizontal scroll; on a narrow one every record becomes a card (ViewMode "auto").
'
'It is the ModernTable engine (MUTableModel: records, validation, filters, stable sort) dressed with the
'ModernUI components, with the same names where it makes sense:
'  Table.Initialize(Me, "table")
'  Table.AddToParent(Parent, 0, 0, Width, Height)           'give it a height: the rows scroll inside it
'  Table.AddTextColumn("name", "Project", 0)
'  Table.AddStatusColumn("status", "Status", 0)
'  Table.AddCurrencyColumn("budget", "Budget", "$", 0)
'  Table.SetRows(Rows, "id")                                'a List of Maps and the name of the unique key
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private model As MUTableModel
	Private mDisposed, mBuilt As Boolean
	Private mViewMode As String = "auto"
	Private mDensity As String = "comfortable"
	Private mSelection As String = "none"
	Private mPageSize As Int = 10
	Private mPage As Int = 1
	Private mToolbar As Boolean = True
	Private mLoading As Boolean
	Private mDescription As String
	Public LastError As String
	Private actions As List
	Private texts As Map
	Private mOverlay As B4XView
	Private lastWidth, lastHeight As Int
	'Chrome
	Private toolbarPanel, chipBar, stage, footer As B4XView
	Private searchInput As MUInput
	Private clearSearch As B4XView
	Private filterButton, optionsButton, prevButton, nextButton As MUButton
	Private filterBadge As MUBadge
	Private rangeLabel As B4XView
	Private chipScroll As MUScrollBox
	Private searchToken As Int
	'Body
	Private hs As MUScrollBox
	Private vs As MUScrollBox
	Private rowViews, checkViews, stripViews, touchViews, hitViews As Map
	Private headerCheck As B4XView
	Private colWidths As List
	Private cardsActive As Boolean
	Private pageKeys As List
	Private skeletons As List
	Private sparks As List
	Private dateFormat As JavaObject
	'Overlays
	Private sheet As MUBottomSheet
	Private rowMenu As MUMenu
	Private menuKey As String
	Private openSelects As List
	Private relays As List
	Private columnChecks As Map
	Private disabledActions As Map
	Private filterControls As Map
	Private filterError As B4XView
	Private editKey, editColumn As String
	Private editInput As MUInput
	Private editSelect As MUSelect
	Private editCalendar As MUCalendar
	Private editDate As Long
	Private editError As B4XView
	Private cardScrim, cardPanel As B4XView
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	model.Initialize
	actions.Initialize
	rowViews.Initialize
	checkViews.Initialize
	stripViews.Initialize
	touchViews.Initialize
	hitViews.Initialize
	colWidths.Initialize
	pageKeys.Initialize
	skeletons.Initialize
	sparks.Initialize
	openSelects.Initialize
	relays.Initialize
	columnChecks.Initialize
	disabledActions.Initialize
	filterControls.Initialize
	sheet.Initialize(Me, "sheet")
	rowMenu.Initialize(Me, "rowmenu")
	InitTexts
End Sub

Private Sub InitTexts
	texts.Initialize
	texts.Put("search", "Search")
	texts.Put("filters", "Filters")
	texts.Put("options", "Options")
	texts.Put("apply", "Apply")
	texts.Put("clear", "Clear")
	texts.Put("cancel", "Cancel")
	texts.Put("save", "Save")
	texts.Put("edit", "Edit")
	texts.Put("total", "Total")
	texts.Put("of", "of")
	texts.Put("rows", "rows")
	texts.Put("selected", "selected")
	texts.Put("any", "Any")
	texts.Put("yes", "Yes")
	texts.Put("no", "No")
	texts.Put("contains", "Contains")
	texts.Put("min", "Min")
	texts.Put("max", "Max")
	texts.Put("from", "From (yyyy-mm-dd)")
	texts.Put("to", "To (yyyy-mm-dd)")
	texts.Put("trendTo", "to")
	texts.Put("noResults", "No results")
	texts.Put("noResultsText", "No record matches the search and the filters.")
	texts.Put("noData", "Nothing here yet")
	texts.Put("noDataText", "There are no records to show.")
	texts.Put("clearFilters", "Clear filters")
	texts.Put("view", "View")
	texts.Put("auto", "Auto")
	texts.Put("table", "Table")
	texts.Put("cards", "Cards")
	texts.Put("density", "Density")
	texts.Put("comfortable", "Comfortable")
	texts.Put("compact", "Compact")
	texts.Put("rowsPerPage", "Rows per page")
	texts.Put("columns", "Columns")
	texts.Put("export", "Export CSV")
	texts.Put("reset", "Reset view")
	texts.Put("previous", "Previous page")
	texts.Put("next", "Next page")
	texts.Put("sortedAscending", "sorted ascending")
	texts.Put("sortedDescending", "sorted descending")
	texts.Put("selectRow", "Select")
	texts.Put("selectAll", "Select all rows on this page")
	texts.Put("rowActions", "Actions for")
	texts.Put("removeFilter", "Remove filter")
	texts.Put("mustHaveColumn", "At least one column must stay visible.")
	texts.Put("invalidNumber", "Enter a number.")
	texts.Put("invalidDate", "Enter a date as yyyy-mm-dd.")
	texts.Put("chooseValue", "Choose a value.")
End Sub

Private Sub T (Key As String) As String
	Return texts.GetDefault(Key, Key)
End Sub

'Changes one of the texts of the table ("search", "filters", "noResults", "save"...) to translate it.
'The names are the keys of the English texts in InitTexts.
Public Sub SetText (Key As String, Value As String)
	texts.Put(Key, Value)
	If mBuilt Then RenderAll
End Sub

'-------------------------------------------------------------------------------------------------
' Creation
'-------------------------------------------------------------------------------------------------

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
	mViewMode = Props.GetDefault("ViewMode", mViewMode)
	mDensity = Props.GetDefault("Density", mDensity)
	mSelection = Props.GetDefault("Selection", mSelection)
	mPageSize = Max(1, Min(100, Props.GetDefault("PageSize", mPageSize)))
	mToolbar = Props.GetDefault("Toolbar", mToolbar)
	mBase.Color = xui.Color_Transparent
	MUNative.SetClipChildren(mBase, False)
	BuildChrome
	mBuilt = True
	lastWidth = 0
	Relayout
	RenderAll
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	If mBuilt = False Or mDisposed Then Return
	If Width = lastWidth And Height = lastHeight Then Return
	Relayout
	RenderAll
End Sub

Public Sub ApplyTheme
	If mBuilt = False Or mDisposed Then Return
	RenderAll
End Sub

'Closes what is open, stops the animations and releases the view. Call it when its page is destroyed.
Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	CloseOverlays
	StopSkeletons
	StopSparks
	If searchInput.IsInitialized Then searchInput.Dispose
	If filterButton.IsInitialized Then filterButton.Dispose
	If optionsButton.IsInitialized Then optionsButton.Dispose
	If prevButton.IsInitialized Then prevButton.Dispose
	If nextButton.IsInitialized Then nextButton.Dispose
	sheet.Dispose
	rowMenu.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub

'-------------------------------------------------------------------------------------------------
' Columns
'-------------------------------------------------------------------------------------------------

'Kinds: text, number, currency, date, status, progress, boolean and person (an avatar with the name).
'A Width of 0 uses the usual width of the kind. Returns False (see LastError) for an empty or repeated Id.
Public Sub AddColumn (Id As String, Title As String, Kind As String, Width As Int) As Boolean
	If Width <= 0 Then Width = DefaultWidth(Kind)
	If model.AddColumn(Id, Title, Kind, Width) = False Then Return Fail(model.LastError)
	Changed
	Return True
End Sub

Public Sub AddTextColumn (Id As String, Title As String, Width As Int) As Boolean
	Return AddColumn(Id, Title, "text", Width)
End Sub

Public Sub AddNumberColumn (Id As String, Title As String, Width As Int) As Boolean
	Return AddColumn(Id, Title, "number", Width)
End Sub

Public Sub AddCurrencyColumn (Id As String, Title As String, Symbol As String, Width As Int) As Boolean
	If AddColumn(Id, Title, "currency", Width) = False Then Return False
	Dim column As Map = model.GetColumn(Id)
	column.Put("symbol", Symbol)
	Changed
	Return True
End Sub

Public Sub AddDateColumn (Id As String, Title As String, Width As Int) As Boolean
	Return AddColumn(Id, Title, "date", Width)
End Sub

Public Sub AddStatusColumn (Id As String, Title As String, Width As Int) As Boolean
	Return AddColumn(Id, Title, "status", Width)
End Sub

Public Sub AddProgressColumn (Id As String, Title As String, Width As Int) As Boolean
	Return AddColumn(Id, Title, "progress", Width)
End Sub

Public Sub AddBooleanColumn (Id As String, Title As String, Width As Int) As Boolean
	Return AddColumn(Id, Title, "boolean", Width)
End Sub

Public Sub AddPersonColumn (Id As String, Title As String, Width As Int) As Boolean
	Return AddColumn(Id, Title, "person", Width)
End Sub

'A column whose cells are filled like a bar in proportion to the number: the value is a Double and the cell shows it
'over a soft bar, longest for the largest value of the column (win rate, share, score). It sorts, filters and
'aggregates like a number. SetDataBar sets the end of the scale, a suffix such as "%", the decimals and the tone.
Public Sub AddDataBarColumn (Id As String, Title As String, Width As Int) As Boolean
	Return AddColumn(Id, Title, "databar", Width)
End Sub

'Look of a data bar column: LowValue and HighValue are the ends of the scale (HighValue 0 or less uses the largest value shown),
'Suffix goes after the number ("%"), Decimals is how many digits follow the point, and Tone is the color of the bar:
'default (the brand color), success, info, warning or destructive.
Public Sub SetDataBar (ColumnId As String, LowValue As Double, HighValue As Double, Suffix As String, Decimals As Int, Tone As String) As Boolean
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	Dim column As Map = model.GetColumn(ColumnId)
	column.Put("barMin", LowValue)
	column.Put("barMax", HighValue)
	column.Put("barSuffix", Suffix)
	column.Put("barDecimals", Max(0, Min(4, Decimals)))
	column.Put("barTone", Tone)
	Changed
	Return True
End Sub

'A column of small charts. The value of a record is a List of numbers (or a text such as "12;18;14"): it is drawn as a
'sparkline that is green when the last number is at least the first and red when it is lower. The column sorts and
'filters by the last number, it is exported as the numbers joined by semicolons, and a screen reader reads the
'first and last number and the change. Kind is area, line or bar (see SetTrendStyle).
Public Sub AddTrendColumn (Id As String, Title As String, Width As Int) As Boolean
	Return AddColumn(Id, Title, "trend", Width)
End Sub

'How the charts of a trend column look: Kind is area (default), line or bar; Tone is auto (default: green up, red
'down) or one of the MUSparkline tones (default, success, destructive, info, warning, muted).
Public Sub SetTrendStyle (ColumnId As String, Kind As String, Tone As String) As Boolean
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	Dim column As Map = model.GetColumn(ColumnId)
	column.Put("sparkKind", Kind)
	column.Put("sparkTone", Tone)
	Changed
	Return True
End Sub

Private Sub DefaultWidth (Kind As String) As Int
	Select Kind
		Case "number"
			Return 110dip
		Case "currency"
			Return 130dip
		Case "date"
			Return 140dip
		Case "status"
			Return 140dip
		Case "progress"
			Return 160dip
		Case "databar"
			Return 170dip
		Case "boolean"
			Return 96dip
		Case "person"
			Return 200dip
		Case "trend"
			Return 140dip
	End Select
	Return 180dip
End Sub

'Marks a column as editable: tapping a cell opens an editor (booleans toggle at once). Required forbids empty values.
Public Sub SetEditable (ColumnId As String, Enabled As Boolean, Required As Boolean) As Boolean
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	Dim column As Map = model.GetColumn(ColumnId)
	If column.Get("kind") = "trend" And Enabled Then Return Fail("A trend column cannot be edited.")
	column.Put("editable", Enabled)
	column.Put("required", Required)
	Changed
	Return True
End Sub

Public Sub SetColumnVisible (ColumnId As String, Visible As Boolean) As Boolean
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	If Visible = False And VisibleColumns.Size = 1 Then
		Dim only As Map = VisibleColumns.Get(0)
		If only.Get("id") = ColumnId Then Return Fail(T("mustHaveColumn"))
	End If
	Dim column As Map = model.GetColumn(ColumnId)
	column.Put("visible", Visible)
	Changed
	Return True
End Sub

Public Sub SetColumnWidth (ColumnId As String, Width As Int) As Boolean
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	Dim column As Map = model.GetColumn(ColumnId)
	column.Put("width", Max(80dip, Width))
	Changed
	Return True
End Sub

'Moves a column to Index (0 is the first, hidden columns count).
Public Sub MoveColumn (ColumnId As String, Index As Int) As Boolean
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	Dim column As Map = model.GetColumn(ColumnId)
	model.Columns.RemoveAt(model.Columns.IndexOf(column))
	model.Columns.InsertAt(Max(0, Min(Index, model.Columns.Size)), column)
	Changed
	Return True
End Sub

'Adds the sum of the column (over every filtered record, not only the page) in a row under the table.
Public Sub ShowTotal (ColumnId As String, Enabled As Boolean) As Boolean
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	Dim column As Map = model.GetColumn(ColumnId)
	column.Put("total", Enabled)
	Changed
	Return True
End Sub

'The choices of a status column (also its filter). Without them the filter lists the values found in the data.
Public Sub SetOptions (ColumnId As String, Choices As List) As Boolean
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	Dim column As Map = model.GetColumn(ColumnId)
	column.Put("options", model.CopyList(Choices))
	Return True
End Sub

'The look of one value of a status column: neutral, primary, success, info, warning or destructive.
Public Sub SetTone (ColumnId As String, Value As String, Tone As String) As Boolean
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	Dim column As Map = model.GetColumn(ColumnId)
	Dim tones As Map
	If column.Get("tones") = Null Then tones.Initialize Else tones = column.Get("tones")
	tones.Put(Value, Tone)
	column.Put("tones", tones)
	Changed
	Return True
End Sub

'Aligns a column: left, right or center. Numbers, currency and dates are right-aligned by default.
Public Sub SetAlign (ColumnId As String, Align As String) As Boolean
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	Dim column As Map = model.GetColumn(ColumnId)
	column.Put("align", Align)
	Changed
	Return True
End Sub

'Sets many things at once from a Map, all or nothing. Keys: viewMode, density, selection, pageSize, toolbar,
'columns (a List of Maps with id, title, kind, width, visible, editable, required, symbol, total, options,
'tones, align) and actions (a List of Maps with id, text, icon, destructive). Unknown keys are refused.
Public Sub Configure (Settings As Map) As Boolean
	Dim allowed As List = Array As String("viewmode", "density", "selection", "pagesize", "toolbar", "columns", "actions")
	For Each k As String In Settings.Keys
		If allowed.IndexOf(k.ToLowerCase) < 0 Then Return Fail("Unknown setting: " & k)
	Next
	Dim m As Map
	m.Initialize
	For Each k As String In Settings.Keys
		m.Put(k.ToLowerCase, Settings.Get(k))
	Next
	If m.ContainsKey("viewmode") Then
		If OneOf(m.Get("viewmode"), Array As String("auto", "table", "cards")) = False Then Return Fail("viewMode must be auto, table or cards.")
	End If
	If m.ContainsKey("density") Then
		If OneOf(m.Get("density"), Array As String("comfortable", "compact")) = False Then Return Fail("density must be comfortable or compact.")
	End If
	If m.ContainsKey("selection") Then
		If OneOf(m.Get("selection"), Array As String("none", "single", "multiple")) = False Then Return Fail("selection must be none, single or multiple.")
	End If
	If m.ContainsKey("pagesize") Then
		Dim size As Int = m.Get("pagesize")
		If size < 1 Or size > 100 Then Return Fail("pageSize must be between 1 and 100.")
	End If
	If m.ContainsKey("columns") And model.TotalCount > 0 Then Return Fail("Columns can only be replaced before the records are loaded.")
	If m.ContainsKey("viewmode") Then mViewMode = m.Get("viewmode")
	If m.ContainsKey("density") Then mDensity = m.Get("density")
	If m.ContainsKey("selection") Then ApplySelectionMode(m.Get("selection"))
	If m.ContainsKey("pagesize") Then mPageSize = m.Get("pagesize")
	If m.ContainsKey("toolbar") Then mToolbar = m.Get("toolbar")
	If m.ContainsKey("columns") Then
		model.Initialize
		For Each item As Object In model.CopyList(m.Get("columns"))
			Dim d As Map = item
			If AddColumn(d.GetDefault("id", ""), d.GetDefault("title", ""), d.GetDefault("kind", "text"), d.GetDefault("width", 0)) = False Then Return False
			Dim id As String = d.Get("id")
			Dim column As Map = model.GetColumn(id)
			For Each key As String In Array As String("visible", "editable", "required", "symbol", "total", "filter", "align")
				If d.ContainsKey(key) Then column.Put(key, d.Get(key))
			Next
			If d.ContainsKey("options") Then SetOptions(id, d.Get("options"))
			If d.ContainsKey("tones") Then
				Dim tones As Map = d.Get("tones")
				For Each v As String In tones.Keys
					SetTone(id, v, tones.Get(v))
				Next
			End If
		Next
	End If
	If m.ContainsKey("actions") Then
		actions.Clear
		For Each item As Object In model.CopyList(m.Get("actions"))
			Dim a As Map = item
			AddAction(a.GetDefault("id", ""), a.GetDefault("text", ""), a.GetDefault("icon", ""), a.GetDefault("destructive", False))
		Next
	End If
	LastError = ""
	Changed
	Return True
End Sub

Private Sub OneOf (Value As Object, Items As List) As Boolean
	Return Items.IndexOf(Value) >= 0
End Sub

Private Sub VisibleColumns As List
	Dim result As List
	result.Initialize
	For Each c As Map In model.Columns
		If c.Get("visible") Then result.Add(c)
	Next
	Return result
End Sub

Private Sub ColumnAlign (Column As Map) As String
	Dim a As String = Column.GetDefault("align", "")
	If a <> "" Then Return a
	Select Column.Get("kind")
		Case "number", "currency", "date"
			Return "right"
		Case "boolean"
			Return "center"
	End Select
	Return "left"
End Sub

'Header and totals only distinguish right from left.
Private Sub AlignText (Align As String) As String
	If Align = "right" Then Return "right"
	If Align = "center" Then Return "center"
	Return "left"
End Sub

Private Sub Fail (Message As String) As Boolean
	LastError = Message
	Raise1("Error", Message)
	Return False
End Sub

'-------------------------------------------------------------------------------------------------
' Records
'-------------------------------------------------------------------------------------------------

'Loads the records: a List of Maps and the name of the field that identifies each one (unique). All or nothing:
'an invalid record returns False, keeps the previous data and explains why in LastError.
Public Sub SetRows (Rows As List, KeyField As String) As Boolean
	If model.SetRows(Rows, KeyField) = False Then Return Fail(model.LastError)
	LastError = ""
	mPage = 1
	Changed
	Return True
End Sub

'A copy of one record (an empty Map when there is none).
Public Sub GetRow (Key As String) As Map
	Return model.GetRow(Key)
End Sub

'Changes one value, checks it against the kind of the column and raises CellEdited.
Public Sub UpdateCell (Key As String, ColumnId As String, Value As Object) As Boolean
	Dim change As Map = model.SetValue(Key, ColumnId, Value)
	If change.Get("ok") = False Then Return Fail(change.Get("error"))
	Changed
	RaiseMap("CellEdited", change)
	Return True
End Sub

'Removes a record. The table never deletes on its own: the app decides when to call it.
Public Sub DeleteRow (Key As String) As Boolean
	If model.DeleteRow(Key) = False Then Return Fail(model.LastError)
	Changed
	Return True
End Sub

Public Sub getTotalCount As Int
	Return model.TotalCount
End Sub

'Records that match the search and the filters (all pages).
Public Sub getFilteredCount As Int
	Return model.ViewKeys.Size
End Sub

'-------------------------------------------------------------------------------------------------
' Search, filters and order
'-------------------------------------------------------------------------------------------------

Public Sub setSearch (Value As String)
	model.Search = Value
	model.Rebuild
	mPage = 1
	If searchInput.IsInitialized And searchInput.Text <> Value Then searchInput.Text = Value
	Changed
End Sub

Public Sub getSearch As String
	Return model.Search
End Sub

'One condition. Operators: equals, neq, contains, notcontains, starts, ends, ge, le, gt, lt, between (a list of two
'bounds), in, notin (lists), empty, notempty. It replaces the same column and operator and keeps the rest.
Public Sub SetFilter (ColumnId As String, Operator As String, Value As Object) As Boolean
	If model.SetFilter(ColumnId, Operator, Value) = False Then Return Fail(model.LastError)
	mPage = 1
	Changed
	Return True
End Sub

'Replaces every condition at once. RequireAll True: all must hold (and); False: any of them (or).
Public Sub SetFilters (Rules As List, RequireAll As Boolean) As Boolean
	If model.SetRules(Rules, RequireAll) = False Then Return Fail(model.LastError)
	mPage = 1
	Changed
	Return True
End Sub

Public Sub GetFilters As List
	Return model.GetRules
End Sub

Public Sub RemoveFilter (ColumnId As String)
	model.RemoveFilter(ColumnId)
	mPage = 1
	Changed
End Sub

'Removes the search and every filter. The order and the selection stay.
Public Sub ClearFilters
	model.ClearFilters
	mPage = 1
	Changed
End Sub

'Orders by one column and drops the other criteria.
Public Sub SortBy (ColumnId As String, Descending As Boolean) As Boolean
	If model.SetSort(ColumnId, Descending, False) = False Then Return Fail(model.LastError)
	Changed
	Return True
End Sub

'Adds a lower-priority criterion (ties are broken by it).
Public Sub AddSortBy (ColumnId As String, Descending As Boolean) As Boolean
	If model.SetSort(ColumnId, Descending, True) = False Then Return Fail(model.LastError)
	Changed
	Return True
End Sub

Public Sub ClearSort
	model.ClearSort
	Changed
End Sub

'Groups the records by a column (a band with the value before each group). An empty text removes the grouping.
Public Sub GroupBy (ColumnId As String) As Boolean
	If ColumnId <> "" And model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	model.GroupColumn = ColumnId
	model.Rebuild
	Changed
	Return True
End Sub

'sum, avg, min, max or count of a numeric column over the filtered records.
Public Sub Aggregate (ColumnId As String, Operation As String) As Double
	Return model.Aggregate(ColumnId, Operation)
End Sub

'The filtered records as CSV (visible columns, in order). SelectedOnly limits it to the selected ones.
Public Sub ExportCsv (SelectedOnly As Boolean) As String
	Return model.ExportCsv(SelectedOnly)
End Sub

'-------------------------------------------------------------------------------------------------
' Selection and pages
'-------------------------------------------------------------------------------------------------

Public Sub setSelectionMode (Value As String)
	ApplySelectionMode(Value)
	If mBuilt Then RenderAll
End Sub

Private Sub ApplySelectionMode (Value As String)
	If Value <> mSelection Then model.ClearSelection
	mSelection = Value
End Sub

Public Sub getSelectionMode As String
	Return mSelection
End Sub

'Selects or clears one record. With selection "single" selecting one clears the others.
Public Sub SelectRow (Key As String, State As Boolean) As Boolean
	If mSelection = "none" Then Return Fail("Selection is off: set SelectionMode to single or multiple.")
	If model.SelectKey(Key, State, mSelection = "single") = False Then Return Fail(model.LastError)
	RefreshSelection
	Return True
End Sub

'Selects or clears every record of the page on screen (selection "multiple").
Public Sub SelectPage (State As Boolean)
	If mSelection <> "multiple" Then Return
	For Each key As String In pageKeys
		model.SelectKey(key, State, False)
	Next
	RefreshSelection
End Sub

Public Sub ClearSelection
	model.ClearSelection
	RefreshSelection
End Sub

Public Sub GetSelectedKeys As List
	Return model.SelectedKeys
End Sub

Public Sub setPageSize (Value As Int)
	mPageSize = Max(1, Min(100, Value))
	mPage = 1
	Changed
End Sub

Public Sub getPageSize As Int
	Return mPageSize
End Sub

'Page to show, from 1 (it is kept between 1 and CountPages).
Public Sub setPage (Value As Int)
	mPage = Value
	If mBuilt Then RenderAll
End Sub

Public Sub getPage As Int
	Return Max(1, Min(mPage, CountPages))
End Sub

Public Sub getPageCount As Int
	Return CountPages
End Sub

Private Sub CountPages As Int
	Dim pages As Int = Ceil(model.ViewKeys.Size / mPageSize)
	Return Max(1, pages)
End Sub

'-------------------------------------------------------------------------------------------------
' Look
'-------------------------------------------------------------------------------------------------

'auto (cards on a narrow table), table or cards.
Public Sub setViewMode (Value As String)
	mViewMode = Value
	If mBuilt Then RenderAll
End Sub

Public Sub getViewMode As String
	Return mViewMode
End Sub

'comfortable (52 dip rows) or compact (40 dip).
Public Sub setDensity (Value As String)
	mDensity = Value
	If mBuilt Then RenderAll
End Sub

Public Sub getDensity As String
	Return mDensity
End Sub

'Shows animated placeholders instead of the rows while the data loads.
Public Sub setLoading (Value As Boolean)
	mLoading = Value
	If mBuilt Then RenderAll
End Sub

Public Sub getLoading As Boolean
	Return mLoading
End Sub

'Search, filters and options at the top.
Public Sub setToolbar (Value As Boolean)
	mToolbar = Value
	If mBuilt Then
		Relayout
		RenderAll
	End If
End Sub

Public Sub getToolbar As Boolean
	Return mToolbar
End Sub

'Name read by TalkBack for the whole table.
Public Sub setContentDescription (Value As String)
	mDescription = Value
	If mBuilt Then MUNative.SetContentDescription(stage, Value)
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

'The layout that sheets, menus and lists open over. By default the top-most one above the table.
Public Sub setOverlayRoot (Value As B4XView)
	mOverlay = Value
End Sub

Private Sub FindOverlayRoot As B4XView
	If mOverlay.IsInitialized Then Return mOverlay
	Return MUOverlay.FindRoot(mBase)
End Sub

'-------------------------------------------------------------------------------------------------
' Row actions
'-------------------------------------------------------------------------------------------------

'Adds an entry to the menu of every row (a button with three dots). ActionClick(ActionId, Key) is raised.
'IconName may be empty. Returns False for an empty or repeated Id.
Public Sub AddAction (Id As String, Text As String, IconName As String, Destructive As Boolean) As Boolean
	If Id.Trim = "" Then Return Fail("Empty action ID.")
	For Each a As Map In actions
		If a.Get("id") = Id Then Return Fail("Repeated action ID: " & Id)
	Next
	actions.Add(CreateMap("id": Id, "text": Text, "icon": IconName, "destructive": Destructive))
	Changed
	Return True
End Sub

'Turns one action off for one record (its entry in the menu is greyed). The record is found by its key.
Public Sub SetActionEnabled (ActionId As String, Key As String, Enabled As Boolean)
	If Enabled Then disabledActions.Remove(ActionId & Chr(1) & Key) Else disabledActions.Put(ActionId & Chr(1) & Key, True)
End Sub

Public Sub ClearActions
	actions.Clear
	Changed
End Sub

'Call it from Activity_KeyPress: closes the menu, the lists and the sheet that are open. True when it used the button.
Public Sub HandleBack As Boolean
	If rowMenu.HandleBack Then Return True
	For Each s As MUSelect In openSelects
		If s.IsOpen Then
			s.Close
			Return True
		End If
	Next
	If IsCardOpen Then
		CloseCard
		Return True
	End If
	Return sheet.HandleBack
End Sub

Private Sub CloseOverlays
	rowMenu.Close
	For Each s As MUSelect In openSelects
		If s.IsOpen Then s.Close
	Next
	CloseCard
	If sheet.IsOpen Then sheet.Dismiss
End Sub

'A card at the top of the screen over a scrim, for what has text fields (filters, editing). The keyboard comes
'from the bottom, so it never covers it, which a bottom sheet could not promise in a B4A activity.
'MaxFraction is the share of the screen it may use. Returns the panel for the content.
Private Sub OpenCard (Root As B4XView, Title As String, ContentHeight As Int, MaxFraction As Float) As B4XView
	CloseCard
	Dim w As Int = Min(Root.Width - 32dip, 520dip)
	Dim headerH As Int = 52dip
	Dim h As Int = Min(headerH + ContentHeight + 16dip, Root.Height * MaxFraction)
	Dim left As Int = (Root.Width - w) / 2
	cardScrim = xui.CreatePanel("cardscrim")
	cardScrim.Color = 0x80000000
	Root.AddView(cardScrim, 0, 0, Root.Width, Root.Height)
	cardPanel = xui.CreatePanel("")
	cardScrim.AddView(cardPanel, left, -h, w, h)
	cardPanel.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.CardRadius)
	MUNative.SetClickable(cardPanel, True)
	Dim heading As B4XView = AddText(cardPanel, Title, 16dip, 10dip, w - 32dip, 32dip, "left", 16, 600, MUTheme.FOREGROUND)
	MUNative.SetHeading(heading, True)
	Dim content As B4XView = xui.CreatePanel("")
	content.Color = xui.Color_Transparent
	cardPanel.AddView(content, 16dip, headerH, w - 32dip, Max(1dip, h - headerH - 16dip))
	MUNative.SetContentDescription(cardPanel, Title)
	MUNative.SetPaneTitle(cardPanel, Title)
	cardScrim.Alpha = 0
	cardScrim.SetAlphaAnimated(MUNative.Duration(180), 1)
	cardPanel.SetLayoutAnimated(MUNative.Duration(220), left, 16dip, w, h)
	Return content
End Sub

Private Sub IsCardOpen As Boolean
	Return cardScrim.IsInitialized
End Sub

Private Sub CloseCard
	If cardScrim.IsInitialized = False Then Return
	MUNative.HideKeyboard(mBase)
	MUNative.TakeFocus(mBase)
	Dim leaving As B4XView = cardScrim
	cardScrim = Null
	cardPanel = Null
	openSelects.Clear
	filterControls.Clear
	leaving.SetAlphaAnimated(MUNative.Duration(150), 0)
	Sleep(MUNative.Duration(150) + 20)
	leaving.RemoveViewFromParent
	MUNative.TakeFocus(mBase)
End Sub

Private Sub cardscrim_Click
	CloseCard
End Sub
#if B4J
Private Sub cardscrim_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then cardscrim_Click
End Sub
#end if

'-------------------------------------------------------------------------------------------------
' Events
'-------------------------------------------------------------------------------------------------

Private Sub Raise0 (Name As String)
	If mDisposed Or mCallback = Null Then Return
	If xui.SubExists(mCallback, mEventName & "_" & Name, 0) Then CallSub(mCallback, mEventName & "_" & Name)
End Sub

Private Sub Raise1 (Name As String, A As Object)
	If mDisposed Or mCallback = Null Then Return
	If xui.SubExists(mCallback, mEventName & "_" & Name, 1) Then CallSub2(mCallback, mEventName & "_" & Name, A)
End Sub

Private Sub Raise2 (Name As String, A As Object, B As Object)
	If mDisposed Or mCallback = Null Then Return
	If xui.SubExists(mCallback, mEventName & "_" & Name, 2) Then CallSub3(mCallback, mEventName & "_" & Name, A, B)
End Sub

'A Map or a List must reach CallSub as a typed variable. Through an Object parameter B4A hands over the raw
'java object, and the sub that receives it fails with "signature does not match expected signature".
Private Sub RaiseMap (Name As String, M As Map)
	If mDisposed Or mCallback = Null Then Return
	If xui.SubExists(mCallback, mEventName & "_" & Name, 1) Then CallSub2(mCallback, mEventName & "_" & Name, M)
End Sub

Private Sub RaiseList (Name As String, L As List)
	If mDisposed Or mCallback = Null Then Return
	If xui.SubExists(mCallback, mEventName & "_" & Name, 1) Then CallSub2(mCallback, mEventName & "_" & Name, L)
End Sub

Private Sub RaiseKeyRow (Name As String, Key As String, Row As Map)
	If mDisposed Or mCallback = Null Then Return
	If xui.SubExists(mCallback, mEventName & "_" & Name, 2) Then CallSub3(mCallback, mEventName & "_" & Name, Key, Row)
End Sub

'Something about the data or the query changed: the rows are drawn again.
Private Sub Changed
	If mBuilt = False Or mDisposed Then Return
	RenderAll
	Raise2("DataChanged", model.TotalCount, model.ViewKeys.Size)
End Sub

'-------------------------------------------------------------------------------------------------
' Chrome: toolbar, filter chips, footer
'-------------------------------------------------------------------------------------------------

Private Sub BuildChrome
	toolbarPanel = xui.CreatePanel("")
	toolbarPanel.Color = xui.Color_Transparent
	mBase.AddView(toolbarPanel, 0, 0, 1dip, 1dip)
	MUNative.SetClipChildren(toolbarPanel, False)
	searchInput.Initialize(Me, "search")
	searchInput.AddToParent(toolbarPanel, 0, 0, 100dip, 40dip)
	searchInput.LeadingIcon = "search"
	searchInput.Hint = T("search")
	searchInput.ContentDescription = T("search")
	clearSearch = xui.CreatePanel("clearsearch")
	clearSearch.Color = xui.Color_Transparent
	toolbarPanel.AddView(clearSearch, 0, 0, 40dip, 40dip)
	clearSearch.Visible = False
	filterButton.Initialize(Me, "filters")
	filterButton.Icon = "filter"
	filterButton.Variant = "outline"
	filterButton.ContentDescription = T("filters")
	filterButton.AddToParent(toolbarPanel, 0, 0, 40dip, 40dip)
	filterBadge.Initialize(Me, "")
	filterBadge.Tone = "primary"
	filterBadge.Text = "0"
	filterBadge.AddToParent(toolbarPanel, 0, 0, 20dip, 20dip)
	filterBadge.mBase.Visible = False
	MUNative.SetDecorative(filterBadge.mBase)
	optionsButton.Initialize(Me, "options")
	optionsButton.Icon = "sliders"
	optionsButton.Variant = "outline"
	optionsButton.ContentDescription = T("options")
	optionsButton.AddToParent(toolbarPanel, 0, 0, 40dip, 40dip)
	chipBar = xui.CreatePanel("")
	chipBar.Color = xui.Color_Transparent
	mBase.AddView(chipBar, 0, 0, 1dip, 1dip)
	chipScroll.Initialize(100dip, True)
	MUNative.SetFocusable(chipScroll.View, False)
	MUNative.SetNestedScrolling(chipScroll.View, True)
	chipBar.AddView(chipScroll.View, 0, 0, 100dip, 32dip)
	stage = xui.CreatePanel("")
	mBase.AddView(stage, 0, 0, 1dip, 1dip)
	footer = xui.CreatePanel("")
	footer.Color = xui.Color_Transparent
	mBase.AddView(footer, 0, 0, 1dip, 1dip)
	Dim l As Label
	l.Initialize("")
	rangeLabel = l
	rangeLabel.SetTextAlignment("CENTER", "LEFT")
	MUNative.SetSingleLineEllipsis(rangeLabel)
	footer.AddView(rangeLabel, 0, 0, 100dip, 40dip)
	prevButton.Initialize(Me, "prev")
	prevButton.Icon = "chevron-left"
	prevButton.Variant = "outline"
	prevButton.ContentDescription = T("previous")
	prevButton.AddToParent(footer, 0, 0, 40dip, 40dip)
	nextButton.Initialize(Me, "next")
	nextButton.Icon = "chevron-right"
	nextButton.Variant = "outline"
	nextButton.ContentDescription = T("next")
	nextButton.AddToParent(footer, 0, 0, 40dip, 40dip)
End Sub

'Positions the toolbar, the chips, the stage that holds the rows and the footer.
Private Sub Relayout
	If mBuilt = False Then Return
	Dim w As Int = mBase.Width
	Dim h As Int = mBase.Height
	lastWidth = w
	lastHeight = h
	Dim gap As Int = 8dip
	Dim y As Int = 0
	toolbarPanel.Visible = mToolbar
	If mToolbar Then
		toolbarPanel.SetLayoutAnimated(0, 0, 0, w, 40dip)
		Dim buttonsLeft As Int = w - 2 * 40dip - gap
		searchInput.mBase.SetLayoutAnimated(0, 0, 0, Max(1dip, buttonsLeft - gap), 40dip)
		searchInput.Base_Resize(Max(1dip, buttonsLeft - gap), 40dip)
		clearSearch.SetLayoutAnimated(0, buttonsLeft - gap - 40dip, 0, 40dip, 40dip)
		filterButton.mBase.SetLayoutAnimated(0, buttonsLeft, 0, 40dip, 40dip)
		filterButton.Base_Resize(40dip, 40dip)
		filterBadge.mBase.SetLayoutAnimated(0, buttonsLeft + 40dip - 20dip, 2dip, 18dip, 18dip)
		optionsButton.mBase.SetLayoutAnimated(0, w - 40dip, 0, 40dip, 40dip)
		optionsButton.Base_Resize(40dip, 40dip)
		y = 40dip + gap
	End If
	Dim chips As Boolean = ChipRules.Size > 0
	chipBar.Visible = chips
	If chips Then
		chipBar.SetLayoutAnimated(0, 0, y, w, 32dip)
		chipScroll.View.Width = w
		chipScroll.View.Height = 32dip
		y = y + 32dip + gap
	End If
	Dim footerTop As Int = h - 40dip
	footer.SetLayoutAnimated(0, 0, footerTop, w, 40dip)
	rangeLabel.SetLayoutAnimated(0, 0, 0, Max(1dip, w - 2 * 40dip - 2 * gap), 40dip)
	prevButton.mBase.SetLayoutAnimated(0, w - 2 * 40dip - gap, 0, 40dip, 40dip)
	prevButton.Base_Resize(40dip, 40dip)
	nextButton.mBase.SetLayoutAnimated(0, w - 40dip, 0, 40dip, 40dip)
	nextButton.Base_Resize(40dip, 40dip)
	stage.SetLayoutAnimated(0, 0, y, w, Max(80dip, footerTop - gap - y))
End Sub

'Re-reads the theme and the data for everything that is not a row: texts, colors, counters and chips.
Private Sub UpdateChrome
	If mBuilt = False Then Return
	searchInput.Hint = T("search")
	searchInput.ContentDescription = T("search")
	filterButton.ContentDescription = T("filters")
	optionsButton.ContentDescription = T("options")
	prevButton.ContentDescription = T("previous")
	nextButton.ContentDescription = T("next")
	Dim active As Int = ActiveFilterColumns
	filterBadge.mBase.Visible = active > 0
	If active > 0 Then
		filterBadge.Text = "" & active
		filterButton.ContentDescription = T("filters") & ", " & active
	End If
	clearSearch.Visible = searchInput.Text <> "" And mToolbar
	prevButton.Enabled = getPage > 1
	nextButton.Enabled = getPage < CountPages
	rangeLabel.Font = MUTheme.Font(13, 400)
	rangeLabel.TextColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim total As Int = model.ViewKeys.Size
	Dim text As String
	If total = 0 Then
		text = "0 " & T("rows")
	Else
		Dim first As Int = (getPage - 1) * mPageSize + 1
		Dim last As Int = Min(first + mPageSize - 1, total)
		text = first & "-" & last & " " & T("of") & " " & total
	End If
	Dim chosen As Int = model.SelectedKeys.Size
	If chosen > 0 Then text = text & "  -  " & chosen & " " & T("selected")
	rangeLabel.Text = text
	BuildChips
	DrawClearIcon
End Sub

Private Sub DrawClearIcon
	clearSearch.RemoveAllViews
	If searchInput.Text = "" Then Return
	Dim iv As ImageView
	iv.Initialize("")
	Dim x As B4XView = iv
	clearSearch.AddView(x, 12dip, 12dip, 16dip, 16dip)
	Dim bmp As B4XBitmap = MUIcons.Render("x", 16dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 2)
	If bmp.IsInitialized Then x.SetBitmap(bmp)
	MUNative.SetDecorative(x)
	MUNative.SetContentDescription(clearSearch, T("clear"))
End Sub

'Columns that have a filter, in the order of the table: one chip each.
Private Sub ChipRules As List
	Dim result As List
	result.Initialize
	For Each c As Map In model.Columns
		If model.Filters.ContainsKey(c.Get("id")) Then result.Add(c.Get("id"))
	Next
	Return result
End Sub

Private Sub ActiveFilterColumns As Int
	Return ChipRules.Size
End Sub

Private Sub BuildChips
	chipScroll.Panel.RemoveAllViews
	Dim ids As List = ChipRules
	If ids.Size = 0 Then Return
	Dim x As Int = 0
	For Each id As String In ids
		Dim column As Map = model.GetColumn(id)
		Dim label As String = ChipText(column)
		Dim chip As B4XView = xui.CreatePanel("chip")
		chip.Tag = id
		Dim l As Label
		l.Initialize("")
		Dim text As B4XView = l
		text.Text = label
		text.Font = MUTheme.Font(12, 500)
		text.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
		text.SetTextAlignment("CENTER", "LEFT")
		MUNative.SetSingleLineEllipsis(text)
		Dim tw As Int = Min(MUNative.MeasureText(text) + 4dip, 220dip)
		Dim cw As Int = 12dip + tw + 6dip + 16dip + 8dip
		chipScroll.Panel.AddView(chip, x, 0, cw, 32dip)
		chip.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 1dip, MUTheme.GetColor(MUTheme.BORDER), 16dip)
		chip.AddView(text, 12dip, 0, tw, 32dip)
		Dim iv As ImageView
		iv.Initialize("")
		Dim icon As B4XView = iv
		chip.AddView(icon, 12dip + tw + 6dip, 8dip, 16dip, 16dip)
		Dim bmp As B4XBitmap = MUIcons.Render("x", 16dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 2)
		If bmp.IsInitialized Then icon.SetBitmap(bmp)
		MUNative.SetDecorative(icon)
		MUNative.SetContentDescription(chip, T("removeFilter") & ": " & label)
		x = x + cw + 6dip
	Next
	chipScroll.SetContentSize(Max(x, chipScroll.View.Width))
	chipScroll.Panel.Height = 32dip
End Sub

Private Sub ChipText (Column As Map) As String
	Dim ops As Map = model.Filters.Get(Column.Get("id"))
	Dim parts As List
	parts.Initialize
	For Each op As String In ops.Keys
		Dim value As Object = ops.Get(op)
		Select op
			Case "equals", "contains", "starts", "ends"
				parts.Add(FormatValue(Column, value))
			Case "neq", "notcontains"
				parts.Add("not " & FormatValue(Column, value))
			Case "ge"
				parts.Add(">= " & FormatValue(Column, value))
			Case "le"
				parts.Add("<= " & FormatValue(Column, value))
			Case "gt"
				parts.Add("> " & FormatValue(Column, value))
			Case "lt"
				parts.Add("< " & FormatValue(Column, value))
			Case "between"
				Dim pair As List = value
				parts.Add(FormatValue(Column, pair.Get(0)) & " - " & FormatValue(Column, pair.Get(1)))
			Case "in", "notin"
				Dim items As List = value
				Dim names As List
				names.Initialize
				For Each item As Object In items
					names.Add(FormatValue(Column, item))
				Next
				Dim joined As StringBuilder
				joined.Initialize
				For i = 0 To names.Size - 1
					If i > 0 Then joined.Append(", ")
					joined.Append(names.Get(i))
				Next
				If op = "notin" Then parts.Add("not " & joined.ToString) Else parts.Add(joined.ToString)
			Case "empty"
				parts.Add("empty")
			Case "notempty"
				parts.Add("not empty")
		End Select
	Next
	Dim sb As StringBuilder
	sb.Initialize
	sb.Append(Column.Get("title")).Append(": ")
	For i = 0 To parts.Size - 1
		If i > 0 Then sb.Append(" ")
		sb.Append(parts.Get(i))
	Next
	Return sb.ToString
End Sub

Private Sub chip_Click
	Dim v As B4XView = Sender
	RemoveFilter(v.Tag)
End Sub
#if B4J
Private Sub chip_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then chip_Click
End Sub
#end if

Private Sub clearsearch_Click
	setSearch("")
	searchInput.Text = ""
End Sub
#if B4J
Private Sub clearsearch_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then clearsearch_Click
End Sub
#end if

Private Sub search_TextChanged (Old As String, New As String)
	searchToken = searchToken + 1
	Dim mine As Int = searchToken
	If clearSearch.IsInitialized Then
		clearSearch.Visible = New <> ""
		DrawClearIcon
	End If
	Sleep(250)
	If mine <> searchToken Or mDisposed Then Return
	If model.Search = New Then Return
	model.Search = New
	model.Rebuild
	mPage = 1
	Changed
End Sub

Private Sub filters_Click
	ShowFilters
End Sub
#if B4J
Private Sub filters_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then filters_Click
End Sub
#end if

Private Sub options_Click
	ShowOptions
End Sub
#if B4J
Private Sub options_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then options_Click
End Sub
#end if

Private Sub prev_Click
	If getPage > 1 Then setPage(getPage - 1)
End Sub
#if B4J
Private Sub prev_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then prev_Click
End Sub
#end if

Private Sub next_Click
	If getPage < CountPages Then setPage(getPage + 1)
End Sub
#if B4J
Private Sub next_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then next_Click
End Sub
#end if

'-------------------------------------------------------------------------------------------------
' Drawing the rows
'-------------------------------------------------------------------------------------------------

Private Sub RenderAll
	If mBuilt = False Or mDisposed Then Return
	FreezeFocus(True)
	StopSparks
	Relayout
	RenderBody
	UpdateChrome
	FreezeFocus(False)
End Sub

'While the table redraws itself no view of it may take the keyboard focus. When a screen is in keyboard mode and
'nothing has the focus, Android hands it to the last focusable view that appears (the next-page button here) and
'scrolls the page to it. The user moving the focus into the table is not affected.
Private Sub FreezeFocus (Frozen As Boolean)
	If mBase.IsInitialized = False Then Return
	If Frozen Then
		MUNative.SetDescendantFocus(mBase, 393216)
	Else
		MUNative.SetDescendantFocus(mBase, 131072)
	End If
End Sub

Private Sub StopSparks
	For Each s As MUSparkline In sparks
		s.Dispose
	Next
	sparks.Clear
End Sub

Private Sub StopSkeletons
	For Each s As MUSkeleton In skeletons
		s.Dispose
	Next
	skeletons.Clear
End Sub

Private Sub UseCards As Boolean
	If mViewMode = "cards" Then Return True
	If mViewMode = "table" Then Return False
	Return mBase.Width < 620dip
End Sub

Private Sub RowHeight As Int
	If mDensity = "compact" Then Return 40dip
	Return 52dip
End Sub

Private Sub HeaderHeight As Int
	If mDensity = "compact" Then Return 36dip
	Return 44dip
End Sub

Private Sub CurrentPageKeys As List
	Dim result As List
	result.Initialize
	Dim page As Int = getPage
	Dim first As Int = (page - 1) * mPageSize
	Dim last As Int = Min(first + mPageSize, model.ViewKeys.Size)
	For i = first To last - 1
		result.Add(model.ViewKeys.Get(i))
	Next
	Return result
End Sub

Private Sub RenderBody
	StopSkeletons
	Dim vPos As Int = 0
	Dim hPos As Int = 0
	If vs.IsInitialized Then vPos = vs.ScrollPosition
	If hs.IsInitialized Then hPos = hs.ScrollPosition
	stage.RemoveAllViews
	rowViews.Clear
	checkViews.Clear
	stripViews.Clear
	touchViews.Clear
	hitViews.Clear
	headerCheck = Null
	'A new, empty scroll box: IsInitialized is False again until the body is built.
	Dim blankH, blankV As MUScrollBox
	hs = blankH
	vs = blankV
	pageKeys = CurrentPageKeys
	cardsActive = UseCards
	If cardsActive Then
		stage.Color = xui.Color_Transparent
	Else
		stage.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.CardRadius)
	End If
	MUNative.SetClipToOutline(stage)
	If mDescription <> "" Then MUNative.SetContentDescription(stage, mDescription)
	If mLoading Then
		RenderSkeleton
		Return
	End If
	If pageKeys.Size = 0 Then
		RenderEmpty
		Return
	End If
	If cardsActive Then RenderCards Else RenderTable
	RestoreScroll(vPos, hPos)
End Sub

Private Sub RestoreScroll (VPos As Int, HPos As Int)
	If VPos = 0 And HPos = 0 Then Return
	Sleep(30)
	If mDisposed Then Return
	If vs.IsInitialized Then vs.ScrollPosition = VPos
	If hs.IsInitialized Then hs.ScrollPosition = HPos
End Sub

'Widths of the visible columns, spread over the stage when they do not fill it. Returns the total width.
Private Sub ComputeWidths (Cols As List, Available As Int) As Int
	colWidths.Clear
	Dim lead As Int = LeadWidth
	Dim trail As Int = TrailWidth
	Dim sum As Int = 0
	For Each c As Map In Cols
		sum = sum + Max(80dip, c.Get("width"))
	Next
	Dim extra As Int = Available - lead - trail - sum
	For Each c As Map In Cols
		Dim wd As Int = Max(80dip, c.Get("width"))
		If extra > 0 Then wd = wd + extra * wd / sum
		colWidths.Add(wd)
	Next
	Dim total As Int = lead + trail
	For Each wd As Int In colWidths
		total = total + wd
	Next
	Return total
End Sub

Private Sub LeadWidth As Int
	If mSelection = "none" Then Return 0
	Return 44dip
End Sub

Private Sub TrailWidth As Int
	If actions.Size = 0 Then Return 0
	Return 48dip
End Sub

Private Sub HasTotals As Boolean
	For Each c As Map In VisibleColumns
		If c.Get("total") Then Return True
	Next
	Return False
End Sub

Private Sub RenderTable
	Dim cols As List = VisibleColumns
	Dim w As Int = stage.Width - 2dip
	Dim h As Int = stage.Height - 2dip
	Dim rowH As Int = RowHeight
	Dim headH As Int = HeaderHeight
	Dim totalsH As Int = 0
	If HasTotals Then totalsH = rowH
	Dim total As Int = ComputeWidths(cols, w)
	hs.Initialize(total, True)
	MUNative.SetFocusable(hs.View, False)
	MUNative.SetNestedScrolling(hs.View, True)
	stage.AddView(hs.View, 1dip, 1dip, w, h)
	hs.Panel.Width = total
	hs.Panel.Height = h
	hs.Panel.Color = xui.Color_Transparent
	'Header
	Dim head As B4XView = xui.CreatePanel("")
	hs.Panel.AddView(head, 0, 0, total, headH)
	head.Color = BandColor
	BuildHeader(head, cols, total, headH)
	'Body: the only part that scrolls vertically
	Dim bodyH As Int = Max(1dip, h - headH - totalsH)
	vs.Initialize(100dip, False)
	MUNative.SetFocusable(vs.View, False)
	MUNative.SetNestedScrolling(vs.View, True)
	hs.Panel.AddView(vs.View, 0, headH, total, bodyH)
	Dim y As Int = 0
	Dim lastGroup As String = "<none>"
	Dim index As Int = 0
	For Each key As String In pageKeys
		If model.GroupColumn <> "" Then
			Dim groupValue As Object = model.GetValue(key, model.GroupColumn)
			Dim groupText As String = ""
			If groupValue <> Null Then groupText = "" & groupValue
			If groupText <> lastGroup Then
				AddGroupBand(vs.Panel, groupText, y, total)
				y = y + GroupHeight
				lastGroup = groupText
			End If
		End If
		BuildRow(vs.Panel, key, y, rowH, total, cols, index)
		y = y + rowH
		index = index + 1
	Next
	vs.Panel.Height = Max(y, bodyH)
	vs.Panel.Width = total
	vs.Panel.Color = xui.Color_Transparent
	If totalsH > 0 Then
		Dim bar As B4XView = xui.CreatePanel("")
		hs.Panel.AddView(bar, 0, h - totalsH, total, totalsH)
		bar.Color = head.Color
		BuildTotals(bar, cols, total, totalsH)
	End If
End Sub

'The band of the header, the totals, the group titles and the selected rows: the muted color softened over the
'card, so that muted text (4.5:1 or more) is still readable on it in both modes.
Private Sub BandColor As Int
	Return MUTheme.Blend(MUTheme.GetColor(MUTheme.MUTED), MUTheme.GetColor(MUTheme.CARD), 0.5)
End Sub

Private Sub GroupHeight As Int
	Return 32dip
End Sub

Private Sub AddGroupBand (Parent As B4XView, Text As String, Y As Int, Width As Int)
	Dim band As B4XView = xui.CreatePanel("")
	Parent.AddView(band, 0, Y, Width, GroupHeight)
	band.Color = BandColor
	Dim label As B4XView = AddText(band, Text, 12dip, 0, Width - 24dip, GroupHeight, "left", 12, 600, MUTheme.MUTED_FOREGROUND)
	label.Tag = ""
	MUNative.SetHeading(label, True)
End Sub

Private Sub BuildHeader (Head As B4XView, Cols As List, Total As Int, H As Int)
	Dim x As Int = 0
	If mSelection <> "none" Then
		If mSelection = "multiple" Then
			headerCheck = MakeCheck(Head, 12dip, (H - 20dip) / 2, False)
			Dim hit As B4XView = xui.CreatePanel("headcheck")
			hit.Color = xui.Color_Transparent
			Head.AddView(hit, 0, 0, LeadWidth, H)
			MUNative.SetContentDescription(hit, T("selectAll"))
			MUNative.SetRipple(hit, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.06), 0, 0)
			StyleHeaderCheck
		End If
		x = LeadWidth
	End If
	For i = 0 To Cols.Size - 1
		Dim c As Map = Cols.Get(i)
		Dim w As Int = colWidths.Get(i)
		Dim id As String = c.Get("id")
		Dim state As Int = SortState(id)
		Dim align As String = ColumnAlign(c)
		Dim editable As Boolean = c.Get("editable")
		Dim iconRight As Int = x + w - 12dip
		Dim textRight As Int = iconRight - 14dip - 4dip
		If editable Then textRight = textRight - 12dip - 4dip
		Dim textLeft As Int = x + 12dip
		Dim role As Int = MUTheme.MUTED_FOREGROUND
		If state <> 0 Then role = MUTheme.FOREGROUND
		Dim title As B4XView = AddText(Head, c.Get("title"), textLeft, 0, Max(1dip, textRight - textLeft), H, AlignText(align), 13, 500, role)
		Dim sortIcon As String = "chevrons-up-down"
		If state = 1 Then sortIcon = "arrow-up"
		If state = -1 Then sortIcon = "arrow-down"
		Dim iconColor As Int = MUTheme.GetColor(role)
		If state = 0 Then iconColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
		AddIcon(Head, sortIcon, iconRight - 14dip, (H - 14dip) / 2, 14dip, iconColor)
		If editable Then AddIcon(Head, "pencil", iconRight - 14dip - 4dip - 12dip, (H - 12dip) / 2, 12dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND))
		Dim hit As B4XView = xui.CreatePanel("head")
		hit.Color = xui.Color_Transparent
		hit.Tag = id
		Head.AddView(hit, x, 0, w, H)
		MUNative.SetRipple(hit, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.06), 0, 0)
		Dim description As String = c.Get("title")
		If state = 1 Then description = description & ", " & T("sortedAscending")
		If state = -1 Then description = description & ", " & T("sortedDescending")
		MUNative.SetContentDescription(hit, description)
		x = x + w
	Next
	Dim line As B4XView = xui.CreatePanel("")
	Head.AddView(line, 0, H - 1dip, Total, 1dip)
	line.Color = MUTheme.GetColor(MUTheme.BORDER)
	MUNative.SetDecorative(line)
End Sub

'1 ascending, -1 descending, 0 not used for the order.
Private Sub SortState (ColumnId As String) As Int
	For Each s As Map In model.Sorts
		If s.Get("id") = ColumnId Then
			If s.Get("desc") Then Return -1
			Return 1
		End If
	Next
	Return 0
End Sub

Private Sub head_Click
	Dim v As B4XView = Sender
	Dim id As String = v.Tag
	Dim state As Int = SortState(id)
	If state = 0 Then
		model.SetSort(id, False, False)
	Else If state = 1 Then
		model.SetSort(id, True, False)
	Else
		model.RemoveSort(id)
	End If
	mPage = 1
	Changed
End Sub
#if B4J
Private Sub head_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) Then
		head_LongClick
	Else
		head_Click
	End If
End Sub
#end if

'A long press adds the column as a lower-priority criterion (or removes it from the criteria).
Private Sub head_LongClick
	Dim v As B4XView = Sender
	Dim id As String = v.Tag
	Dim state As Int = SortState(id)
	If state = 0 Then
		model.SetSort(id, False, True)
	Else If state = 1 Then
		model.SetSort(id, True, True)
	Else
		model.RemoveSort(id)
	End If
	mPage = 1
	Changed
End Sub

Private Sub BuildTotals (Bar As B4XView, Cols As List, Total As Int, H As Int)
	Dim line As B4XView = xui.CreatePanel("")
	Bar.AddView(line, 0, 0, Total, 1dip)
	line.Color = MUTheme.GetColor(MUTheme.BORDER)
	MUNative.SetDecorative(line)
	Dim x As Int = LeadWidth
	For i = 0 To Cols.Size - 1
		Dim c As Map = Cols.Get(i)
		Dim w As Int = colWidths.Get(i)
		Dim shown As String = ""
		If c.Get("total") Then
			Dim sum As Double = model.Aggregate(c.Get("id"), "sum")
			If c.Get("kind") = "currency" Then
				shown = FormatValue(c, sum)
			Else
				shown = FormatValue(c, sum)
			End If
		Else If i = 0 Then
			shown = T("total")
		End If
		If shown <> "" Then
			Dim v As B4XView = AddText(Bar, shown, x + 12dip, 0, Max(1dip, w - 24dip), H, AlignText(ColumnAlign(c)), 14, 600, MUTheme.FOREGROUND)
			MUNative.SetTabularFigures(v)
		End If
		x = x + w
	Next
End Sub

'-------------------------------------------------------------------------------------------------
' Rows and cells
'-------------------------------------------------------------------------------------------------

Private Sub BuildRow (Parent As B4XView, Key As String, Top As Int, RowH As Int, Total As Int, Cols As List, Index As Int)
	Dim row As B4XView = xui.CreatePanel("")
	Parent.AddView(row, 0, Top, Total, RowH)
	rowViews.Put(Key, row)
	StyleRow(row, model.IsSelected(Key))
	'A bar at the left edge: the fill of a selected row is too soft to be the only sign.
	Dim strip As B4XView = xui.CreatePanel("")
	row.AddView(strip, 0, 0, 3dip, RowH)
	strip.Color = MUTheme.GetColor(MUTheme.PRIMARY)
	strip.Visible = model.IsSelected(Key)
	MUNative.SetDecorative(strip)
	stripViews.Put(Key, strip)
	Dim x As Int = LeadWidth
	Dim editable As List
	editable.Initialize
	For i = 0 To Cols.Size - 1
		Dim c As Map = Cols.Get(i)
		Dim w As Int = colWidths.Get(i)
		DrawCell(row, c, Key, x, 0, w, RowH, False)
		If c.Get("editable") Then editable.Add(CreateMap("column": c, "x": x, "w": w))
		x = x + w
	Next
	Dim line As B4XView = xui.CreatePanel("")
	row.AddView(line, 0, RowH - 1dip, Total, 1dip)
	line.Color = MUTheme.GetColor(MUTheme.BORDER)
	MUNative.SetDecorative(line)
	AddInteraction(row, Key, Cols, editable, Total, RowH)
End Sub

'The layers that react to the finger: the row itself, the editable cells, the check box and the actions button.
Private Sub AddInteraction (Row As B4XView, Key As String, Cols As List, Editable As List, Total As Int, RowH As Int)
	Dim touch As B4XView = xui.CreatePanel("rowtouch")
	touch.Color = xui.Color_Transparent
	touch.Tag = Key
	touchViews.Put(Key, touch)
	Row.AddView(touch, 0, 0, Total, RowH)
	MUNative.SetRipple(touch, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.06), 0, 0)
	MUNative.SetContentDescription(touch, RowDescription(Key, Cols))
	For Each item As Map In Editable
		Dim c As Map = item.Get("column")
		AddEditLayer(Row, Key, c, item.Get("x"), item.Get("w"), 0, RowH)
	Next
	If mSelection <> "none" Then
		Dim box As B4XView = MakeCheck(Row, 12dip, (RowH - 20dip) / 2, False)
		checkViews.Put(Key, box)
		StyleCheck(box, B2I(model.IsSelected(Key)))
		Dim hit As B4XView = xui.CreatePanel("rowcheck")
		hit.Color = xui.Color_Transparent
		hit.Tag = Key
		hitViews.Put(Key, hit)
		Row.AddView(hit, 0, 0, LeadWidth, RowH)
		MUNative.SetRipple(hit, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.08), 0, 0)
		MUNative.SetContentDescription(hit, SelectDescription(Key))
	End If
	If actions.Size > 0 Then AddActionButton(Row, Key, Total - TrailWidth, 0, TrailWidth, RowH)
End Sub

Private Sub AddActionButton (Parent As B4XView, Key As String, X As Int, Y As Int, W As Int, H As Int)
	Dim hit As B4XView = xui.CreatePanel("rowaction")
	hit.Color = xui.Color_Transparent
	hit.Tag = Key
	Parent.AddView(hit, X, Y, W, H)
	AddIcon(hit, "more-horizontal", (W - 18dip) / 2, (H - 18dip) / 2, 18dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND))
	MUNative.SetRipple2(hit, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.08), MUTheme.ControlRadius, 4dip, Max(0, (H - 40dip) / 2))
	MUNative.SetContentDescription(hit, T("rowActions") & " " & RowTitle(Key))
End Sub

Private Sub AddEditLayer (Parent As B4XView, Key As String, Column As Map, X As Int, W As Int, Y As Int, H As Int)
	Dim layer As B4XView = xui.CreatePanel("celledit")
	layer.Color = xui.Color_Transparent
	layer.Tag = Key & Chr(1) & Column.Get("id")
	Parent.AddView(layer, X, Y, W, H)
	MUNative.SetRipple2(layer, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.08), MUTheme.ControlRadius, 4dip, 4dip)
	Dim value As Object = model.GetValue(Key, Column.Get("id"))
	MUNative.SetContentDescription(layer, T("edit") & " " & Column.Get("title") & ", " & FormatValue(Column, value) & ", " & RowTitle(Key))
End Sub

'The value of the first visible column: the name that identifies the record for TalkBack.
Private Sub RowTitle (Key As String) As String
	For Each c As Map In model.Columns
		If c.Get("visible") Then Return FormatValue(c, model.GetValue(Key, c.Get("id")))
	Next
	Return Key
End Sub

'"Select Store redesign", plus ", selected" once it is: a screen reader needs the state.
Private Sub SelectDescription (Key As String) As String
	Dim d As String = T("selectRow") & " " & RowTitle(Key)
	If model.IsSelected(Key) Then d = d & ", " & T("selected")
	Return d
End Sub

Private Sub RowDescription (Key As String, Cols As List) As String
	Dim sb As StringBuilder
	sb.Initialize
	For Each c As Map In Cols
		Dim v As String = FormatValue(c, model.GetValue(Key, c.Get("id")))
		If v = "" Then Continue
		If sb.Length > 0 Then sb.Append(", ")
		sb.Append(c.Get("title")).Append(" ").Append(v)
	Next
	If model.IsSelected(Key) Then sb.Append(", ").Append(T("selected"))
	Return sb.ToString
End Sub

Private Sub StyleRow (Row As B4XView, Selected As Boolean)
	If cardsActive Then
		Dim fill As Int = MUTheme.GetColor(MUTheme.CARD)
		Dim border As Int = MUTheme.GetColor(MUTheme.BORDER)
		If Selected Then
			fill = BandColor
			border = MUTheme.GetColor(MUTheme.RING)
		End If
		Row.SetColorAndBorder(fill, 1dip, border, MUTheme.CardRadius)
	Else
		If Selected Then Row.Color = BandColor Else Row.Color = xui.Color_Transparent
	End If
End Sub

'The 20 dip box of a selection check (a circle when only one row can be chosen). It holds a hidden check icon.
Private Sub MakeCheck (Parent As B4XView, X As Int, Y As Int, Checked As Boolean) As B4XView
	Dim box As B4XView = xui.CreatePanel("")
	Parent.AddView(box, X, Y, 20dip, 20dip)
	Dim iv As ImageView
	iv.Initialize("")
	Dim icon As B4XView = iv
	box.AddView(icon, 2dip, 2dip, 16dip, 16dip)
	MUNative.SetDecorative(box)
	StyleCheck(box, B2I(Checked))
	Return box
End Sub

'State 0 empty, 1 checked, 2 some of them (the header check).
Private Sub StyleCheck (Box As B4XView, State As Int)
	Dim radius As Int = 4dip
	If mSelection = "single" Then radius = 10dip
	Dim icon As B4XView = Box.GetView(0)
	If State = 0 Then
		Box.SetColorAndBorder(xui.Color_Transparent, 1dip, MUTheme.GetColor(MUTheme.CONTROL), radius)
		icon.Visible = False
	Else
		Box.SetColorAndBorder(MUTheme.GetColor(MUTheme.PRIMARY), 1dip, MUTheme.GetColor(MUTheme.PRIMARY), radius)
		icon.Visible = True
		Dim name As String = "check"
		If State = 2 Then name = "minus"
		Dim bmp As B4XBitmap = MUIcons.Render(name, 16dip, MUTheme.GetColor(MUTheme.PRIMARY_FOREGROUND), 3)
		If bmp.IsInitialized Then icon.SetBitmap(bmp)
	End If
End Sub

Private Sub B2I (Value As Boolean) As Int
	If Value Then Return 1
	Return 0
End Sub

Private Sub StyleHeaderCheck
	If headerCheck.IsInitialized = False Then Return
	Dim selectedOnPage As Int = 0
	For Each key As String In pageKeys
		If model.IsSelected(key) Then selectedOnPage = selectedOnPage + 1
	Next
	Dim state As Int = 0
	If selectedOnPage > 0 Then state = 2
	If selectedOnPage = pageKeys.Size And selectedOnPage > 0 Then state = 1
	StyleCheck(headerCheck, state)
End Sub

'Restyles the rows after the selection changed, without drawing them again.
Private Sub RefreshSelection
	If mBuilt = False Then Return
	For Each key As String In pageKeys
		If rowViews.ContainsKey(key) Then
			Dim row As B4XView = rowViews.Get(key)
			Dim selected As Boolean = model.IsSelected(key)
			StyleRow(row, selected)
			'The names TalkBack reads follow the state too.
			If touchViews.ContainsKey(key) Then
				Dim touch As B4XView = touchViews.Get(key)
				MUNative.SetContentDescription(touch, RowDescription(key, VisibleColumns))
			End If
			If hitViews.ContainsKey(key) Then
				Dim hit As B4XView = hitViews.Get(key)
				MUNative.SetContentDescription(hit, SelectDescription(key))
			End If
			If stripViews.ContainsKey(key) Then
				Dim bar As B4XView = stripViews.Get(key)
				bar.Visible = selected
			End If
			If checkViews.ContainsKey(key) Then
				Dim box As B4XView = checkViews.Get(key)
				StyleCheck(box, B2I(selected))
			End If
		End If
	Next
	StyleHeaderCheck
	FreezeFocus(True)
	UpdateChrome
	FreezeFocus(False)
	RaiseList("SelectionChanged", model.SelectedKeys)
End Sub

Private Sub rowcheck_Click
	Dim v As B4XView = Sender
	Dim key As String = v.Tag
	SelectRow(key, Not(model.IsSelected(key)))
End Sub
#if B4J
Private Sub rowcheck_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then rowcheck_Click
End Sub
#end if

Private Sub headcheck_Click
	Dim all As Boolean = True
	For Each key As String In pageKeys
		If model.IsSelected(key) = False Then all = False
	Next
	SelectPage(Not(all))
End Sub
#if B4J
Private Sub headcheck_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then headcheck_Click
End Sub
#end if

Private Sub rowtouch_Click
	Dim v As B4XView = Sender
	Dim key As String = v.Tag
	RaiseKeyRow("RowClick", key, model.GetRow(key))
End Sub
#if B4J
Private Sub rowtouch_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then rowtouch_Click
End Sub
#end if

Private Sub rowaction_Click
	Dim v As B4XView = Sender
	menuKey = v.Tag
	rowMenu.Clear
	For Each a As Map In actions
		rowMenu.AddItem2(a.Get("text"), a.Get("icon"), a.Get("destructive"), disabledActions.ContainsKey(a.Get("id") & Chr(1) & menuKey) = False)
	Next
	rowMenu.Show(v)
End Sub
#if B4J
Private Sub rowaction_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then rowaction_Click
End Sub
#end if

Private Sub rowmenu_ItemClick (Index As Int, Text As String)
	Dim a As Map = actions.Get(Index)
	Raise2("ActionClick", a.Get("id"), menuKey)
End Sub

Private Sub celledit_Click
	Dim v As B4XView = Sender
	Dim parts() As String = Regex.Split(Chr(1), v.Tag)
	EditCell(parts(0), parts(1))
End Sub
#if B4J
Private Sub celledit_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then celledit_Click
End Sub
#end if

'Draws the value of one cell inside Parent, from X, W wide and H tall. Cards use it too (Compact True: left aligned).
Private Sub DrawCell (Parent As B4XView, Column As Map, Key As String, X As Int, Y As Int, W As Int, H As Int, Compact As Boolean)
	Dim id As String = Column.Get("id")
	Dim value As Object = model.GetValue(Key, id)
	Dim kind As String = Column.Get("kind")
	Dim editable As Boolean = Column.Get("editable")
	Dim pad As Int = 12dip
	If Compact Then pad = 0
	Dim gutter As Int = 0
	If editable And kind <> "boolean" Then gutter = 20dip
	Dim inner As Int = Max(1dip, W - 2 * pad - gutter)
	Dim align As String = "left"
	If Compact = False Then align = ColumnAlign(Column)
	Dim top As Int = 0
	Select kind
		Case "status"
			If value <> Null Then
				Dim badge As MUBadge
				badge.Initialize(Me, "")
				badge.Text = "" & value
				badge.Tone = ToneOf(Column, "" & value)
				badge.Surface = "card"
				Dim bw As Int = Min(inner, badge.PreferredWidth)
				Dim bx As Int = X + pad
				If align = "right" Then bx = X + pad + inner - bw
				If align = "center" Then bx = X + pad + (inner - bw) / 2
				badge.AddToParent(Parent, bx, Y + (H - 24dip) / 2, bw, 24dip)
			End If
		Case "progress"
			If value <> Null Then
				Dim pct As Double = value
				Dim labelW As Int = 40dip
				Dim trackW As Int = Max(24dip, inner - labelW - 8dip)
				Dim track As B4XView = xui.CreatePanel("")
				Parent.AddView(track, X + pad, Y + (H - 6dip) / 2, trackW, 6dip)
				track.SetColorAndBorder(MUTheme.Blend(MUTheme.GetColor(MUTheme.PRIMARY), MUTheme.GetColor(MUTheme.CARD), 0.18), 0, 0, 3dip)
				MUNative.SetDecorative(track)
				Dim fillW As Int = Max(0, Min(trackW, trackW * pct / 100))
				If fillW > 0 Then
					Dim fill As B4XView = xui.CreatePanel("")
					Parent.AddView(fill, X + pad, Y + (H - 6dip) / 2, fillW, 6dip)
					fill.SetColorAndBorder(MUTheme.GetColor(MUTheme.PRIMARY), 0, 0, 3dip)
					MUNative.SetDecorative(fill)
				End If
				Dim pv As B4XView = AddText(Parent, FormatValue(Column, value), X + pad + trackW + 8dip, Y, labelW, H, "right", 13, 400, MUTheme.MUTED_FOREGROUND)
				MUNative.SetTabularFigures(pv)
			End If
		Case "boolean"
			DrawBoolean(Parent, Column, X, Y, W, H, value, editable, Compact)
		Case "databar"
			If value <> Null Then
				Dim bn As Double = value
				Dim barLow As Double = Column.GetDefault("barMin", 0)
				Dim barHigh As Double = Column.GetDefault("barMax", 0)
				If barHigh <= barLow Then barHigh = Max(barLow + 0.0000001, model.Aggregate(Column.Get("id"), "max"))
				Dim frac As Double = Max(0, Min(1, (bn - barLow) / (barHigh - barLow)))
				Dim toneName As String = Column.GetDefault("barTone", "default")
				Dim barTone As Int = MUTheme.GetColor(MUTheme.PRIMARY)
				Select toneName
					Case "success"
						barTone = MUTheme.GetColor(MUTheme.SUCCESS)
					Case "info"
						barTone = MUTheme.GetColor(MUTheme.INFO)
					Case "warning"
						barTone = MUTheme.GetColor(MUTheme.WARNING)
					Case "destructive"
						barTone = MUTheme.GetColor(MUTheme.DESTRUCTIVE)
				End Select
				Dim fillWidth As Int = Max(0, Round((W - 2 * pad) * frac))
				If fillWidth > 0 Then
					Dim dataFill As B4XView = xui.CreatePanel("")
					Parent.AddView(dataFill, X + pad, Y + 4dip, fillWidth, Max(1dip, H - 8dip))
					dataFill.SetColorAndBorder(MUTheme.Blend(barTone, MUTheme.GetColor(MUTheme.CARD), 0.22), 0, 0, 4dip)
					MUNative.SetDecorative(dataFill)
				End If
				Dim dv As B4XView = AddText(Parent, FormatValue(Column, value), X + pad + 8dip, Y, Max(1dip, W - 2 * pad - 16dip), H, "left", 14, 500, MUTheme.FOREGROUND)
				MUNative.SetTabularFigures(dv)
			End If
		Case "trend"
			If value <> Null Then
				Dim spark As MUSparkline
				spark.Initialize(Me, "")
				Dim sparkKind As String = Column.GetDefault("sparkKind", "area")
				Dim sparkTone As String = Column.GetDefault("sparkTone", "auto")
				spark.AddToParent(Parent, X + pad, Y + (H - 32dip) / 2, Max(24dip, Min(inner, 120dip)), 32dip)
				spark.Kind = sparkKind
				spark.Tone = sparkTone
				spark.Decorative = True
				Dim numbers As List = value
				Dim values(numbers.Size) As Double
				For i = 0 To numbers.Size - 1
					values(i) = numbers.Get(i)
				Next
				spark.SetValues(values)
				sparks.Add(spark)
			End If
		Case "person"
			If value <> Null Then
				Dim av As MUAvatar
				av.Initialize(Me, "")
				av.Name = "" & value
				av.AddToParent(Parent, X + pad, Y + (H - 32dip) / 2, 32dip, 32dip)
				AddText(Parent, "" & value, X + pad + 32dip + 10dip, Y, Max(1dip, inner - 42dip), H, "left", 14, 400, MUTheme.FOREGROUND)
			End If
		Case Else
			Dim shown As String = FormatValue(Column, value)
			Dim tv As B4XView = AddText(Parent, shown, X + pad, Y, inner, H, align, 14, 400, MUTheme.FOREGROUND)
			If kind = "number" Or kind = "currency" Or kind = "date" Then MUNative.SetTabularFigures(tv)
	End Select
	If gutter > 0 And Compact = False Then
		AddIcon(Parent, "pencil", X + W - pad - 14dip, Y + (H - 14dip) / 2, 14dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND))
	End If
End Sub

'A boolean is a check mark (or a dash); an editable one is a switch that flips with a tap.
Private Sub DrawBoolean (Parent As B4XView, Column As Map, X As Int, Y As Int, W As Int, H As Int, Value As Object, Editable As Boolean, Left As Boolean)
	Dim on As Boolean = False
	If Value <> Null Then on = Value
	Dim cx As Int = X + W / 2
	If Left Then cx = X + 10dip
	If Editable Then
		Dim trackW As Int = 36dip
		Dim trackH As Int = 20dip
		Dim tx As Int = cx - trackW / 2
		If Left Then tx = X
		Dim track As B4XView = xui.CreatePanel("")
		Parent.AddView(track, tx, Y + (H - trackH) / 2, trackW, trackH)
		Dim fill As Int = MUTheme.GetColor(MUTheme.CONTROL)
		If on Then fill = MUTheme.GetColor(MUTheme.PRIMARY)
		track.SetColorAndBorder(fill, 0, 0, trackH / 2)
		MUNative.SetDecorative(track)
		Dim thumb As B4XView = xui.CreatePanel("")
		Dim tl As Int = 2dip
		If on Then tl = trackW - 2dip - 16dip
		track.AddView(thumb, tl, 2dip, 16dip, 16dip)
		thumb.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 0, 0, 8dip)
	Else If on Then
		If Left Then cx = X + 9dip
		AddIcon(Parent, "check", cx - 9dip, Y + (H - 18dip) / 2, 18dip, MUTheme.GetColor(MUTheme.FOREGROUND))
	Else
		If Left Then cx = X + 7dip
		AddIcon(Parent, "minus", cx - 7dip, Y + (H - 14dip) / 2, 14dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND))
	End If
End Sub

Private Sub ToneOf (Column As Map, Value As String) As String
	Dim tones As Object = Column.Get("tones")
	If tones <> Null Then
		Dim m As Map = tones
		If m.ContainsKey(Value) Then
			Dim tone As String = m.Get(Value)
			If tone = "danger" Then tone = "destructive"
			Return tone
		End If
	End If
	Return "neutral"
End Sub

Private Sub AddText (Parent As B4XView, Text As String, X As Int, Y As Int, W As Int, H As Int, Align As String, Size As Float, Weight As Int, Role As Int) As B4XView
	Dim l As Label
	l.Initialize("")
	Dim v As B4XView = l
	v.Text = Text
	v.Font = MUTheme.Font(Size, Weight)
	v.TextColor = MUTheme.GetColor(Role)
	If Align = "right" Then
		v.SetTextAlignment("CENTER", "RIGHT")
	Else If Align = "center" Then
		v.SetTextAlignment("CENTER", "CENTER")
	Else
		v.SetTextAlignment("CENTER", "LEFT")
	End If
	MUNative.SetSingleLineEllipsis(v)
	Parent.AddView(v, X, Y, W, H)
	Return v
End Sub

Private Sub AddIcon (Parent As B4XView, Name As String, X As Int, Y As Int, Size As Int, Color As Int) As B4XView
	Dim iv As ImageView
	iv.Initialize("")
	Dim v As B4XView = iv
	Parent.AddView(v, X, Y, Size, Size)
	Dim bmp As B4XBitmap = MUIcons.Render(Name, Size, Color, 2)
	If bmp.IsInitialized Then v.SetBitmap(bmp)
	MUNative.SetDecorative(v)
	Return v
End Sub

'The text of a value the way the table shows it (and TalkBack reads it).
Private Sub FormatValue (Column As Map, Value As Object) As String
	If Value = Null Then Return ""
	Dim kind As String = Column.Get("kind")
	Select kind
		Case "number"
			Dim n1 As Double = Value
			Return NumberFormat2(n1, 1, 2, 0, True)
		Case "currency"
			Dim n2 As Double = Value
			Dim sign As String = ""
			If n2 < 0 Then sign = "-"
			Return sign & Column.Get("symbol") & NumberFormat2(Abs(n2), 1, 2, 2, True)
		Case "progress"
			Dim n3 As Double = Value
			Return NumberFormat2(n3, 1, 1, 0, False) & "%"
		Case "databar"
			Dim n4 As Double = Value
			Dim places As Int = Column.GetDefault("barDecimals", 1)
			Return NumberFormat2(n4, 1, places, places, False) & Column.GetDefault("barSuffix", "")
		Case "date"
			Dim ticks As Long = Value
			Return FormatDate(ticks)
		Case "boolean"
			Dim b As Boolean = Value
			If b Then Return T("yes")
			Return T("no")
		Case "trend"
			Dim points As List = Value
			If points.Size = 0 Then Return ""
			Dim first As Double = points.Get(0)
			Dim last As Double = points.Get(points.Size - 1)
			Dim text As String = NumberFormat2(first, 1, 2, 0, False) & " " & T("trendTo") & " " & NumberFormat2(last, 1, 2, 0, False)
			If first <> 0 Then
				Dim change As Double = (last - first) / Abs(first) * 100
				Dim signText As String = ""
				If change > 0 Then signText = "+"
				text = text & ", " & signText & NumberFormat2(change, 1, 1, 0, False) & "%"
			End If
			Return text
	End Select
	Return "" & Value
End Sub

'The date written the way the device does it ("Nov 28, 2026").
Private Sub FormatDate (Ticks As Long) As String
	If dateFormat.IsInitialized = False Then
		Dim formats As JavaObject
		formats.InitializeStatic("java.text.DateFormat")
		dateFormat = formats.RunMethodJO("getDateInstance", Array(2))
	End If
	Dim d As JavaObject
	d.InitializeNewInstance("java.util.Date", Array(Ticks))
	Return dateFormat.RunMethod("format", Array(d))
End Sub

'-------------------------------------------------------------------------------------------------
' Cards, empty and loading states
'-------------------------------------------------------------------------------------------------

'Every record as a card: the first column is the title and the others are label and value pairs.
Private Sub RenderCards
	Dim cols As List = VisibleColumns
	vs.Initialize(100dip, False)
	MUNative.SetFocusable(vs.View, False)
	MUNative.SetNestedScrolling(vs.View, True)
	stage.AddView(vs.View, 0, 0, stage.Width, stage.Height)
	Dim w As Int = stage.Width
	Dim margin As Int = 0
	Dim cardW As Int = w
	Dim twoColumns As Boolean = cardW >= 320dip
	Dim y As Int = 4dip
	Dim lastGroup As String = "<none>"
	For Each key As String In pageKeys
		If model.GroupColumn <> "" Then
			Dim groupValue As Object = model.GetValue(key, model.GroupColumn)
			Dim groupText As String = ""
			If groupValue <> Null Then groupText = "" & groupValue
			If groupText <> lastGroup Then
				AddGroupBand(vs.Panel, groupText, y, w)
				y = y + GroupHeight + 6dip
				lastGroup = groupText
			End If
		End If
		Dim h As Int = BuildCard(vs.Panel, key, margin, y, cardW, cols, twoColumns)
		y = y + h + 8dip
	Next
	vs.Panel.Height = y + 4dip
	vs.Panel.Width = w
	vs.Panel.Color = xui.Color_Transparent
End Sub

Private Sub BuildCard (Parent As B4XView, Key As String, X As Int, Y As Int, W As Int, Cols As List, Two As Boolean) As Int
	Dim pad As Int = 14dip
	Dim titleH As Int = 48dip
	Dim fieldH As Int = 48dip
	Dim fields As Int = Max(0, Cols.Size - 1)
	Dim perRow As Int = 1
	If Two Then perRow = 2
	Dim rowsCount As Int = Ceil(fields / perRow)
	Dim h As Int = titleH + rowsCount * fieldH
	If rowsCount > 0 Then h = h + 10dip
	Dim card As B4XView = xui.CreatePanel("")
	Parent.AddView(card, X, Y, W, h)
	rowViews.Put(Key, card)
	StyleRow(card, model.IsSelected(Key))
	Dim left As Int = pad
	If mSelection <> "none" Then
		Dim box As B4XView = MakeCheck(card, pad, (titleH - 20dip) / 2, False)
		checkViews.Put(Key, box)
		StyleCheck(box, B2I(model.IsSelected(Key)))
		left = pad + 20dip + 12dip
	End If
	Dim right As Int = W - pad
	If actions.Size > 0 Then right = W - 48dip
	Dim first As Map = Cols.Get(0)
	AddText(card, FormatValue(first, model.GetValue(Key, first.Get("id"))), left, 0, Max(1dip, right - left), titleH, "left", 16, 600, MUTheme.FOREGROUND)
	Dim colGap As Int = 0
	If Two Then colGap = 12dip
	Dim colWidth As Int = (W - 2 * pad - colGap) / perRow
	Dim editable As List
	editable.Initialize
	For i = 1 To Cols.Size - 1
		Dim c As Map = Cols.Get(i)
		Dim slot As Int = i - 1
		Dim cx As Int = pad + (slot Mod perRow) * (colWidth + colGap)
		Dim cy As Int = titleH + Floor(slot / perRow) * fieldH
		AddText(card, c.Get("title"), cx, cy, colWidth, 18dip, "left", 12, 500, MUTheme.MUTED_FOREGROUND)
		DrawCell(card, c, Key, cx, cy + 18dip, colWidth, 28dip, True)
		If c.Get("editable") Then editable.Add(CreateMap("column": c, "x": cx, "w": colWidth, "y": cy))
	Next
	Dim touch As B4XView = xui.CreatePanel("rowtouch")
	touch.Color = xui.Color_Transparent
	touch.Tag = Key
	touchViews.Put(Key, touch)
	card.AddView(touch, 0, 0, W, h)
	MUNative.SetRipple(touch, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.06), MUTheme.CardRadius, 0)
	MUNative.SetContentDescription(touch, RowDescription(Key, Cols))
	For Each item As Map In editable
		Dim ec As Map = item.Get("column")
		AddEditLayer(card, Key, ec, item.Get("x"), item.Get("w"), item.Get("y") + 18dip, 30dip)
	Next
	If mSelection <> "none" Then
		Dim hit As B4XView = xui.CreatePanel("rowcheck")
		hit.Color = xui.Color_Transparent
		hit.Tag = Key
		hitViews.Put(Key, hit)
		card.AddView(hit, 0, 0, left, titleH)
		MUNative.SetRipple(hit, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.08), 0, 0)
		MUNative.SetContentDescription(hit, SelectDescription(Key))
	End If
	If actions.Size > 0 Then AddActionButton(card, Key, W - 48dip, 0, 48dip, titleH)
	Return h
End Sub

Private Sub RenderEmpty
	Dim hasData As Boolean = model.TotalCount > 0
	Dim box As B4XView = xui.CreatePanel("")
	stage.AddView(box, 0, 0, stage.Width, stage.Height)
	box.Color = xui.Color_Transparent
	Dim w As Int = stage.Width
	Dim contentH As Int = 32dip + 12dip + 24dip + 4dip + 40dip
	If hasData Then contentH = contentH + 16dip + 40dip
	Dim y As Int = Max(8dip, (stage.Height - contentH) / 2)
	Dim iconName As String = "list"
	If hasData Then iconName = "search"
	AddIcon(box, iconName, (w - 32dip) / 2, y, 32dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND))
	y = y + 32dip + 12dip
	Dim title As String = T("noData")
	Dim text As String = T("noDataText")
	If hasData Then
		title = T("noResults")
		text = T("noResultsText")
	End If
	Dim tv As B4XView = AddText(box, title, 16dip, y, w - 32dip, 24dip, "center", 16, 600, MUTheme.FOREGROUND)
	MUNative.SetHeading(tv, True)
	y = y + 24dip + 4dip
	Dim dv As B4XView = AddText(box, text, 16dip, y, w - 32dip, 40dip, "center", 14, 400, MUTheme.MUTED_FOREGROUND)
	dv.SetTextAlignment("TOP", "CENTER")
	MUNative.SetMaxLines(dv, 2)
	If hasData Then
		y = y + 40dip + 16dip
		Dim clearButton As MUButton
		clearButton.Initialize(Me, "emptyclear")
		clearButton.Text = T("clearFilters")
		clearButton.Variant = "outline"
		clearButton.Size = "sm"
		clearButton.AddToParent(box, (w - 160dip) / 2, y, 160dip, 40dip)
	End If
End Sub

Private Sub emptyclear_Click
	ClearFilters
	searchInput.Text = ""
End Sub
#if B4J
Private Sub emptyclear_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then emptyclear_Click
End Sub
#end if

'Animated placeholders while Loading is True.
Private Sub RenderSkeleton
	Dim w As Int = stage.Width
	Dim rowH As Int = RowHeight
	Dim count As Int = Max(3, Min(8, stage.Height / rowH - 1))
	Dim y As Int = 0
	If cardsActive = False Then
		Dim head As B4XView = xui.CreatePanel("")
		stage.AddView(head, 1dip, 1dip, w - 2dip, HeaderHeight)
		head.Color = BandColor
		y = HeaderHeight + 1dip
	End If
	For i = 1 To count
		Dim a As MUSkeleton
		a.Initialize(Me, "")
		a.Shape = "text"
		a.AddToParent(stage, 16dip, y + (rowH - 16dip) / 2, w * 0.28, 16dip)
		Dim b As MUSkeleton
		b.Initialize(Me, "")
		b.Shape = "text"
		b.AddToParent(stage, w * 0.40, y + (rowH - 16dip) / 2, w * 0.2, 16dip)
		Dim c As MUSkeleton
		c.Initialize(Me, "")
		c.Shape = "text"
		c.AddToParent(stage, w * 0.70, y + (rowH - 16dip) / 2, w * 0.14, 16dip)
		skeletons.Add(a)
		skeletons.Add(b)
		skeletons.Add(c)
		y = y + rowH
	Next
	MUNative.Announce(stage, MUTheme.GetLoadingText)
End Sub

'-------------------------------------------------------------------------------------------------
' Filters sheet: one control per column
'-------------------------------------------------------------------------------------------------

'Opens the filters of the columns: text contains, a choice for statuses and booleans, a range for numbers and dates.
Public Sub ShowFilters
	If mBuilt = False Or mLoading Or sheet.IsOpen Or IsCardOpen Then Return
	CloseOverlays
	Dim root As B4XView = FindOverlayRoot
	Dim cols As List
	cols.Initialize
	For Each vc As Map In VisibleColumns
		If vc.Get("kind") <> "trend" Then cols.Add(vc)
	Next
	filterControls.Initialize
	openSelects.Clear
	Dim blockH As Int = 70dip
	Dim footerH As Int = 64dip
	Dim bodyH As Int = cols.Size * blockH
	Dim content As B4XView = OpenCard(root, T("filters"), bodyH + footerH, 0.55)
	Dim viewH As Int = Max(60dip, content.Height - footerH)
	Dim fsv As MUScrollBox
	fsv.Initialize(bodyH, False)
	MUNative.SetFocusable(fsv.View, False)
	content.AddView(fsv.View, 0, 0, content.Width, viewH)
	fsv.Panel.Height = Max(bodyH, viewH)
	fsv.Panel.Color = xui.Color_Transparent
	Dim cw As Int = content.Width
	Dim y As Int = 0
	For Each c As Map In cols
		BuildFilterBlock(fsv.Panel, c, y, cw, root)
		y = y + blockH
	Next
	filterError = AddText(content, "", 0, viewH + 2dip, cw, 20dip, "left", 13, 400, MUTheme.DESTRUCTIVE_TEXT)
	Dim clearButton As MUButton
	clearButton.Initialize(Me, "filterclear")
	clearButton.Text = T("clear")
	clearButton.Variant = "outline"
	clearButton.AddToParent(content, 0, viewH + 22dip, (cw - 8dip) / 2, 40dip)
	Dim applyButton As MUButton
	applyButton.Initialize(Me, "filterapply")
	applyButton.Text = T("apply")
	applyButton.AddToParent(content, (cw - 8dip) / 2 + 8dip, viewH + 22dip, (cw - 8dip) / 2, 40dip)
End Sub

Private Sub BuildFilterBlock (Parent As B4XView, Column As Map, Y As Int, W As Int, Root As B4XView)
	Dim id As String = Column.Get("id")
	Dim kind As String = Column.Get("kind")
	AddText(Parent, Column.Get("title"), 0, Y, W, 20dip, "left", 13, 500, MUTheme.FOREGROUND)
	Dim top As Int = Y + 24dip
	Dim half As Int = (W - 8dip) / 2
	Select kind
		Case "status", "boolean"
			Dim choices As List
			choices.Initialize
			choices.Add(T("any"))
			If kind = "boolean" Then
				choices.Add(T("yes"))
				choices.Add(T("no"))
			Else
				choices.AddAll(StatusOptions(Column))
			End If
			Dim sel As MUSelect
			sel.Initialize(Me, "filtersel")
			sel.SetItems2(choices)
			sel.AddToParent(Parent, 0, top, W, 40dip)
			sel.OverlayRoot = Root
			sel.ContentDescription = Column.Get("title")
			Dim current As Object = RuleValue(id, "equals")
			Dim index As Int = 0
			If current <> Null Then
				If kind = "boolean" Then
					Dim flag As Boolean = current
					If flag Then index = 1 Else index = 2
				Else
					index = choices.IndexOf("" & current)
					If index < 0 Then index = 0
				End If
			End If
			sel.SelectedIndex = index
			openSelects.Add(sel)
			filterControls.Put(id, Array As Object(sel))
		Case "number", "currency", "progress", "date", "databar"
			Dim lowHint As String = T("min")
			Dim highHint As String = T("max")
			If kind = "date" Then
				lowHint = T("from")
				highHint = T("to")
			End If
			Dim lo As MUInput
			lo.Initialize(Me, "filterinput")
			lo.AddToParent(Parent, 0, top, half, 40dip)
			lo.Hint = lowHint
			lo.ContentDescription = Column.Get("title") & " " & lowHint
			Dim hi As MUInput
			hi.Initialize(Me, "filterinput")
			hi.AddToParent(Parent, half + 8dip, top, half, 40dip)
			hi.Hint = highHint
			hi.ContentDescription = Column.Get("title") & " " & highHint
			If kind <> "date" Then
				lo.SetNumberKind(True, True)
				hi.SetNumberKind(True, True)
			End If
			Dim low As Object = RuleValue(id, "ge")
			Dim high As Object = RuleValue(id, "le")
			Dim between As Object = RuleValue(id, "between")
			If between <> Null Then
				Dim pair As List = between
				low = pair.Get(0)
				high = pair.Get(1)
			End If
			If low <> Null Then lo.Text = FilterText(Column, low)
			If high <> Null Then hi.Text = FilterText(Column, high)
			filterControls.Put(id, Array As Object(lo, hi))
		Case Else
			Dim inp As MUInput
			inp.Initialize(Me, "filterinput")
			inp.AddToParent(Parent, 0, top, W, 40dip)
			inp.Hint = T("contains")
			inp.ContentDescription = Column.Get("title")
			Dim cur As Object = RuleValue(id, "contains")
			If cur <> Null Then inp.Text = "" & cur
			filterControls.Put(id, Array As Object(inp))
	End Select
End Sub

'Value of one condition of the query, or Null.
Private Sub RuleValue (ColumnId As String, Op As String) As Object
	If model.Filters.ContainsKey(ColumnId) = False Then Return Null
	Dim ops As Map = model.Filters.Get(ColumnId)
	Return ops.GetDefault(Op, Null)
End Sub

Private Sub FilterText (Column As Map, Value As Object) As String
	If Column.Get("kind") = "date" Then
		Dim ticks As Long = Value
		Return IsoDate(ticks)
	End If
	Dim n As Double = Value
	Return NumberFormat2(n, 1, 6, 0, False)
End Sub

Private Sub StatusOptions (Column As Map) As List
	Dim result As List
	result.Initialize
	If Column.Get("options") <> Null Then
		Dim given As List = Column.Get("options")
		For Each o As Object In given
			result.Add("" & o)
		Next
	Else
		For Each o As Object In model.DistinctValues(Column.Get("id"), 100)
			result.Add("" & o)
		Next
	End If
	Return result
End Sub

Private Sub filterinput_EnterPressed
	filterapply_Click
End Sub

Private Sub filterclear_Click
	model.ClearFilters
	searchInput.Text = ""
	mPage = 1
	CloseCard
	Changed
End Sub
#if B4J
Private Sub filterclear_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then filterclear_Click
End Sub
#end if

Private Sub filterapply_Click
	Dim rules As List
	rules.Initialize
	'Conditions on columns that have no control here (hidden columns) stay as they are.
	For Each r As Map In model.GetRules
		If filterControls.ContainsKey(r.Get("column")) = False Then rules.Add(r)
	Next
	For Each c As Map In VisibleColumns
		Dim id As String = c.Get("id")
		Dim kind As String = c.Get("kind")
		Dim title As String = c.Get("title")
		If filterControls.ContainsKey(id) = False Then Continue
		Dim controls() As Object = filterControls.Get(id)
		Select kind
			Case "status"
				Dim statusSelect As MUSelect = controls(0)
				If statusSelect.SelectedIndex > 0 Then rules.Add(CreateMap("column": id, "op": "equals", "value": statusSelect.Value))
			Case "boolean"
				Dim flagSelect As MUSelect = controls(0)
				If flagSelect.SelectedIndex = 1 Then rules.Add(CreateMap("column": id, "op": "equals", "value": True))
				If flagSelect.SelectedIndex = 2 Then rules.Add(CreateMap("column": id, "op": "equals", "value": False))
			Case "number", "currency", "progress", "date", "databar"
				Dim lo As MUInput = controls(0)
				Dim hi As MUInput = controls(1)
				Dim lowValue As Object = ParseBound(kind, lo.Text.Trim, False)
				Dim highValue As Object = ParseBound(kind, hi.Text.Trim, True)
				If lowValue Is String Or highValue Is String Then
					Dim problem As String = T("invalidNumber")
					If kind = "date" Then problem = T("invalidDate")
					FilterProblem(title & ": " & problem)
					Return
				End If
				If lowValue <> Null Then rules.Add(CreateMap("column": id, "op": "ge", "value": lowValue))
				If highValue <> Null Then rules.Add(CreateMap("column": id, "op": "le", "value": highValue))
			Case Else
				Dim inp As MUInput = controls(0)
				If inp.Text.Trim <> "" Then rules.Add(CreateMap("column": id, "op": "contains", "value": inp.Text.Trim))
		End Select
	Next
	If model.SetRules(rules, True) = False Then
		FilterProblem(model.LastError)
		Return
	End If
	mPage = 1
	CloseCard
	Changed
End Sub
#if B4J
Private Sub filterapply_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then filterapply_Click
End Sub
#end if

Private Sub FilterProblem (Message As String)
	If filterError.IsInitialized Then filterError.Text = Message
	MUNative.Announce(filterError, Message)
End Sub

'Null for an empty box, the text "invalid" for a value that cannot be read, or the number (the day, for dates).
Private Sub ParseBound (Kind As String, Text As String, EndOfDay As Boolean) As Object
	If Text = "" Then Return Null
	If Kind = "date" Then
		Dim ticks As Long = ParseDate(Text)
		If ticks < 0 Then Return "invalid"
		If EndOfDay Then ticks = ticks + DateTime.TicksPerDay - 1
		Return ticks
	End If
	If IsNumber(Text) = False Then Return "invalid"
	Dim n As Double = Text
	Return n
End Sub

'Ticks of a date written as yyyy-mm-dd, or -1.
Private Sub ParseDate (Text As String) As Long
	Dim old As String = DateTime.DateFormat
	Dim result As Long = -1
	Try
		DateTime.DateFormat = "yyyy-MM-dd"
		result = DateTime.DateParse(Text)
	Catch
		result = -1
	End Try
	DateTime.DateFormat = old
	Return result
End Sub

Private Sub IsoDate (Ticks As Long) As String
	Dim old As String = DateTime.DateFormat
	DateTime.DateFormat = "yyyy-MM-dd"
	Dim s As String = DateTime.Date(Ticks)
	DateTime.DateFormat = old
	Return s
End Sub

'-------------------------------------------------------------------------------------------------
' Options sheet: view, density, rows per page and columns
'-------------------------------------------------------------------------------------------------

Public Sub ShowOptions
	If mBuilt = False Or sheet.IsOpen Then Return
	CloseOverlays
	Dim root As B4XView = FindOverlayRoot
	openSelects.Clear
	relays.Clear
	columnChecks.Clear
	Dim cols As List = model.Columns
	Dim tabsH As Int = 78dip
	Dim bodyH As Int = 3 * tabsH + 28dip + cols.Size * 44dip + 8dip
	Dim footerH As Int = 56dip
	Dim content As B4XView = sheet.Show(root, T("options"), Min(bodyH + footerH, root.Height * 0.7))
	Dim viewH As Int = Max(60dip, content.Height - footerH)
	Dim osv As MUScrollBox
	osv.Initialize(bodyH, False)
	MUNative.SetFocusable(osv.View, False)
	content.AddView(osv.View, 0, 0, content.Width, viewH)
	osv.Panel.Height = Max(bodyH, viewH)
	osv.Panel.Color = xui.Color_Transparent
	Dim cw As Int = content.Width
	Dim y As Int = 0
	AddText(osv.Panel, T("view"), 0, y, cw, 20dip, "left", 13, 500, MUTheme.FOREGROUND)
	Dim viewTabs As MUTabs
	viewTabs.Initialize(Me, "optview")
	viewTabs.Items = T("auto") & "|" & T("table") & "|" & T("cards")
	viewTabs.AddToParent(osv.Panel, 0, y + 24dip, cw, 40dip)
	Select mViewMode
		Case "table"
			viewTabs.SelectedIndex = 1
		Case "cards"
			viewTabs.SelectedIndex = 2
		Case Else
			viewTabs.SelectedIndex = 0
	End Select
	y = y + tabsH
	AddText(osv.Panel, T("density"), 0, y, cw, 20dip, "left", 13, 500, MUTheme.FOREGROUND)
	Dim densityTabs As MUTabs
	densityTabs.Initialize(Me, "optdens")
	densityTabs.Items = T("comfortable") & "|" & T("compact")
	densityTabs.AddToParent(osv.Panel, 0, y + 24dip, cw, 40dip)
	If mDensity = "compact" Then densityTabs.SelectedIndex = 1 Else densityTabs.SelectedIndex = 0
	y = y + tabsH
	AddText(osv.Panel, T("rowsPerPage"), 0, y, cw, 20dip, "left", 13, 500, MUTheme.FOREGROUND)
	Dim rowTabs As MUTabs
	rowTabs.Initialize(Me, "optrows")
	rowTabs.Items = "10|20|50"
	rowTabs.AddToParent(osv.Panel, 0, y + 24dip, cw, 40dip)
	Select mPageSize
		Case 10
			rowTabs.SelectedIndex = 0
		Case 20
			rowTabs.SelectedIndex = 1
		Case 50
			rowTabs.SelectedIndex = 2
		Case Else
			rowTabs.SelectedIndex = -1
	End Select
	y = y + tabsH
	AddText(osv.Panel, T("columns"), 0, y, cw, 20dip, "left", 13, 500, MUTheme.FOREGROUND)
	y = y + 28dip
	For Each c As Map In cols
		Dim relay As MUTableRelay
		relay.Initialize(Me, c.Get("id"))
		relays.Add(relay)
		Dim check As MUCheckbox
		check.Initialize(relay, "cb")
		check.Text = c.Get("title")
		check.Checked = c.Get("visible")
		check.AddToParent(osv.Panel, 0, y, cw, 44dip)
		columnChecks.Put(c.Get("id"), check)
		y = y + 44dip
	Next
	Dim half As Int = (cw - 8dip) / 2
	Dim exportButton As MUButton
	exportButton.Initialize(Me, "optexport")
	exportButton.Text = T("export")
	exportButton.Icon = "download"
	exportButton.Variant = "outline"
	exportButton.AddToParent(content, 0, viewH + 8dip, half, 40dip)
	Dim resetButton As MUButton
	resetButton.Initialize(Me, "optreset")
	resetButton.Text = T("reset")
	resetButton.Variant = "ghost"
	resetButton.AddToParent(content, half + 8dip, viewH + 8dip, half, 40dip)
End Sub

Private Sub optview_SelectionChanged (Index As Int)
	Select Index
		Case 1
			mViewMode = "table"
		Case 2
			mViewMode = "cards"
		Case Else
			mViewMode = "auto"
	End Select
	RenderAll
End Sub

Private Sub optdens_SelectionChanged (Index As Int)
	If Index = 1 Then mDensity = "compact" Else mDensity = "comfortable"
	RenderAll
End Sub

Private Sub optrows_SelectionChanged (Index As Int)
	Select Index
		Case 1
			mPageSize = 20
		Case 2
			mPageSize = 50
		Case Else
			mPageSize = 10
	End Select
	mPage = 1
	RenderAll
End Sub

'A column checkbox of the options sheet changed (through MUTableRelay).
Public Sub RelayChanged (Id As String, Value As Boolean)
	If SetColumnVisible(Id, Value) = False Then
		'The last visible column cannot be hidden: the box goes back to its real state.
		MUNative.Announce(mBase, LastError)
		If columnChecks.ContainsKey(Id) Then
			Dim box As MUCheckbox = columnChecks.Get(Id)
			box.Checked = True
		End If
	End If
End Sub

Private Sub optexport_Click
	Raise1("ExportRequested", model.ExportCsv(False))
End Sub
#if B4J
Private Sub optexport_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then optexport_Click
End Sub
#end if

Private Sub optreset_Click
	model.ClearFilters
	model.ClearSort
	searchInput.Text = ""
	mPage = 1
	sheet.Dismiss
	Changed
End Sub
#if B4J
Private Sub optreset_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then optreset_Click
End Sub
#end if

Private Sub sheet_Closed
	'A new sheet may already be open (Dismiss raises Closed after its animation).
	If sheet.IsOpen Then Return
	openSelects.Clear
End Sub

'-------------------------------------------------------------------------------------------------
' Editing
'-------------------------------------------------------------------------------------------------

'Opens the editor of one cell (a switch flips at once). The column must be editable (SetEditable). The change is
'checked, applied and raised in CellEdited. Returns False when the cell cannot be edited.
Public Sub EditCell (Key As String, ColumnId As String) As Boolean
	If mBuilt = False Or sheet.IsOpen Or IsCardOpen Then Return False
	If model.HasColumn(ColumnId) = False Then Return Fail("Unknown column: " & ColumnId)
	Dim column As Map = model.GetColumn(ColumnId)
	If column.Get("editable") = False Then Return Fail("The column is not editable: " & ColumnId)
	If model.GetRow(Key).Size = 0 Then Return Fail("Unknown record: " & Key)
	Dim kind As String = column.Get("kind")
	Dim value As Object = model.GetValue(Key, ColumnId)
	If kind = "boolean" Then
		Dim current As Boolean = False
		If value <> Null Then current = value
		Return UpdateCell(Key, ColumnId, Not(current))
	End If
	CloseOverlays
	editKey = Key
	editColumn = ColumnId
	Dim root As B4XView = FindOverlayRoot
	Dim cw As Int = root.Width - 32dip
	Dim controlH As Int = 40dip
	If kind = "date" Then
		editCalendar.Initialize(Me, "editcal")
		controlH = editCalendar.PreferredHeight(cw)
	End If
	Dim contentH As Int = 22dip + controlH + 28dip + 48dip
	Dim maxShare As Float = 0.55
	If kind = "date" Then maxShare = 0.92
	Dim content As B4XView = OpenCard(root, T("edit") & " " & column.Get("title"), contentH, maxShare)
	cw = content.Width
	AddText(content, RowTitle(Key), 0, 0, cw, 20dip, "left", 13, 400, MUTheme.MUTED_FOREGROUND)
	openSelects.Clear
	Select kind
		Case "status"
			Dim choices As List = StatusOptions(column)
			If value <> Null And choices.IndexOf("" & value) < 0 Then choices.Add("" & value)
			editSelect.Initialize(Me, "editsel")
			editSelect.SetItems2(choices)
			editSelect.AddToParent(content, 0, 24dip, cw, 40dip)
			editSelect.OverlayRoot = root
			editSelect.ContentDescription = column.Get("title")
			If value <> Null Then editSelect.SelectedIndex = choices.IndexOf("" & value)
			openSelects.Add(editSelect)
		Case "date"
			editCalendar.AddToParent(content, 0, 24dip, cw, controlH)
			editDate = DateTime.Now
			If value <> Null Then
				Dim ticks As Long = value
				editDate = ticks
			End If
			editCalendar.SetDate(editDate)
		Case Else
			editInput.Initialize(Me, "editinput")
			editInput.AddToParent(content, 0, 24dip, cw, 40dip)
			editInput.Hint = column.Get("title")
			editInput.ContentDescription = column.Get("title")
			If kind = "number" Or kind = "currency" Or kind = "progress" Or kind = "databar" Then editInput.SetNumberKind(True, True)
			If value <> Null Then
				If kind = "number" Or kind = "currency" Or kind = "progress" Or kind = "databar" Then
					Dim n As Double = value
					editInput.Text = NumberFormat2(n, 1, 6, 0, False)
				Else
					editInput.Text = "" & value
				End If
			End If
	End Select
	editError = AddText(content, "", 0, 24dip + controlH + 4dip, cw, 20dip, "left", 13, 400, MUTheme.DESTRUCTIVE_TEXT)
	Dim buttonsTop As Int = 24dip + controlH + 28dip
	Dim cancelButton As MUButton
	cancelButton.Initialize(Me, "editcancel")
	cancelButton.Text = T("cancel")
	cancelButton.Variant = "outline"
	cancelButton.AddToParent(content, 0, buttonsTop, (cw - 8dip) / 2, 40dip)
	Dim saveButton As MUButton
	saveButton.Initialize(Me, "editsave")
	saveButton.Text = T("save")
	saveButton.AddToParent(content, (cw - 8dip) / 2 + 8dip, buttonsTop, (cw - 8dip) / 2, 40dip)
	Return True
End Sub

Private Sub editcal_DateChanged (Ticks As Long)
	editDate = Ticks
End Sub

Private Sub editinput_EnterPressed
	editsave_Click
End Sub

Private Sub editcancel_Click
	CloseCard
End Sub
#if B4J
Private Sub editcancel_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then editcancel_Click
End Sub
#end if

Private Sub editsave_Click
	If editKey = "" Then Return
	Dim column As Map = model.GetColumn(editColumn)
	Dim kind As String = column.Get("kind")
	Dim value As Object
	Select kind
		Case "status"
			If editSelect.SelectedIndex < 0 Then
				editError.Text = T("chooseValue")
				Return
			End If
			value = editSelect.Value
		Case "date"
			value = editDate
		Case Else
			Dim text As String = editInput.Text.Trim
			If text = "" Then value = Null Else value = text
	End Select
	Dim change As Map = model.SetValue(editKey, editColumn, value)
	If change.Get("ok") = False Then
		editError.Text = change.Get("error")
		If editInput.IsInitialized And kind <> "status" And kind <> "date" Then editInput.Invalid = True
		MUNative.Announce(editError, change.Get("error"))
		Return
	End If
	editKey = ""
	CloseCard
	Changed
	RaiseMap("CellEdited", change)
End Sub
#if B4J
Private Sub editsave_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then editsave_Click
End Sub
#end if
