### Avoiding LastModified being altered when copying files by RB Smissaert
### 12/07/2026
[B4X Forum - B4A - Code snippets](https://www.b4x.com/android/forum/threads/172751/)

Based on a code posted by Erel:  
  

```B4X
Private Sub CopyFolder(Source As String, targetFolder As String, bKeepModefiedDate As Boolean)  
      
    Dim lFileDate As Long  
      
    If File.Exists(targetFolder, "") = False Then File.MakeDir(targetFolder, "")  
      
    If bKeepModefiedDate Then  
        For Each f As String In File.ListFiles(Source)  
            lFileDate = File.LastModified(Source, f)  
            If File.IsDirectory(Source, f) Then  
                CopyFolder(File.Combine(Source, f), File.Combine(targetFolder, f), True)  
                Continue  
            End If  
            File.Copy(Source, f, targetFolder, f)  
            AlterModifiedFileDate3(targetFolder, f, lFileDate)  
        Next  
    Else  
        For Each f As String In File.ListFiles(Source)  
            If File.IsDirectory(Source, f) Then  
                CopyFolder(File.Combine(Source, f), File.Combine(targetFolder, f), False)  
                Continue  
            End If  
            File.Copy(Source, f, targetFolder, f)  
        Next  
    End If  
      
End Sub  
  
Sub AlterModifiedFileDate3(strFolder As String, strFile As String, lDateTime As Long)  
      
    Dim jo As JavaObject  
      
    jo.InitializeNewInstance("java.io.File", Array(File.Combine(strFolder, strFile)))  
    jo.RunMethod("setLastModified", Array(lDateTime))  
      
End Sub
```

  
  
RBS