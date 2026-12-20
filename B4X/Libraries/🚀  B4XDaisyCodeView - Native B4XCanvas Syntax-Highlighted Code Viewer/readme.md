### 🚀  B4XDaisyCodeView - Native B4XCanvas Syntax-Highlighted Code Viewer by Mashiane
### 12/16/2026
[B4X Forum - B4X - Libraries](https://www.b4x.com/android/forum/threads/172833/)

Hello everyone!  
  
If you need to display formatted, syntax-highlighted code snippets inside your B4X application—for documentation, tutorials, JSON/API inspectors, or developer tools—**B4XDaisyCodeView** gives you a clean, DaisyUI mockup-code-inspired code viewer rendered natively with **B4XCanvas**. **No WebView, no HTML, no JavaScript renderer, and no third-party code-viewer dependencies are required.**  
  
This is part of the [B4XDaisyUIKit](https://www.b4x.com/android/forum/threads/b4x-b4a-b4xdaisyuikit-native-components-inspired-by-daisyui-tailwind.170352/) framework.  
  
![](https://www.b4x.com/android/forum/attachments/175555) ![](https://www.b4x.com/android/forum/attachments/175556) ![](https://www.b4x.com/android/forum/attachments/175557)  
  
Key Features  

- **100% Native Rendering & Scrolling:** Uses B4XCanvas for crisp text and line-number drawing inside a nested HorizontalScrollView and ScrollView for smooth two-axis scrolling.
- **Stateful Syntax Highlighting (B4XDaisyCodeTokenizer):** Supports javascript, b4x, java, json, xml, sql, python, php, css, html, and bash, including multi-line comments, B4X smart strings ($"…"$), scientific/hex numbers, and user-defined Type declarations.
- **Built-In Themes:** Includes daisyui (automatically follows your active B4XDaisyVariants theme tokens), dark, light, dracula, monokai, and github.
- **Auto-Formatting:** Set AutoFormat = True to automatically indent and format minified code (such as JSON, JavaScript, B4X, SQL, and HTML/XML) before display.
- **Header & Clipboard Copy:** Features a customizable header with window dots, language label, line-number gutter, and a **Copy** button that copies the code to the clipboard and raises a Copy event.
- **Auto-Height Support:** AutoHeight is True by default, automatically expanding the view height to fit all code lines—and GetComputedHeight lets you easily stack multiple code blocks in a scroll view.

---

  
Beginner-Friendly Usage Example (B4XPages)  
Here is a simple example based on B4XPageCodeView showing how to **initialize** the component, **set properties**, enable **AutoFormat**, and **trap the Copy event**:  

```B4X
Private Sub RenderExamples  
    ' 1. Initialize and add B4XDaisyCodeView to a parent panel  
    Dim js As B4XDaisyCodeView  
    js.Initialize(Me, "js")  
    js.AddToParent(pnlHost, 16dip, 16dip, pnlHost.Width - 32dip, 230dip)  
  
    ' 2. Set language, theme, and source code  
    js.Language = "javascript"  
    js.Theme = "dracula"  
    js.Code = "function greet(name) {" & CRLF & _  
        "    const message = " & Chr(34) & "Hello, " & Chr(34) & " + name;" & CRLF & _  
        "    // Say hello" & CRLF & _  
        "    console.log(message);" & CRLF & _  
        "    return message;" & CRLF & _  
        "}"  
  
    ' Optional: stack another view below using GetComputedHeight  
    Dim nextTop As Int = 16dip + js.GetComputedHeight + 20dip  
  
    ' 3. Example with AutoFormat enabled for minified JSON  
    Dim jsonMin As B4XDaisyCodeView  
    jsonMin.Initialize(Me, "jsonMin")  
    jsonMin.AddToParent(pnlHost, 16dip, nextTop, pnlHost.Width - 32dip, 120dip)  
    jsonMin.AutoFormat = True  
    jsonMin.Language = "json"  
    jsonMin.Theme = "daisyui"  
    jsonMin.Code = "{" & Chr(34) & "component" & Chr(34) & ":" & Chr(34) & "CodeView" & Chr(34) & "," & Chr(34) & "autoFormat" & Chr(34) & ":true}"  
End Sub  
  
' 4. Trap the Copy event (EventName & "_Copy")  
Private Sub js_Copy  
    Log("JavaScript snippet copied to clipboard!")  
End Sub  
  
Private Sub jsonMin_Copy  
    Log("Formatted JSON copied to clipboard!")  
End Sub
```

  
  
Useful Properties & Methods at a Glance  

- **Appearance:** Theme (daisyui, dark, light, dracula, monokai, github), ShowHeader, ShowLineNumbers, ShowCopyButton, FontSize, TextSize (xs to 2xl), LineHeight, Visible.
- **Behavior & Helpers:** AutoHeight, AutoFormat, HighlightLine(LineNumber), ClearHighlight, ScrollToLine(LineNumber), ScrollToStart, CopyToClipboard, GetComputedHeight.

Feel free to drop your questions or feedback below!  
  
  
[MEDIA=youtube]kbiltVI9R0E[/MEDIA]