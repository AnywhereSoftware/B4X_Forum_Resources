B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=10.7
@EndOfDesignText@
Sub Class_Globals
	Private templates As Map
	Private layout As BLLayout
End Sub

Public Sub Initialize
	
End Sub

Public Sub Process(LayoutData As Map) As BLLayout
	templates.Initialize
	For Each t As Map In LayoutData.Get("templates").As(List)
		Dim temp As BLLayout
		temp.Initialize.ReadFromBinary(t.Get("file"), "")
		templates.Put(t.Get("alias"), temp)
	Next
	Dim script As StringBuilder
	script.Initialize
	layout.Initialize
	layout.Header = layout.DuplicateObject(GetTemplate(LayoutData.Get("header").As(Map).Get("source")).Header)
	Dim root As Map = LayoutData.Get("root")
	layout.MainView = GetTemplate(root.Get("source")).MainView.Duplicate
	If root.ContainsKey("modifications") Then ApplyModifications(layout.MainView, root.Get("modifications"))
	For Each ViewData As Map In LayoutData.Get("views").As(List)
		Dim source As BLView = GetTemplateView(ViewData.Get("source"))
		Dim NewView As BLView = source.Duplicate(ViewData.Get("name"))
		layout.GetView(ViewData.Get("parent")).AddView(NewView)
		Dim horizontal As Map = ViewData.Get("horizontal")
		If Initialized(horizontal) Then
			Select horizontal.Get("anchor")
				Case "LEFT"
					NewView.SetHLeft(horizontal.Get("left"), horizontal.Get("width"))
				Case "RIGHT"
					NewView.SetHRight(horizontal.Get("right"), horizontal.Get("width"))
				Case "BOTH"
					NewView.SetHBoth(horizontal.Get("left"), horizontal.Get("right"))
			End Select
		End If
		Dim vertical As Map = ViewData.Get("vertical")
		If Initialized(vertical) Then
			Select vertical.Get("anchor")
				Case "TOP"
					NewView.SetVTop(vertical.Get("top"), vertical.Get("height"))
				Case "BOTTOM"
					NewView.SetVBottom(vertical.Get("bottom"), vertical.Get("height"))
				Case "BOTH"
					NewView.SetVBoth(vertical.Get("top"), vertical.Get("bottom"))
			End Select
		End If
		If ViewData.ContainsKey("modifications") Then ApplyModifications(NewView, ViewData.Get("modifications"))
		If ViewData.ContainsKey("script") Then script.Append(ViewData.Get("script")).Append(CRLF)
	Next
	If script.Length > 0 Then
		Dim GeneralScript As String = layout.Header.DesignerScripts.Get(0)
		layout.Header.DesignerScripts.Set(0, GeneralScript & CRLF & script.ToString)
	End If
	Return layout
End Sub

Private Sub ApplyModifications(v As BLView, modifications As Map)
	For Each key As String In modifications.Keys
		v.SetExtra(key, modifications.Get(key), -1, True)
	Next
End Sub

Private Sub GetTemplateView(Path As String) As BLView
	Dim s() As String = Regex.Split("\.", Path)
	If s.Length = 1 Then Return layout.GetView(Path)
	Return GetTemplate(s(0)).GetView(s(1))
End Sub

Private Sub GetTemplate(alias As String) As BLLayout
	Return templates.Get(alias)
End Sub