B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=8.45
@EndOfDesignText@
#DesignerProperty: Key: FillColor, DisplayName: Fill Color, FieldType: Color, DefaultValue: 0x640024FF, Description:
#DesignerProperty: Key: PointColor, DisplayName: Point Color, FieldType: Color, DefaultValue: 0xFF0024FF, Description:
#DesignerProperty: Key: PointRadius, DisplayName: Point Radius, FieldType: Int, DefaultValue: 4, Description:
#DesignerProperty: Key: LineColor, DisplayName: Line Color, FieldType: Color, DefaultValue: 0xFF00A7FF, Description:
#DesignerProperty: Key: TempLineColor, DisplayName: Temp Line Color, FieldType: Color, DefaultValue: 0xFF006DA9, Description:
#DesignerProperty: Key: LineWidth, DisplayName: Line Width, FieldType: Int, DefaultValue: 2, Description:
Sub Class_Globals
	Private mEventName As String 'ignore
	Private mCallBack As Object 'ignore
	Public mBase As B4XView
	Private xui As XUI 'ignore
	Public Tag As Object
	Public ImageView As B4XView
	Private pnl As B4XView
	Public pnlBackground As B4XView
	Private IVOffsetX, IVOffsetY As Double
	Private ImageRatio As Double
	#if B4A
	Private ScaleDetector As JavaObject
	Private PrevSpan As Float
	#Else If B4i
	Private PreNumberOfTouches As Int
	#End If
	Private TouchDown As Boolean 'ignore
	Private pnlBGStartPoint, pnlStartPoint As POPoint
	Public ClickThreshold As Int = 200
	Private ClickStart As Long
	Private DisableClickEvent As Boolean 'ignore
	
	Public cvsFG, cvsBG As B4XCanvas
	Type POPoint (X As Double, Y As Double)
	Type POPolygon (Points As List)
	Private CurrentPolygon As POPolygon
	Public PointColor, LineColor, FillColor, TempLineColor As Int
	Public PointRadius, LineWidth As Float
	Public Polygons As List
	Private Const FirstPointDistance As Double = 8
	Public ImageSize As POPoint
	Private ImageScale As Double
	Private FirstMoveDone As Boolean
	Private CurrentMousePoint As POPoint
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
	pnlBackground = xui.CreatePanel("")
	mBase.SetColorAndBorder(mBase.Color, 0, 0, 0)
	Dim IV As ImageView
	IV.Initialize("")
	ImageView = IV
	pnl = xui.CreatePanel("pnl")
	mBase.AddView(pnl, 0, 0, mBase.Width, mBase.Height)
	pnl.AddView(pnlBackground, 0, 0, mBase.Width, mBase.Height)
	pnlBackground.AddView(ImageView, 0, 0, mBase.Width, mBase.Height)
	cvsFG.Initialize(pnl)
	cvsBG.Initialize(pnl)
	pnlBackground.SendToBack
	#if B4J
	Dim jo As JavaObject = pnl
	Dim ScrollEvent As JavaObject = jo.CreateEventFromUI("javafx.event.EventHandler", "ScrollChanged", Null)
	jo.RunMethod("setOnScroll", Array(ScrollEvent))
	#Else If B4A
	Dim jo As JavaObject = pnl
	Dim TouchListener As Object = jo.CreateEvent("android.view.View$OnTouchListener", "TouchListener", False)
	jo.RunMethod("setOnTouchListener", Array(TouchListener))
	Dim ScaleListener As Object = jo.CreateEventFromUI("android.view.ScaleGestureDetector$OnScaleGestureListener", "ScaleListener", True)
	Dim ctxt As JavaObject
	ctxt.InitializeContext
	ScaleDetector.InitializeNewInstance("android.view.ScaleGestureDetector", Array(ctxt, ScaleListener))
	Dim version As JavaObject
	Dim sdk As Int = version.InitializeStatic("android.os.Build$VERSION").GetField("SDK_INT")
	If sdk >= 19 Then
		ScaleDetector.RunMethod("setQuickScaleEnabled", Array(False))
	End If
	#Else If B4i
	Dim nme As NativeObject = Me
	Dim no As NativeObject = pnl
	no.RunMethod("addGestureRecognizer:", Array(nme.RunMethod("CreateRecognizer", Null)))
	#end if
	CurrentPolygon = CreatePOPolygon
	PointColor = xui.PaintOrColorToColor(Props.Get("PointColor"))
	LineColor = xui.PaintOrColorToColor(Props.Get("LineColor"))
	FillColor = xui.PaintOrColorToColor(Props.Get("FillColor"))
	TempLineColor = xui.PaintOrColorToColor(Props.Get("TempLineColor"))
	PointRadius = Props.Get("PointRadius")
	LineWidth = Props.Get("LineWidth")
	Polygons = B4XCollections.CreateList
End Sub

#if B4J
Private Sub ScrollChanged_Event (MethodName As String, Args() As Object) As Object
	If MethodName = "handle" Then
		Dim ev As JavaObject = Args(0)
		Dim delta As Float = ev.RunMethod("getDeltaY", Null)
		Dim Zoom As Float
		If delta > 0 Then
			Zoom = 1.1
		Else
			Zoom = 0.9
		End If
		ZoomChanged(ev.RunMethod("getX", Null), ev.RunMethod("getY", Null), Zoom)
	End If
	Return Null
End Sub
#end if

Public Sub SetBitmap(bmp As B4XBitmap)
	If bmp.IsInitialized = False Then
		ImageView.SetBitmap(Null)
		Return
	Else
		ImageView.SetBitmap(bmp)
		ImageSize = CreatePOPoint(bmp.Width, bmp.Height)
	End If
	#if B4A
	Dim iv As ImageView = ImageView
	iv.Gravity = Gravity.FILL
	#End If
	ImageRatio = bmp.Width / bmp.Height
	Reset
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	pnl.SetLayoutAnimated(0, 0, 0, Width, Height)
	cvsFG.Resize(Width, Height)
	cvsBG.Resize(Width, Height)
	Reset
End Sub

Private Sub Reset
	pnlBackground.SetLayoutAnimated(0, 0, 0, mBase.Width, mBase.Height)
	If ImageView.GetBitmap.IsInitialized Then
		Dim ContainerWidth As Double = mBase.Width
		Dim ContainerHeight As Double = mBase.Height
		Dim ivr As Double = ContainerWidth / ContainerHeight
		If ImageRatio > ivr Then
			IVOffsetX = 0
			IVOffsetY = (ContainerHeight - 1 / ImageRatio * ContainerWidth) / 2 / ContainerHeight
		Else
			IVOffsetY = 0
			IVOffsetX = (ContainerWidth - ImageRatio * ContainerHeight) / 2 / ContainerWidth
		End If
		Dim left As Double = pnlBackground.Width * IVOffsetX
		Dim top As Double = pnlBackground.Height * IVOffsetY
		Dim ImageViewWidth As Double = pnlBackground.Width - 2 * left
		ImageView.SetLayoutAnimated(0, left, top, ImageViewWidth, pnlBackground.Height - 2 * top)
		ImageScale = ImageSize.X / ImageViewWidth
	Else
		ImageView.SetLayoutAnimated(0, 0, 0, mBase.Width, mBase.Width)
	End If
	Refresh
End Sub


Private Sub SetImageViewLayout
	Dim left As Double = pnlBackground.Width * IVOffsetX
	Dim top As Double = pnlBackground.Height * IVOffsetY
	Dim ImageViewWidth As Double = pnlBackground.Width - 2 * left
	ImageView.SetLayoutAnimated(0, left, top, pnlBackground.Width - 2 * left, pnlBackground.Height - 2 * top)
	ImageScale = ImageSize.X / ImageViewWidth
	DrawOverlay
End Sub

#if B4A
Private Sub TouchListener_Event (MethodName As String, Args() As Object) As Object
	if MethodName <> "onTouch" Then Return Null
	Dim MotionEvent As JavaObject = Args(1)
	If 1 = MotionEvent.RunMethod("getPointerCount", Null) Then
		Dim action As Int = MotionEvent.RunMethod("getAction", Null)
		If action = 0 Then ClickStart = DateTime.Now
		pnl_Touch(action, MotionEvent.RunMethod("getX", Null), MotionEvent.RunMethod("getY", Null))
	End If
	ScaleDetector.RunMethod("onTouchEvent", Array(MotionEvent))
	Return True
End Sub

Private Sub ScaleListener_Event (MethodName As String, Args() As Object) As Object
	Dim ScaleGestureDetector As JavaObject = Args(0)
	If ScaleGestureDetector.RunMethod("isInProgress", Null) = False Then
		Return True
	End If
	TouchDown = False
	Dim x As Float = ScaleGestureDetector.RunMethod("getFocusX", Null)
	Dim y As Float = ScaleGestureDetector.RunMethod("getFocusY", Null)
	Dim currentspan As Float = ScaleGestureDetector.RunMethod("getCurrentSpan", Null)
	If MethodName = "onScaleBegin" Then
		PrevSpan = currentspan
		pnl_Touch(pnl.TOUCH_ACTION_DOWN, x, y)
		Return True
	Else If MethodName = "onScaleEnd" Or currentspan = 0 Then
		Return True
	End If
	Dim delta As Float = Power(currentspan / PrevSpan, 2)
	PrevSpan = currentspan
	ZoomChanged(x, y, delta)
	Return True
End Sub
#else if B4i
Private Sub Pinch_Event (Pinch As Object)
	Dim rec As NativeObject = Pinch
	Dim points() As Float = rec.ArrayFromPoint(rec.RunMethod("locationInView:", Array(pnl)))
	Dim x As Float = points(0)
	Dim y As Float = points(1)
	Dim scale As Float = rec.GetField("scale").AsNumber
	Dim NumberOfTouches As Int = rec.GetField("numberOfTouches").AsNumber
	rec.SetField("scale", 1)
	Dim state As Int = rec.GetField("state").AsNumber
	Select state
		Case 1 'began
			DisableClickEvent = True
		Case 2 'changed
			If scale <> 1 Then
				ZoomChanged(x, y, scale)
			Else if NumberOfTouches = 1 Then
				If PreNumberOfTouches <> 1 Then
					pnl_Touch(pnl.TOUCH_ACTION_DOWN, x, y)
				Else
					pnl_Touch(pnl.TOUCH_ACTION_MOVE, x, y)
				End If
			End If
		Case 3
			DisableClickEvent = False
	End Select
	PreNumberOfTouches = NumberOfTouches
End Sub
#End If


Private Sub ZoomChanged (x As Int, y As Int, ZoomDelta As Float)
	Dim ivx As Float = x - pnlBackground.Left
	Dim ivy As Float = y - pnlBackground.Top
	ZoomDelta = Max(ZoomDelta, mBase.Width / pnlBackground.Width)
	pnlBackground.SetLayoutAnimated(0, x - ivx * ZoomDelta, y - ivy * ZoomDelta, pnlBackground.Width * ZoomDelta, pnlBackground.Height * ZoomDelta)
	SetImageViewLayout
	pnl_Touch(pnl.TOUCH_ACTION_MOVE_NOTOUCH, CurrentMousePoint.X, CurrentMousePoint.Y)
End Sub

Private Sub pnl_Touch (Action As Int, X1 As Float, Y1 As Float)
	If Action = pnl.TOUCH_ACTION_DOWN Then
		pnlBGStartPoint = CreatePOPoint(pnlBackground.Left, pnlBackground.Top)
		pnlStartPoint = CreatePOPoint(X1, Y1)
		TouchDown = True
		FirstMoveDone = False
		If xui.IsB4A = False Then ClickStart = DateTime.Now
	Else If Action = pnl.TOUCH_ACTION_MOVE Then
		If FirstMoveDone = False And Distance(CreatePOPoint(X1, Y1), pnlStartPoint) < 100 Then Return
		FirstMoveDone = True
		pnlBackground.Left = Min(0.5 * mBase.Width, pnlBGStartPoint.X + 1.2 * (X1 - pnlStartPoint.X))
		pnlBackground.Left = Max(-(pnlBackground.Width - 0.5 * mBase.Width), pnlBackground.Left)
		pnlBackground.Top = Min(0.5 * mBase.Height, pnlBGStartPoint.Y + 1.2 * (Y1 - pnlStartPoint.Y))
		pnlBackground.Top = Max(-(pnlBackground.Height - 0.5 * mBase.Height), pnlBackground.Top)
		SetImageViewLayout
	Else If Action = pnl.TOUCH_ACTION_MOVE_NOTOUCH Then
		CurrentMousePoint = CreatePOPoint(X1, Y1)
		cvsFG.ClearRect(cvsFG.TargetRect)
		If CurrentPolygon.Points.Size >= 1 Then
			Dim FirstPoint As POPoint = WorldToPnl(CurrentPolygon.Points.Get(0))
			cvsFG.DrawLine(FirstPoint.X, FirstPoint.Y, X1, Y1, TempLineColor, LineWidth)
			If CurrentPolygon.Points.Size >= 2 Then
				Dim LastPoint As POPoint = WorldToPnl(CurrentPolygon.Points.Get(CurrentPolygon.Points.Size - 1))
				cvsFG.DrawLine(LastPoint.X, LastPoint.Y, X1, Y1, TempLineColor, LineWidth)
			End If
			If Distance(FirstPoint, CurrentMousePoint) < FirstPointDistance And CurrentPolygon.Points.Size > 1 Then
				cvsFG.DrawCircle(FirstPoint.X, FirstPoint.Y, FirstPointDistance, xui.Color_Red, True, 0)
			End If
		End If
	Else if Action = pnl.TOUCH_ACTION_UP Then
		TouchDown = False
	Else
		'Log("touch cancelled")
	End If
End Sub

Private Sub pnl_MouseClicked (EventData As MouseEvent)
	Dim po As POPoint = CreatePOPoint(EventData.X, EventData.Y)
	If DateTime.Now - ClickStart < ClickThreshold And Distance(po, pnlStartPoint) < 50 Then
		Dim NewPoint As POPoint = PnlToWorld(CreatePOPoint(EventData.X, EventData.Y))
		If EventData.ClickCount = 2 Then
			ClosePolygon
		Else If CurrentPolygon.Points.Size > 0 And Distance(WorldToPnl(CurrentPolygon.Points.Get(0)), po) < FirstPointDistance Then
			ClosePolygon
		Else
			CurrentPolygon.Points.Add(NewPoint)
		End If
		DrawOverlay
		EventData.Consume
	End If
End Sub

Private Sub PnlToWorld (Screen As POPoint) As POPoint
	Return CreatePOPoint((Screen.X - pnlBackground.Left - ImageView.Left) * ImageScale, _
		(Screen.Y - pnlBackground.Top - ImageView.Top) * ImageScale)
End Sub

Private Sub WorldToPnl(World As POPoint) As POPoint
	Return CreatePOPoint(World.X / ImageScale + ImageView.Left + pnlBackground.Left, _
		World.Y / ImageScale + ImageView.Top + pnlBackground.Top)
End Sub

Private Sub DrawOverlay
	cvsBG.ClearRect(cvsBG.TargetRect)
	cvsFG.ClearRect(cvsFG.TargetRect)
	For Each Polygon In Polygons
		DrawPolygon(Polygon)
	Next
	DrawPolygon(CurrentPolygon)
End Sub

Private Sub DrawPolygon(polygon As POPolygon)
	Dim xx(polygon.Points.Size) As Double
	Dim yy(polygon.Points.Size) As Double
	For i = 0 To polygon.Points.Size - 1
		Dim p As POPoint = WorldToPnl(polygon.Points.Get(i))
		xx(i) = p.X
		yy(i) = p.Y
		If polygon.Points.Size > 1 Then
			Dim NextPoint As POPoint = WorldToPnl(polygon.Points.Get((i + 1) Mod polygon.Points.Size))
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


#if OBJC
- (NSObject*) CreateRecognizer{
 	 UIPinchGestureRecognizer  *rec = [[UIPinchGestureRecognizer  alloc] initWithTarget:self action:@selector(action:)];
	return rec;
}
-(void) action:(UIPanGestureRecognizer*)rec {
	[self.bi raiseEvent:nil event:@"pinch_event:" params:@[rec]];
}
#End If

Private Sub Distance(p1 As POPoint, p2 As POPoint) As Double
	Return Sqrt(Power(p1.X - p2.X, 2) + Power(p1.Y - p2.Y, 2))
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
	DrawOverlay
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