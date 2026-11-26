B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=9.85
@EndOfDesignText@
#Region Shared Files
#CustomBuildAction: folders ready, %WINDIR%\System32\Robocopy.exe,"..\..\Shared Files" "..\Files"
'Ctrl + click to sync files: ide://run?file=%WINDIR%\System32\Robocopy.exe&args=..\..\Shared+Files&args=..\Files&FilesSync=True
#End Region

#Macro: Title, Export B4XPages, ide://run?File=%B4X%\Zipper.jar&Args=ZoomPolygon.zip

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private ZoomPolygonOverlay1 As ZoomPolygonOverlay
End Sub

Public Sub Initialize
'	B4XPages.GetManager.LogEvents = True
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.LoadLayout("MainPage")
	AddKeyPressedListener
	ZoomPolygonOverlay1.SetBitmap(xui.LoadBitmap(File.DirAssets, "Curious Gray Cat.jpg"))
End Sub

Sub AddKeyPressedListener
	Dim r As Reflector
	r.Target = Root
	r.AddEventHandler("keypressed", "javafx.scene.input.KeyEvent.KEY_PRESSED")
End Sub

Sub KeyPressed_Event (e As Event)
	If ZoomPolygonOverlay1.PolygonBeingDrawn Then
		Dim jo As JavaObject = e
		Dim keycode As String = jo.RunMethod("getCode", Null)
		If keycode = "ESCAPE" Then
			ZoomPolygonOverlay1.CancelCurrent
		End If
	End If
End Sub

Private Sub Button1_Click
	ZoomPolygonOverlay1.Clear
End Sub

Private Sub Button2_Click
	'delete last
	If ZoomPolygonOverlay1.PolygonBeingDrawn Then
		ZoomPolygonOverlay1.CancelCurrent
	Else If ZoomPolygonOverlay1.Polygons.Size > 0 Then
		ZoomPolygonOverlay1.Polygons.RemoveAt(ZoomPolygonOverlay1.Polygons.Size - 1)
		ZoomPolygonOverlay1.Refresh
	End If
End Sub