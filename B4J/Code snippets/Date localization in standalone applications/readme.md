### Date localization in standalone applications by LucaMs
### 12/09/2026
[B4X Forum - B4J - Code snippets](https://www.b4x.com/android/forum/threads/172780/)

**Problem: Date localization in standalone applications**  
  
When running a B4J application from the IDE, day and month names are displayed correctly according to the system locale. However, in the standalone package, they may appear in English, even when the Java default locale is correctly configured.  
  
**Solution:**  
  
Add the following directive to your Main module:  

```B4X
#PackagerProperty: IncludedModules = jdk.localedata
```

  
  
This includes the Java localization data module required to support localized date and time formatting in the standalone package.  
  
No changes to the date formatting code are required.