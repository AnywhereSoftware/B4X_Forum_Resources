B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=10.7
@EndOfDesignText@

Sub Process_Globals
	
End Sub

'Returns the substring from StartIndex up to, but excluding, EndIndex.
'Negative indices count back from the end. Omit EndIndex or pass 0 to include the rest of the string.
'Indices are clamped to the string bounds.
Public Sub SubString(Str As String, StartIndex As Int, EndIndex As Int = 0) As String
	If StartIndex < 0 Then
		StartIndex = Max(0, Str.Length + StartIndex)
	Else
		StartIndex = Min(Str.Length, StartIndex)
	End If
	If EndIndex <= 0 Then
		EndIndex = Max(0, Str.Length + EndIndex)
	Else
		EndIndex = Min(Str.Length, EndIndex)
	End If
	If EndIndex <= StartIndex Then Return ""
	Return Str.SubString2(StartIndex, EndIndex)
End Sub

'Joins the list elements into a single string, separated by Separator.
'Optional Prefix and Suffix are added without additional separators.
'Returns an empty string if the list is empty.
Public Sub Join(Parts As List, Separator As String = " ", Prefix As String = "", Suffix As String = "") As String
	If Parts.Size = 0 Then Return ""
	Dim sb As StringBuilder
	sb.Initialize
	sb.Append(Prefix)
	sb.Append(Parts.Get(0))
	For i = 1 To Parts.Size - 1
		sb.Append(Separator)
		sb.Append(Parts.Get(i))
	Next
	sb.Append(Suffix)
	Return sb.ToString
End Sub

'Pads the string on the left or right with Fill until it reaches
'at least the specified length. Longer strings remain unchanged.
Public Sub Pad(Str As String, Length As Int, Fill As String = " ", Left As Boolean = True) As String
	If Fill.Length <> 1 Then ThrowException("Fill length must be 1")
	Do While Str.Length < Length
		If Left Then
			Str = Fill & Str
		Else
			Str = Str & Fill
		End If
	Loop
	Return Str
End Sub

'An alternative to Regex.Split that splits a string into a list using a literal separator.
'If RemoveEmpty is True, empty elements are omitted.
Public Sub Split(Str As String, Separator As String, RemoveEmpty As Boolean = False) As List
	If Separator = "" Then ThrowException("Empty separator")
	Dim res As List = B4XCollections.CreateList
	Dim i1, i2 = Str.IndexOf(Separator) As Int
	Do While i2 >= 0
		Dim s As String = Str.SubString2(i1, i2)
		If s.Length > 0 Or RemoveEmpty = False Then res.Add(s)
		i1 = i2 + Separator.Length
		i2 = Str.IndexOf2(Separator, i2 + Separator.Length)
	Loop
	Dim s As String = Str.SubString2(i1, Str.Length)
	If s.Length > 0 Or RemoveEmpty = False Then res.Add(s)
	Return res
End Sub

'Creates and initializes a StringBuilder with the optional initial string.
Public Sub CreateStringBuilder(Str As String = "") As StringBuilder
	Dim sb As StringBuilder
	sb.Initialize
	sb.Append(Str)
	Return sb
End Sub

'Returns a string consisting of Count repetitions of Str.
Public Sub Repeat(Str As String, Count As Int) As String
	Dim sb As StringBuilder = CreateStringBuilder
	For i = 1 To Count
		sb.Append(Str)
	Next
	Return sb.ToString
End Sub

'Returns a string with its characters in reverse order.
Public Sub Reverse(Str As String) As String
	Dim sb As StringBuilder = CreateStringBuilder
	For i = Str.Length - 1 To 0 Step -1
		sb.Append(Str.CharAt(i))
	Next
	Return sb.ToString
End Sub

'Returns the number of non-overlapping occurrences of SearchFor in Str.
'The search is case-sensitive.
Public Sub CountMatches(Str As String, SearchFor As String) As Int
	If SearchFor = "" Then ThrowException("Empty search string")
	Dim cnt As Int
	Dim i As Int = Str.IndexOf(SearchFor)
	Do While i >= 0
		cnt = cnt + 1
		i = Str.IndexOf2(SearchFor, i + SearchFor.Length)
	Loop
	Return cnt
End Sub
