### TinSpin - spatial index / RTree by Erel
### 12/07/2026
[B4X Forum - B4J - Libraries](https://www.b4x.com/android/forum/threads/172750/)

This is a wrapper of RTree from TinSpin open source project: <https://github.com/tzaeschke/tinspin-indexes>  
  
RTree is a data collection optimized for lookups based on 2D+ boundaries. It is very fast and can handle millions of entries.  
  

```B4X
Sub AppStart (Args() As String)  
    Dim tree As RTree  
    tree.Initialize(2) '2D  
    For i = 1 To 10  
        Dim x As Double = i * 10  
        Dim entry As RTreeEntry = tree.CreateBox(Array As Double(x, 0),    Array As Double(x + 6, 6), _  
            "Box " & i) 'value can be any type of object  
        tree.Insert(entry)  
    Next  
  
    'Find boxes that intersect the rectangle from (23, 2) to (42, 4).  
    Dim matches As List = tree.QueryIntersect( _  
        Array As Double(23, 2), _  
        Array As Double(42, 4))  
    Log("Matches:")  
    For Each entry As RTreeEntry In matches  
        Log(entry.Value)  
    Next  
End Sub
```

  
  
Use tree.Load to bulk load large numbers of entries.  
  
Note that for 1D range queries you can use LOA with: <https://www.b4x.com/android/forum/threads/b4x-loa-fast-range-lookups-based-on-binary-search.172108/#content>  
  
Tested with B4J. Might work with B4A as well.