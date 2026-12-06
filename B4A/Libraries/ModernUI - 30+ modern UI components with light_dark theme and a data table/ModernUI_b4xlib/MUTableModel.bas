B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Data engine of MUTable: records, columns, validation, filter rules, stable multi-column sort, selection,
'aggregates and CSV. No SQL and no views, so it can be tested and reused without a screen. It comes from
'the ModernTable engine (same contracts) with the "person" column kind added.
Sub Class_Globals
	Public Columns As List
	Public Sorts As List
	Public Filters As Map
	Public Rules As List
	Public MatchAll As Boolean = True
	Public ViewKeys As List
	Private schema, records, chosen As Map
	Private insertion As List
	Private keyField As String
	Public Search As String
	Public GroupColumn As String
	Public LastError As String
End Sub

Public Sub Initialize
	Columns.Initialize
	Sorts.Initialize
	Filters.Initialize
	Rules.Initialize
	MatchAll = True
	ViewKeys.Initialize
	schema.Initialize
	records.Initialize
	chosen.Initialize
	insertion.Initialize
End Sub

Private Sub Bad (Message As String) As Boolean
	LastError = Message
	Return False
End Sub

Public Sub CopyMap (Original As Map) As Map
	Dim result As Map
	result.Initialize
	For Each k As Object In Original.Keys
		result.Put(k, Original.Get(k))
	Next
	Return result
End Sub

Public Sub CopyList (Value As Object) As List
	Dim result As List
	result.Initialize
	If Value Is List Then
		Dim items As List = Value
		result.AddAll(items)
	Else
		Dim arrayItems() As Object = Value
		For Each item As Object In arrayItems
			result.Add(item)
		Next
	End If
	Return result
End Sub

Public Sub DistinctValues (ColumnId As String, Limit As Int) As List
	Dim values As List
	Dim seen As Map
	values.Initialize
	seen.Initialize
	For Each key As String In insertion
		Dim row As Map = records.Get(key)
		Dim item As Object = row.GetDefault(ColumnId, Null)
		If item = Null Then Continue
		Dim text As String = "" & item
		If seen.ContainsKey(text.ToLowerCase) Then Continue
		seen.Put(text.ToLowerCase, True)
		values.Add(item)
		If values.Size >= Limit Then Exit
	Next
	Return values
End Sub

Public Sub AddColumn (Id As String, Title As String, Kind As String, Width As Int) As Boolean
	If Id.Trim = "" Or schema.ContainsKey(Id) Then Return Bad("Empty or duplicate column ID: " & Id)
	If ArrayContains(Array As String("text", "number", "currency", "date", "status", "progress", "boolean", "person", "trend", "databar"), Kind) = False Then Return Bad("Unknown column type: " & Kind)
	Dim column As Map = CreateMap("id": Id, "title": Title, "kind": Kind, "width": Max(80dip, Width), _
		"visible": True, "editable": False, "required": False, "symbol": "$", "total": False, _
		"filter": False, "align": "", "options": Null, "tones": Null)
	schema.Put(Id, column)
	Columns.Add(column)
	'Dynamic schema: validate and normalize existing values before committing the new field.
	Dim staged As Map
	staged.Initialize
	For Each key As String In insertion
		Dim row As Map = records.Get(key)
		Dim normalized As Map = Normalize(column, row.GetDefault(Id, Null))
		If normalized.Get("ok") = False Then
			schema.Remove(Id)
			Columns.RemoveAt(Columns.Size - 1)
			Return Bad("Existing data is incompatible with " & Id)
		End If
		staged.Put(key, normalized.Get("value"))
	Next
	For Each key As String In insertion
		Dim row As Map = records.Get(key)
		row.Put(Id, staged.Get(key))
	Next
	Rebuild
	Return True
End Sub

Private Sub ArrayContains (Items As List, Item As String) As Boolean
	Return Items.IndexOf(Item) >= 0
End Sub

Public Sub GetColumn (Id As String) As Map
	Dim empty As Map
	empty.Initialize
	If schema.ContainsKey(Id) Then Return schema.Get(Id)
	Return empty
End Sub

Public Sub HasColumn (Id As String) As Boolean
	Return schema.ContainsKey(Id)
End Sub

Public Sub Normalize (Column As Map, Value As Object) As Map
	If Value = Null Then
		If Column.Get("required") Then Return CreateMap("ok": False, "error": "A value is required.")
		Return CreateMap("ok": True, "value": Null)
	End If
	Dim kind As String = Column.Get("kind")
	Dim text As String = TextOf(Value)
	If text.Trim = "" And Column.Get("required") Then Return CreateMap("ok": False, "error": "A value is required.")
	Select kind
		Case "number", "currency", "date", "progress", "databar"
			If IsNumber(Value) = False Then Return CreateMap("ok": False, "error": "A number is required.")
			Dim n As Double = Value
			If n <> n Or Abs(n) > 1.7976931348623157E308 Then Return CreateMap("ok": False, "error": "The number must be finite.")
			If kind = "progress" And (n < 0 Or n > 100) Then Return CreateMap("ok": False, "error": "Progress must be between 0 and 100.")
			If kind = "date" And (n <> Floor(n) Or Abs(n) > 9007199254740991) Then Return CreateMap("ok": False, "error": "Date must be a valid integer millisecond timestamp.")
			Return CreateMap("ok": True, "value": n)
		Case "trend"
			Dim numbers As List
			numbers.Initialize
			If Value Is List Then
				Dim source As List = Value
				For Each item As Object In source
					If IsNumber(item) = False Then Return CreateMap("ok": False, "error": "A trend is a list of numbers.")
					Dim d1 As Double = item
					numbers.Add(d1)
				Next
			Else
				'Text such as "12;18;14" (commas or semicolons).
				For Each part As String In Regex.Split("[;,]", text)
					If part.Trim = "" Then Continue
					If IsNumber(part.Trim) = False Then Return CreateMap("ok": False, "error": "A trend is a list of numbers.")
					Dim d2 As Double = part.Trim
					numbers.Add(d2)
				Next
			End If
			If numbers.Size = 0 Then
				If Column.Get("required") Then Return CreateMap("ok": False, "error": "A value is required.")
				Return CreateMap("ok": True, "value": Null)
			End If
			Return CreateMap("ok": True, "value": numbers)
		Case "boolean"
			text = text.ToLowerCase
			If text = "true" Or text = "1" Then Return CreateMap("ok": True, "value": True)
			If text = "false" Or text = "0" Then Return CreateMap("ok": True, "value": False)
			Return CreateMap("ok": False, "error": "True or False is required.")
		Case Else
			Return CreateMap("ok": True, "value": text)
	End Select
End Sub

Public Sub SetRows (Rows As List, KeyName As String) As Boolean
	If KeyName.Trim = "" Then Return Bad("Specify the unique key field.")
	Dim nextRecords As Map
	Dim nextOrder As List
	nextRecords.Initialize
	nextOrder.Initialize
	Try
		For Each item As Object In Rows
			If (item Is Map) = False Then Return Bad("Each record must be a Map.")
			Dim row As Map = item
			If row.ContainsKey(KeyName) = False Or row.Get(KeyName) = Null Then Return Bad("Missing key: " & KeyName)
			Dim key As String = row.Get(KeyName)
			If key.Trim = "" Or nextRecords.ContainsKey(key) Then Return Bad("Empty or duplicate key: " & key)
			Dim snapshot As Map = CopyMap(row)
			For Each column As Map In Columns
				Dim id As String = column.Get("id")
				Dim normalized As Map = Normalize(column, row.GetDefault(id, Null))
				If normalized.Get("ok") = False Then Return Bad("Row " & key & ", " & id & ": " & normalized.Get("error"))
				snapshot.Put(id, normalized.Get("value"))
			Next
			snapshot.Put(KeyName, key)
			nextRecords.Put(key, snapshot)
			nextOrder.Add(key)
		Next
	Catch
		Return Bad("Invalid data: " & LastException.Message)
	End Try
	records = nextRecords
	insertion = nextOrder
	keyField = KeyName
	Dim keep As Map
	keep.Initialize
	For Each key As String In chosen.Keys
		If records.ContainsKey(key) Then keep.Put(key, True)
	Next
	chosen = keep
	LastError = ""
	Rebuild
	Return True
End Sub

Public Sub GetRow (Key As String) As Map
	Dim empty As Map
	empty.Initialize
	If records.ContainsKey(Key) Then Return CopyMap(records.Get(Key))
	Return empty
End Sub

Public Sub SetValue (Key As String, ColumnId As String, Value As Object) As Map
	If records.ContainsKey(Key) = False Or schema.ContainsKey(ColumnId) = False Then Return CreateMap("ok": False, "error": "Unknown record or column.")
	If ColumnId = keyField Then Return CreateMap("ok": False, "error": "The record key cannot be edited.")
	Dim normalized As Map = Normalize(schema.Get(ColumnId), Value)
	If normalized.Get("ok") = False Then Return normalized
	Dim row As Map = records.Get(Key)
	Dim change As Map = CreateMap("ok": True, "key": Key, "column": ColumnId, "old": row.GetDefault(ColumnId, Null), "value": normalized.Get("value"))
	row.Put(ColumnId, normalized.Get("value"))
	Rebuild
	Return change
End Sub

Public Sub ValidateRule (Definition As Map) As Map
	Dim id As String = Definition.GetDefault("column", "")
	Dim op As String = Definition.GetDefault("op", "equals")
	op = op.ToLowerCase
	If schema.ContainsKey(id) = False Then Return CreateMap("ok": False, "error": "Unknown column: " & id)
	If ArrayContains(Array As String("equals", "neq", "contains", "notcontains", "starts", "ends", "ge", "le", "gt", "lt", "between", "in", "notin", "empty", "notempty"), op) = False Then Return CreateMap("ok": False, "error": "Unknown operator: " & op)
	Dim value As Object = Definition.GetDefault("value", Null)
	Dim column As Map = schema.Get(id)
	If op = "empty" Or op = "notempty" Then
		value = Null
	Else If op = "between" Or op = "in" Or op = "notin" Then
		Dim values As List
		Try
			values = CopyList(value)
		Catch
			Return CreateMap("ok": False, "error": "The filter requires a list of values.")
		End Try
		If values.Size = 0 Then Return CreateMap("ok": False, "error": "Select at least one value.")
		If op = "between" Then
			Dim kind As String = column.Get("kind")
			If kind <> "number" And kind <> "currency" And kind <> "date" And kind <> "progress" And kind <> "databar" Then Return CreateMap("ok": False, "error": "Between requires a numeric or date column.")
			If values.Size <> 2 Then Return CreateMap("ok": False, "error": "Between requires two bounds.")
		End If
		Dim normalizedValues As List
		normalizedValues.Initialize
		For Each item As Object In values
			If item = Null Then Return CreateMap("ok": False, "error": "Use empty to filter Null.")
			Dim normalized As Map = Normalize(column, item)
			If normalized.Get("ok") = False Then Return normalized
			normalizedValues.Add(normalized.Get("value"))
		Next
		If op = "between" Then
			If CompareValue(normalizedValues.Get(0), normalizedValues.Get(1)) > 0 Then Return CreateMap("ok": False, "error": "The lower bound exceeds the upper bound.")
		End If
		value = normalizedValues
	Else
		If value = Null Then Return CreateMap("ok": False, "error": "Use empty to filter Null.")
		If op = "equals" Or op = "neq" Or op = "ge" Or op = "le" Or op = "gt" Or op = "lt" Then
			Dim normalized As Map = Normalize(column, value)
			If normalized.Get("ok") = False Then Return normalized
			value = normalized.Get("value")
		Else
			value = "" & value
		End If
	End If
	Return CreateMap("ok": True, "rule": CreateMap("column": id, "op": op, "value": value))
End Sub

'Atomically replace a complete query. Any/all applies to rules; search is always AND.
Public Sub SetRules (Definitions As List, RequireAll As Boolean) As Boolean
	Dim staged As List
	staged.Initialize
	Try
		For Each definition As Map In Definitions
			Dim validated As Map = ValidateRule(definition)
			If validated.Get("ok") = False Then Return Bad(validated.Get("error"))
			staged.Add(validated.Get("rule"))
		Next
	Catch
		Return Bad("Invalid filter definition: " & LastException.Message)
	End Try
	Rules = staged
	MatchAll = RequireAll
	IndexRules
	Rebuild
	Return True
End Sub

Public Sub GetRules As List
	Dim copy As List
	copy.Initialize
	For Each rule As Map In Rules
		Dim item As Map = CopyMap(rule)
		If rule.Get("value") Is List Then
			Dim source As List = rule.Get("value")
			Dim values As List
			values.Initialize
			values.AddAll(source)
			item.Put("value", values)
		End If
		copy.Add(item)
	Next
	Return copy
End Sub

Private Sub IndexRules
	Filters.Clear
	For Each rule As Map In Rules
		Dim id As String = rule.Get("column")
		Dim bucket As Map
		If Filters.ContainsKey(id) Then bucket = Filters.Get(id) Else bucket.Initialize
		bucket.Put(rule.Get("op"), rule.Get("value"))
		Filters.Put(id, bucket)
	Next
End Sub

'Compatibility API: replace the same column/operator pair and keep other criteria.
Public Sub SetFilter (ColumnId As String, Operator As String, Value As Object) As Boolean
	Dim definitions As List = GetRules
	For i = definitions.Size - 1 To 0 Step -1
		Dim rule As Map = definitions.Get(i)
		If rule.Get("column") = ColumnId And rule.Get("op") = Operator.ToLowerCase Then definitions.RemoveAt(i)
	Next
	definitions.Add(CreateMap("column": ColumnId, "op": Operator, "value": Value))
	Return SetRules(definitions, MatchAll)
End Sub

Public Sub RemoveFilter (ColumnId As String)
	For i = Rules.Size - 1 To 0 Step -1
		Dim rule As Map = Rules.Get(i)
		If rule.Get("column") = ColumnId Then Rules.RemoveAt(i)
	Next
	IndexRules
	Rebuild
End Sub

Public Sub ClearFilters
	Filters.Clear
	Rules.Clear
	MatchAll = True
	Search = ""
	Rebuild
End Sub

Private Sub Matches (Row As Map) As Boolean
	If Search.Trim <> "" Then
		Dim found As Boolean
		For Each column As Map In Columns
			Dim value As Object = Row.GetDefault(column.Get("id"), Null)
			If value <> Null And (value Is List) = False Then
				Dim text As String = "" & value
				If text.ToLowerCase.Contains(Search.Trim.ToLowerCase) Then found = True
			End If
		Next
		If found = False Then Return False
	End If
	If Rules.Size = 0 Then Return True
	For Each rule As Map In Rules
		Dim hit As Boolean = MatchRule(Row, rule)
		If MatchAll And hit = False Then Return False
		If MatchAll = False And hit Then Return True
	Next
	Return MatchAll
End Sub

Private Sub MatchRule (Row As Map, Rule As Map) As Boolean
	Dim value As Object = Row.GetDefault(Rule.Get("column"), Null)
	Dim expected As Object = Rule.Get("value")
	Dim op As String = Rule.Get("op")
	Dim text As String = ""
	If value <> Null Then text = "" & value
	If op = "empty" Then Return value = Null Or text.Trim = ""
	If op = "notempty" Then Return value <> Null And text.Trim <> ""
	If value = Null Then Return False
	If op = "between" Or op = "in" Or op = "notin" Then
		Dim values As List = expected
		If op = "between" Then Return CompareValue(value, values.Get(0)) >= 0 And CompareValue(value, values.Get(1)) <= 0
		Dim found As Boolean
		For Each item As Object In values
			If CompareValue(value, item) = 0 Then found = True
		Next
		If op = "notin" Then Return found = False Else Return found
	End If
	Dim needle As String = "" & expected
	Select op
		Case "equals": Return CompareValue(value, expected) = 0
		Case "neq": Return CompareValue(value, expected) <> 0
		Case "contains": Return text.ToLowerCase.Contains(needle.ToLowerCase)
		Case "notcontains": Return text.ToLowerCase.Contains(needle.ToLowerCase) = False
		Case "starts": Return text.ToLowerCase.StartsWith(needle.ToLowerCase)
		Case "ends": Return text.ToLowerCase.EndsWith(needle.ToLowerCase)
		Case "ge": Return CompareValue(value, expected) >= 0
		Case "le": Return CompareValue(value, expected) <= 0
		Case "gt": Return CompareValue(value, expected) > 0
		Case "lt": Return CompareValue(value, expected) < 0
	End Select
	Return False
End Sub

Public Sub SetSort (ColumnId As String, Descending As Boolean, Append As Boolean) As Boolean
	If schema.ContainsKey(ColumnId) = False Then Return Bad("Unknown column: " & ColumnId)
	If Append = False Then Sorts.Clear
	For i = Sorts.Size - 1 To 0 Step -1
		Dim sort As Map = Sorts.Get(i)
		If sort.Get("id") = ColumnId Then Sorts.RemoveAt(i)
	Next
	Sorts.Add(CreateMap("id": ColumnId, "desc": Descending))
	Rebuild
	Return True
End Sub

Public Sub RemoveSort (ColumnId As String)
	For i = Sorts.Size - 1 To 0 Step -1
		Dim sort As Map = Sorts.Get(i)
		If sort.Get("id") = ColumnId Then Sorts.RemoveAt(i)
	Next
	Rebuild
End Sub

Public Sub ClearSort
	Sorts.Clear
	Rebuild
End Sub

Private Sub CompareValue (A As Object, B As Object) As Int
	If A = Null And B = Null Then Return 0
	If A = Null Then Return 1
	If B = Null Then Return -1
	'A trend sorts and filters by its last number.
	If A Is List Then A = LastOf(A)
	If B Is List Then B = LastOf(B)
	'Values are normalized at the boundary; text remains text even when it looks numeric.
	If (A Is String) = False And IsNumber(A) And IsNumber(B) Then
		Dim x As Double = A
		Dim y As Double = B
		If x < y Then Return -1
		If x > y Then Return 1
		Return 0
	End If
	Dim sa As String = "" & A
	Dim sb As String = "" & B
	Return sa.ToLowerCase.CompareTo(sb.ToLowerCase)
End Sub

Private Sub CompareKeys (A As String, B As String) As Int
	Dim ra As Map = records.Get(A)
	Dim rb As Map = records.Get(B)
	If GroupColumn <> "" Then
		Dim cmp As Int = CompareValue(ra.GetDefault(GroupColumn, Null), rb.GetDefault(GroupColumn, Null))
		If cmp <> 0 Then Return cmp
	End If
	For Each sort As Map In Sorts
		Dim id As String = sort.Get("id")
		Dim va As Object = ra.GetDefault(id, Null)
		Dim vb As Object = rb.GetDefault(id, Null)
		Dim cmp As Int = CompareValue(va, vb)
		'Nulls remain last in both directions.
		If va <> Null And vb <> Null And sort.Get("desc") Then cmp = -cmp
		If cmp <> 0 Then Return cmp
	Next
	Return 0
End Sub

'Stable bottom-up merge sort: O(n log n), no platform-specific comparators.
Public Sub Rebuild
	Dim working As List
	working.Initialize
	For Each key As String In insertion
		If Matches(records.Get(key)) Then working.Add(key)
	Next
	Dim run As Int = 1
	Do While run < working.Size
		Dim output As List
		output.Initialize
		For start = 0 To working.Size - 1 Step run * 2
			Dim left As Int = start
			Dim right As Int = Min(start + run, working.Size)
			Dim mid As Int = right
			Dim finish As Int = Min(start + run * 2, working.Size)
			Do While left < mid Or right < finish
				If left >= mid Then
					output.Add(working.Get(right))
					right = right + 1
				Else If right >= finish Then
					output.Add(working.Get(left))
					left = left + 1
				Else If CompareKeys(working.Get(left), working.Get(right)) <= 0 Then
					output.Add(working.Get(left))
					left = left + 1
				Else
					output.Add(working.Get(right))
					right = right + 1
				End If
			Loop
		Next
		working = output
		run = run * 2
	Loop
	ViewKeys = working
End Sub

Public Sub getTotalCount As Int
	Return insertion.Size
End Sub

Public Sub SelectKey (Key As String, State As Boolean, Single As Boolean) As Boolean
	If records.ContainsKey(Key) = False Then Return Bad("Unknown record: " & Key)
	If State Then
		If Single Then chosen.Clear
		chosen.Put(Key, True)
	Else
		chosen.Remove(Key)
	End If
	Return True
End Sub

Public Sub IsSelected (Key As String) As Boolean
	Return chosen.ContainsKey(Key)
End Sub

Public Sub SelectedKeys As List
	Dim result As List
	result.Initialize
	For Each key As String In chosen.Keys
		result.Add(key)
	Next
	Return result
End Sub

Public Sub ClearSelection
	chosen.Clear
End Sub

Public Sub DeleteRow (Key As String) As Boolean
	If records.ContainsKey(Key) = False Then Return Bad("Unknown record: " & Key)
	records.Remove(Key)
	chosen.Remove(Key)
	insertion.RemoveAt(insertion.IndexOf(Key))
	Rebuild
	Return True
End Sub

Public Sub Aggregate (Id As String, Operation As String) As Double
	Dim sum, low, high As Double
	Dim count As Int
	For Each key As String In ViewKeys
		Dim row As Map = records.Get(key)
		Dim value As Object = row.GetDefault(Id, Null)
		If value = Null Or IsNumber(value) = False Then Continue
		Dim n As Double = value
		If count = 0 Then
			low = n
			high = n
		End If
		low = Min(low, n)
		high = Max(high, n)
		sum = sum + n
		count = count + 1
	Next
	Select Operation
		Case "count": Return count
		Case "min": Return low
		Case "max": Return high
		Case "avg": Return sum / Max(1, count)
		Case Else: Return sum
	End Select
End Sub

Public Sub ExportCsv (SelectedOnly As Boolean) As String
	Dim visible As List
	visible.Initialize
	Dim header As List
	header.Initialize
	For Each column As Map In Columns
		If column.Get("visible") Then
			visible.Add(column.Get("id"))
			header.Add(column.Get("title"))
		End If
	Next
	Dim sb As StringBuilder
	sb.Initialize
	sb.Append(CsvLine(header))
	For Each key As String In ViewKeys
		If SelectedOnly And chosen.ContainsKey(key) = False Then Continue
		Dim row As Map = records.Get(key)
		Dim values As List
		values.Initialize
		For Each id As String In visible
			values.Add(row.GetDefault(id, Null))
		Next
		sb.Append(CRLF).Append(CsvLine(values))
	Next
	Return sb.ToString
End Sub

'The last number of a trend (0 for an empty one).
Private Sub LastOf (Numbers As List) As Object
	If Numbers.Size = 0 Then Return 0
	Return Numbers.Get(Numbers.Size - 1)
End Sub

'A value as text: a trend is its numbers joined by semicolons.
Public Sub TextOf (Value As Object) As String
	If Value = Null Then Return ""
	If Value Is List Then
		Dim numbers As List = Value
		Dim sb As StringBuilder
		sb.Initialize
		For Each n As Object In numbers
			If sb.Length > 0 Then sb.Append(";")
			Dim d As Double = n
			If d = Floor(d) And Abs(d) < 1000000000000 Then sb.Append(Round(d)) Else sb.Append(d)
		Next
		Return sb.ToString
	End If
	Return "" & Value
End Sub

Private Sub CsvLine (Values As List) As String
	Dim sb As StringBuilder
	sb.Initialize
	For Each value As Object In Values
		If sb.Length > 0 Then sb.Append(",")
		Dim text As String = TextOf(value)
		sb.Append(Chr(34)).Append(text.Replace(Chr(34), Chr(34) & Chr(34))).Append(Chr(34))
	Next
	Return sb.ToString
End Sub

'Value of one cell, or Null.
Public Sub GetValue (Key As String, ColumnId As String) As Object
	If records.ContainsKey(Key) = False Then Return Null
	Dim row As Map = records.Get(Key)
	Return row.GetDefault(ColumnId, Null)
End Sub

Public Sub getKeyField As String
	Return keyField
End Sub
