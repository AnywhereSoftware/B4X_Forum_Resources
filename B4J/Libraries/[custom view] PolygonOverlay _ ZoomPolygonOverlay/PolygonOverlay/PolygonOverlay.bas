B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=10.7
@EndOfDesignText@
#DesignerProperty: Key: FillColor, DisplayName: Fill Color, FieldType: Color, DefaultValue: 0x640024FF, Description:
#DesignerProperty: Key: PointColor, DisplayName: Point Color, FieldType: Color, DefaultValue: 0xFF0024FF, Description:
#DesignerProperty: Key: PointRadius, DisplayName: Point Radius, FieldType: Int, DefaultValue: 4, Description:
#DesignerProperty: Key: LineColor, DisplayName: Line Color, FieldType: Color, DefaultValue: 0xFF00A7FF, Description:
#DesignerProperty: Key: LineWidth, DisplayName: Line Width, FieldType: Int, DefaultValue: 2, Description:

Sub Class_Globals
	Private mEventName As String 'ignore
	Private mCallBack As Object 'ignore
	Public mBase As B4XView
	Private xui As XUI 'ignore
	Public Tag As Object
	Public cvsFG, cvsBG As B4XCanvas
	Private CurrentPolygon As POPolygon
	Public PointColor, LineColor, FillColor As Int
	Public PointRadius, LineWidth As Float
	Public Polygons As List
	Private Const FirstPointDistance As Double = 8

End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mEventName = EventName
	mCallBack = Callback
End Sub

'Base type must be Object
Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
    Tag = mBase.Tag
    mBase.Tag = Me 
	cvsFG.Initialize(mBase)
	cvsBG.Initialize(mBase)
	CurrentPolygon = CreatePOPolygon
	PointColor = xui.PaintOrColorToColor(Props.Get("PointColor"))
	LineColor = xui.PaintOrColorToColor(Props.Get("LineColor"))
	FillColor = xui.PaintOrColorToColor(Props.Get("FillColor"))
	PointRadius = Props.Get("PointRadius")
	LineWidth = Props.Get("LineWidth")
	Polygons = B4XCollections.CreateList
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
  cvsFG.Resize(Width, Height)
  cvsBG.Resize(Width, Height)
  Draw
End Sub

Private Sub Base_MouseClicked (EventData As MouseEvent)
	Dim NewPoint As POPoint = CreatePOPoint(EventData.X, EventData.Y)
	If EventData.ClickCount = 2 Then
		ClosePolygon
	Else If CurrentPolygon.Points.Size > 0 And Distance(CurrentPolygon.Points.Get(0), NewPoint) < FirstPointDistance Then
		ClosePolygon
	Else
		CurrentPolygon.Points.Add(NewPoint)
	End If
	Draw
	EventData.Consume
End Sub

Private Sub Draw
	cvsBG.ClearRect(cvsBG.TargetRect)
	For Each Polygon In Polygons
		DrawPolygon(Polygon)
	Next
	DrawPolygon(CurrentPolygon)
End Sub

Private Sub DrawPolygon(polygon As POPolygon)
	Dim xx(polygon.Points.Size) As Double
	Dim yy(polygon.Points.Size) As Double
	For i = 0 To polygon.Points.Size - 1
		Dim p As POPoint = polygon.Points.Get(i)
		xx(i) = p.X
		yy(i) = p.Y
		If polygon.Points.Size > 1 Then
			Dim NextPoint As POPoint = polygon.Points.Get((i + 1) Mod polygon.Points.Size)
			cvsBG.DrawLine(p.X, p.Y, NextPoint.X, NextPoint.Y, LineColor, LineWidth)
		End If
		cvsBG.DrawCircle(p.X, p.Y, PointRadius, PointColor, True, 1dip)
	Next
	cvsBG.As(JavaObject).RunMethod("DrawPolygonImpl", Array(xx, yy, FillColor, True, (0).As(Float)))
End Sub

Public Sub ClosePolygon
	If CurrentPolygon.Points.Size >= 3 Then
		Polygons.Add(CurrentPolygon)
	End If
	CurrentPolygon = CreatePOPolygon
	cvsFG.ClearRect(cvsFG.TargetRect)
End Sub

Private Sub Base_MouseMoved (EventData As MouseEvent)
	cvsFG.ClearRect(cvsFG.TargetRect)
	If CurrentPolygon.Points.Size >= 1 Then
		Dim FirstPoint As POPoint = CurrentPolygon.Points.Get(0)
		cvsFG.DrawLine(FirstPoint.X, FirstPoint.Y, EventData.X, EventData.Y, LineColor, LineWidth)
		If CurrentPolygon.Points.Size >= 2 Then
			Dim LastPoint As POPoint = CurrentPolygon.Points.Get(CurrentPolygon.Points.Size - 1)
			cvsFG.DrawLine(LastPoint.X, LastPoint.Y, EventData.X, EventData.Y, LineColor, LineWidth)
		End If
		If Distance(FirstPoint, CreatePOPoint(EventData.X, EventData.Y)) < FirstPointDistance Then
			cvsFG.DrawCircle(FirstPoint.X, FirstPoint.Y, FirstPointDistance, xui.Color_Red, True, 0)
		End If
	End If
	EventData.Consume
End Sub

Private Sub Distance(p1 As POPoint, p2 As POPoint) As Double
	Return Abs(p1.X - p2.X) + Abs(p1.Y - p2.Y)
End Sub


Private Sub CreatePOPolygon As POPolygon
	Dim t1 As POPolygon
	t1.Initialize
	t1.Points.Initialize
	Return t1
End Sub

Private Sub CreatePOPoint (X As Double, Y As Double) As POPoint
	Dim t1 As POPoint
	t1.Initialize
	t1.X = X
	t1.Y = Y
	Return t1
End Sub

Public Sub Refresh
	Draw
	cvsFG.ClearRect(cvsFG.TargetRect)
End Sub

Public Sub CancelCurrent
	CurrentPolygon = CreatePOPolygon
	Refresh
End Sub

Public Sub getPolygonBeingDrawn As Boolean
	Return CurrentPolygon.Points.Size > 0
End Sub

Public Sub Clear
	Polygons.Initialize
	CancelCurrent
End Sub

