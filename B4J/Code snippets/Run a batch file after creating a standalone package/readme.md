### Run a batch file after creating a standalone package by Erel
### 12/21/2026
[B4X Forum - B4J - Code snippets](https://www.b4x.com/android/forum/threads/172866/)

This can be useful when you want to copy additional files and for other tasks.  
  
The batch file should be located along the main project file (B4J folder in B4XPages):  

```B4X
'Main module  
#CustomBuildAction: after packager, %PROJECT%\after_packager.bat, ""
```

  
  
Put this at the top of the file to set the working folder to the batch path:  

```B4X
cd "%~dp0"
```