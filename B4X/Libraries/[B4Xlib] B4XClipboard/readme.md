### [B4Xlib] B4XClipboard by LucaMs
### 11/19/2026
[B4X Forum - B4X - Libraries](https://www.b4x.com/android/forum/threads/165274/)

As the name says, crossplatform (B4A, B4J, B4i) clipboard.  
  
For B4A I used the code from [USER=72271]@hatzisn[/USER]'s class and I thank him for sharing it.  
  
**Updated to version 2.5.2**.  
 **- Version 2.5.2:** Modified Kiwi's original code to fix an issue where text copied from Excel cells was incorrectly detected and handled as an image instead of text.  
  
**Updated to version 2.4.0**. Many thanks, [USER=10963]@kiwi[/USER] (see [post #31](https://www.b4x.com/android/forum/threads/b4x-b4xlib-b4xclipboard.165274/post-1053578))  
  
**Updated to version 2.0.0**. Great work, [USER=102342]@Alexander Stolte[/USER], thank you.  
  

- **B4XClipboard**

- **Functions:**

- **hasImage** As Boolean
- **HasText** As Boolean
- **Initialize**
*Initializes the object. You can add parameters to this method if needed.*
- **Properties:**

- **Image** As B4XBitmap
- **Text** As String