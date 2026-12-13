### [Library] VideoToGif - Convert Videos to Animated GIFs easily! by jkhazraji
### 12/10/2026
[B4X Forum - B4A - Libraries](https://www.b4x.com/android/forum/threads/172786/)

**Body:**  
  
Hello B4X community!   
  
I recently needed to add a "Video to GIF" feature to one of my projects. While I found some great Java source code online for building GIF encoders (like the classic NeuQuant/LZW implementations), integrating it directly into B4A via inline Java turned out to be a bit of a headache, so I decided to package the working logic into a proper, clean B4A library.  
  
I'm sharing it here in case anyone else needs this functionality.  
[HEADING=2]What it does[/HEADING]  
**VideoToGif** takes a video file (or a specific segment of it), extracts the frames, and compiles them into an animated .gif file. It handles the heavy lifting on a background Java thread and safely raises an event back to your B4A UI when it's done.  
  
**Features:**  
  

- Converts a specific time segment of a video (startMs, endMs).
- Customizable frame interval (periodMs).
- Downscaling support to keep GIF file sizes manageable (scaleX, scaleY).
- Adjustable quality.
- 100% asynchronous (no UI freezing).
- No need to manually manage B4A Threads or JavaObject reflections.

[HEADING=2]The API[/HEADING]  
The library exposes a single class VideoToGif with one asynchronous method:  
  
  

```B4X
Dim videoToGif As VideoToGif  
videoToGif.Initialize("gif") ' Event prefix  
  
videoToGif.videoToGifAsync( _  
    videoPath, gifPath, _  
    0, 5000, 200, _      ' StartMs, EndMs, PeriodMs (200ms = 5 fps)  
    2, 2, 80, _          ' ScaleX, ScaleY, Quality  
gifName, inputName)
```

  
[HEADING=2]How to use it (Example)[/HEADING]  
Here is a quick example using ContentChooser to pick a video and convert the first 5 seconds into a GIF, displaying it with B4XGifView:  
  
b4a  

```B4X
Sub Globals  
    Private lblStatus As Label  
    Private B4XGifView1 As B4XGifView  
    Private videoToGif As VideoToGif  
End Sub  
  
Sub Activity_Create(FirstTime As Boolean)  
    Activity.LoadLayout("Layout")  
    videoToGif.Initialize("gif") ' <— Crucial step!  
End Sub  
  
Sub Button1_Click  
    Dim cc As ContentChooser  
    cc.Initialize("cc")  
    cc.Show("video/*", "Choose video")  
End Sub  
  
Sub cc_Result (Success As Boolean, Dir As String, FileName As String)  
    If Not(Success) Then Return  
      
    Dim inputName As String = "input_" & DateTime.Now & ".mp4"  
    Dim gifName As String = "output_" & DateTime.Now & ".gif"  
      
    ' Copy to our internal folder  
    File.Copy(Dir, FileName, File.DirInternal, inputName)  
      
    lblStatus.Text = "Converting video…"  
      
    videoToGif.videoToGifAsync( _  
        File.Combine(File.DirInternal, inputName), _  
        File.Combine(File.DirInternal, gifName), _  
        0, 5000, 200, _  
        2, 2, 80, _  
        gifName, inputName)  
End Sub  
  
' The library will call this Sub when it finishes  
Sub gif_ConvertDone (Success As Boolean, GifName As String, InputName As String)  
    ' Clean up the temporary input file  
    If File.Exists(File.DirInternal, InputName) Then  
        File.Delete(File.DirInternal, InputName)  
    End If  
      
    If Success Then  
        lblStatus.Text = "GIF created!"  
        B4XGifView1.SetGif(File.DirInternal, GifName)  
    Else  
        lblStatus.Text = "Conversion failed."  
    End If  
End Sub
```

  
[HEADING=2]Installation[/HEADING]  

1. Download VideoToGif.jar and VideoToGif.xml.
2. Copy both files into your **Additional Libraries** folder.
3. In the B4A IDE, right-click the Libraries tab and select **Refresh**.
4. Check the VideoToGif library in your project.

*(Note: Since it reads video files and writes GIFs, ensure your app has the necessary READ\_EXTERNAL\_STORAGE permission declared in the manifest for Android 13+).*  
  
[HEADING=2]A quick note on GIFs[/HEADING]  
Because GIFs are limited to 256 colors and can be quite large when heavily animated, I highly recommend using the scaleX/scaleY parameters (e.g., 2, 2 shrinks the image to half size) and a reasonable periodMs (e.g., 200 for 5 frames per second) to keep your GIF sizes friendly for sharing.  
  
 I just wrapped [this Github](https://github.com/Wudelin/VideoToGif) repo up for our community!  
  
  
*Libraries used:*  
![](https://www.b4x.com/android/forum/attachments/175448)  

---

  
The library can be enhanced to include a timeline for the video file to run it and pick the required segment to be converted together with seekbars to choose options .   
Feel free to do it!   
Happy coding!   
*(Attached: VideoToGif.jar, VideoToGif.xml)  
The source code is on Github*