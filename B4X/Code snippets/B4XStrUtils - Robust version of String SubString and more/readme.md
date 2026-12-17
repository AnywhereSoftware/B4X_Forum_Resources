###  B4XStrUtils - Robust version of String SubString and more by Erel
### 12/15/2026
[B4X Forum - B4X - Code snippets](https://www.b4x.com/android/forum/threads/172658/)

Edit: SubString is now part of B4XStrUtils, a new code module in B4XCollections.  

```B4X
'Returns the substring from StartIndex up to, but excluding, EndIndex.  
'Negative indices count back from the end. Omit EndIndex or pass 0 to include the rest of the string.  
'Indices are clamped to the string bounds.  
Public Sub SubString(s As String, StartIndex As Int, EndIndex As Int = 0) As String
```

  
  

```B4X
Log(SubString("abc.def", 0)) 'abc.def  
Log(SubString("abc.def", 0, 100)) 'abc.def  
Log(SubString("abc.def", -4)) '.def  
Log(SubString("abc.def", -3, -1)) 'de  
Log(SubString("abc.def", 10, -1)) '<empty string>  
Log(SubString("abc.def", 3, -1)) '.de
```

  
  
Useful when you want to trim a string to a maximum size without checking its actual length, and for easier access to the string suffix.  
  
Other methods in B4XStrUtils:  

```B4X
'Joins the list elements into a single string, separated by Separator.  
'Optional Prefix and Suffix are added without additional separators.  
'Returns an empty string if the list is empty.  
Public Sub Join(Parts As List, Separator As String = " ", Prefix As String = "", Suffix As String = "") As String
```

  
  

```B4X
'Pads the string on the left or right with Fill until it reaches  
'at least the specified length. Longer strings remain unchanged.  
Public Sub Pad(Str As String, Length As Int, Fill As String = " ", Left As Boolean = True) As String
```

  
  

```B4X
'An alternative to Regex.Split that splits a string into a list using a literal separator.  
'If RemoveEmpty is True, empty elements are omitted.  
Public Sub Split(Str As String, Separator As String, RemoveEmpty As Boolean = False) As List
```

  
  

```B4X
'Creates and initializes a StringBuilder with the optional initial string.  
Public Sub CreateStringBuilder(Str As String = "") As StringBuilder
```

  
  

```B4X
'Returns a string consisting of Count repetitions of Str.  
Public Sub Repeat(Str As String, Count As Int) As String
```

  
  

```B4X
'Returns a string with its characters in reverse order.  
Public Sub Reverse(Str As String) As String
```

  
  

```B4X
'Returns the number of non-overlapping occurrences of SearchFor in Str.  
'The search is case-sensitive.  
Public Sub CountMatches(Str As String, SearchFor As String) As Int
```

  
  
Example:  

```B4X
Log(B4XStrUtils.Split("a::b::c", "::")) ' [a, b, c]  
Log(B4XStrUtils.Split(",a,,b,", ",")) ' [, a, , b, ]  
Log(B4XStrUtils.Split(",a,,b,", ",", True)) ' [a, b] (RemoveEmpty = False)  
Log(B4XStrUtils.CountMatches("asdasasdasd", "as")) '4  
Log(B4XStrUtils.Repeat("12", 5)) '1212121212  
Log(B4XStrUtils.Reverse("abc")) 'cba  
Log(B4XStrUtils.Pad("123", 5, "0")) '00123  
Log(B4XStrUtils.Pad("123", 5, "0", False)) '12300 (Left = False)  
Log(B4XStrUtils.Join(Array("a", "b", "c"))) 'a b c  
Log(B4XStrUtils.Join(Array("a", "b", "c"), "–", "prefix: ", " and this is the optional suffix")) 'prefix: a–b–c and this is the optional suffix  
Dim sb As StringBuilder = B4XStrUtils.CreateStringBuilder("optional initial string").Append("abc")  
sb.Append("…")
```