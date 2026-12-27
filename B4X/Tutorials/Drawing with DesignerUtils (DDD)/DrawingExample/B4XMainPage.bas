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

#Macro: Title, Export B4XPages, ide://run?File=%B4X%\Zipper.jar&Args=%PROJECT_NAME%.zip

Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private dd As DDD
	Private pnlBackground As B4XView
End Sub

Public Sub Initialize
'	B4XPages.GetManager.LogEvents = True
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	xui.RegisterDesignerClass(dd.Initialize) 'needed for features such as dd.GetViewByName
	Root.LoadLayout("MainPage")
	If xui.IsB4A Then B4XPage_Resize(Root.Width, Root.Height)
End Sub

Private Sub B4XPage_Resize (Width As Int, Height As Int)
	Dim cvs As B4XCanvas = pnlBackground.Tag 'example of accessing the canvas
	cvs.DrawCircle(10dip, 10dip, 5dip, xui.Color_Blue, True, 0)
	cvs.Invalidate
End Sub


Private Sub pnlBackground_Click
	#if B4i
	B4XPages.GetNativeParent(Me).ResignFocus 'hide keyboard (better to use B4XFloatTextField from XUI Views)
	#End If
End Sub