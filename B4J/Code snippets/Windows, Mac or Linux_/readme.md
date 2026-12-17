### Windows, Mac or Linux? by Erel
### 12/15/2026
[B4X Forum - B4J - Code snippets](https://www.b4x.com/android/forum/threads/99825/)

Edit: Better implementation is available in B4XCollections library - B4XFileUtils.DetectOS.  
  

```B4X
Sub DetectOS As String  
   Dim os As String = GetSystemProperty("os.name", "").ToLowerCase  
   If os.Contains("win") Then  
         Return "windows"  
   Else If os.Contains("mac") Then  
       Return "mac"  
   Else  
       Return "linux"  
   End If  
End Sub
```