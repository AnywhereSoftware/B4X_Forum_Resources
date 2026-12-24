### FileChooser - add multiple and separate extensions by Erel
### 12/23/2026
[B4X Forum - B4J - Code snippets](https://www.b4x.com/android/forum/threads/172877/)

FileChooser.SetExtensionFilter creates a single filter with possibly multiple extensions. If you want to have multiple filters instead then use this code instead:  

```B4X
Private Sub AddExtensionFilter(FileChooser As FileChooser, Description As String, Extensions As List)  
    Dim Filter As JavaObject  
    Filter.InitializeNewInstance("javafx.stage.FileChooser$ExtensionFilter", Array(Description, Extensions))  
    FileChooser.As(JavaObject).RunMethodJO("getExtensionFilters").RunMethod("add", Array(Filter))  
End Sub
```

  
  
Example:  

```B4X
fcOutputFile.Initialize  
AddExtensionFilter(fcOutputFile, "GeoPackage", Array("*.gpkg"))  
AddExtensionFilter(fcOutputFile, "Shape File", Array("*.shp"))
```

  
  
  
![](https://www.b4x.com/android/forum/attachments/175623)