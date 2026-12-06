B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=10.7
@EndOfDesignText@
Private Sub Class_Globals
	Private xui As XUI
	
	Private TargetView As B4XView
	Private Overlay As B4XView

	Private bc As BitmapCreator
	Private GameTimer As Timer
    
	' Motor constants
	Private Const cameraInFront As Float = 3
	Private Const F As Float = 0.7
    
	' Game state variables
	Private x As Float = 0
	Private y As Float = 0
	Private z As Float = 0
	Private vy As Float = 0
	Private trackGap As Float = 0
	Private mouseDown As Float = 0
	Private trackSx As Int = 3
	Private trackSw As Int = 3
	Private mouseX As Float
	Private mouseJustPressed As Boolean = False
    
	' Dynamic list of track rows
	Private trackRows As List
End Sub

Public Sub Initialize (Parent As B4XView)
	
	' Visual container
	Dim iv As ImageView : iv.Initialize("")
	TargetView = iv
	Parent.AddView(TargetView, 0, 0, Parent.Width, Parent.Height)
	
	Overlay = xui.CreatePanel("Overlay")
	Parent.AddView(Overlay, 0, 0, TargetView.Width, TargetView.Height)
	
	' Initialize
	bc.Initialize(TargetView.Width, TargetView.Height)
	
	trackRows.Initialize
	mouseX = bc.mWidth / 2
	
	GameTimer.Initialize("GameTimer", 16) '~60 FPS
	GameTimer.Enabled = True
End Sub

Public Sub Resize (Width As Int, Height As Int)
	TargetView.SetLayoutAnimated(0, 0, 0, Width, Height)
	Overlay.SetLayoutAnimated(0, 0, 0, TargetView.Width, TargetView.Height)
	bc.Initialize(TargetView.Width, TargetView.Height)
	mouseX = bc.mWidth / 2
End Sub

Private Sub GameTimer_Tick
	Dim rect As B4XRect
    
	' 1. SKY AND STARS (500 horizontal strips)
	Private starColor As Int = HSL(0, 0, 99, 1)
	Dim bandH As Float = bc.mHeight / 250.0

	For i = 499 To 0 Step -1
		Private skyCol As Int = HSL(170 + (i / 9.0) + z, 70, 70 - (i / 9.0), 1)
		rect.Initialize(0, bc.mHeight * i / 500.0, bc.mWidth, (bc.mHeight * i / 500.0) + bandH)
		bc.DrawRect(rect, skyCol, True, 0)
        
		Dim sx As Float = ((i * i) + (z * i / 99.0)) Mod bc.mWidth
		Dim sy As Float = Power(i, 3.3) Mod bc.mHeight
		Dim sz As Float = (i Mod 4) * bc.mHeight / 500.0
		If sz > 0 Then
			rect.Initialize(sx, sy, sx + sz, sy + sz)
			bc.DrawRect(rect, starColor, True, 0)
		End If
	Next
    
	' 2. PROCEDURAL TRACK (from back to front)
	Dim rStart As Int = Floor(z + 40)
	Dim rEnd As Int = Floor(z)
    
	For r = rStart To rEnd + 1 Step -1
		Do While trackRows.Size <= r
			Dim idx As Int = trackRows.Size
			
			If trackGap < -8 And Rand < Min(0.2, idx / 10000.0) Then
				trackGap = 2 + Min(4, idx / 400.0)
			End If
			
			If Rand < 0.1 Then
				trackSw = 2 + Floor(Rand * 3)
				trackSx = Max(0, Min(7 - trackSw, trackSx - 2 + Floor(Rand * 5)))
			End If
			
			trackGap = trackGap - 1
            
			Dim row(7) As Boolean
			For j = 6 To 0 Step -1
				Dim isStartArea As Boolean = (idx < 35)
				Dim isPillar As Boolean = (Rand > 0.9)
				Dim isTrack As Boolean = (trackGap < 0) And (trackSx <= j) And (j < trackSx + trackSw) And (Rand > Min(0.2, z / 10000.0))
				row(j) = isStartArea Or isPillar Or isTrack
			Next
			trackRows.Add(row)
		Loop
        
		Dim currentRow() As Boolean = trackRows.Get(r)
		Dim hueBase As Float = 99 + (Bit.ShiftRight(r, 7) * 70)
		Dim dropHeight As Float = ((40 - r + z) / 30.0) * bc.mHeight
        
		For j = 1 To 0 Step -1
			For i = 6 To 0 Step -1
				If currentRow(i) Then
					Dim pA() As Float = Project(i - 3.5, 0, r - z)
					Dim pB() As Float = Project(i - 2.5, 0, r - z)
					Dim pE() As Float = Project(i - 3.5, 0, r - z + 1)
					Dim pF() As Float = Project(i - 2.5, 0, r - z + 1)
                    
					Dim checker As Int = Bit.And(r + i, 1)
                    
					If j = 1 Then
						' Back and sides
						Private backCol As Int = HSL(hueBase, 60, 30 + checker * 9, 1)
						rect.Initialize(pE(0), pE(1), pF(0), pE(1) + dropHeight)
						bc.DrawRect(rect, backCol, True, 0)
					Else
						' Front side
						Private frontCol As Int = HSL(hueBase, 60, 9 + checker * 5, 1)
						rect.Initialize(pA(0), pA(1), pB(0), pA(1) + dropHeight)
						bc.DrawRect(rect, frontCol, True, 0)
                        
						' Textured top surface
						Private topCol As Int = HSL(hueBase, 60, 60 + checker * 30, 1)
						FillQuad(pA(0), pA(1), pB(0), pB(1), pF(0), pF(1), pE(0), pE(1), topCol)
					End If
				End If
			Next
		Next
	Next
 
	' 3. PLAYER (Elliptical/circular shadow + Multilayer 3D sphere)
	Dim playerRowIdx As Int = Floor(z + cameraInFront)
	Dim playerColIdx As Int = Round(x + 3)
    
	If y >= 0 And playerRowIdx >= 0 And playerRowIdx < trackRows.Size Then
		Dim pRow() As Boolean = trackRows.Get(playerRowIdx)
		If playerColIdx >= 0 And playerColIdx < 7 And pRow(playerColIdx) Then
			Dim pShadow() As Float = Project(x, 0, cameraInFront)
			Dim shadowCol As Int = HSL(0, 0, 0, 0.5)
			Dim rx As Float = pShadow(2) / 4.0
			Dim ry As Float = pShadow(2) / 9.0
			DrawFilledEllipse(pShadow(0), pShadow(1), rx, ry, shadowCol)
		End If
	End If
	
	For i = 98 To 0 Step -1
		Private sphereCol As Int = HSL((z / 9.0) - (i / 3.0), 90, 99 - (i * 0.7), 1)
		Dim pSphere() As Float = Project(x + 0.1 - (i / 1000.0), y + 0.35 - (i / 1000.0), cameraInFront)
		Dim rad As Float = (i * pSphere(2)) / 300.0
		If rad > 0 Then
			bc.DrawCircle(pSphere(0), pSphere(1), rad, sphereCol, True, 0)
		End If
	Next
    
	' 4. PHYSICS AND COLLISIONS
	If y > -4 Then
		x = x + ((mouseX / bc.mWidth / 2.0) - 0.25)
		vy = vy - 0.006
		y = y + vy
		z = z + Min(0.5, 0.2 + (z / 5000.0))
        
		Dim landRowIdx As Int = Floor(z + cameraInFront)
		Dim landColIdx As Int = Round(x + 3)
		
		If y < 0 And y > -0.3 And landRowIdx >= 0 And landRowIdx < trackRows.Size Then
			Dim lRow() As Boolean = trackRows.Get(landRowIdx)
			If landColIdx >= 0 And landColIdx < 7 And lRow(landColIdx) Then
				vy = mouseDown
				y = vy
				If xui.IsB4A Or xui.IsB4i Then mouseDown = 0
			End If
		End If
	Else
		If mouseJustPressed Then
			ResetGame
		End If
	End If
    
	mouseJustPressed = False
    
	bc.SetBitmapToImageView(bc.Bitmap, TargetView)
End Sub

' 3D Projection Calculation
Private Sub Project(px As Float, py As Float, dz As Float) As Float()
	Dim s As Float = (bc.mHeight * F) / dz
	Dim curve As Float = (Power(dz - cameraInFront, 2) / 50.0) * Cos((z + dz) / 49.0)
	Dim screenX As Float = (bc.mWidth / 2.0) + (px - x + curve) * s
	Dim screenY As Float = (bc.mHeight / 2.0) - (py - 2.0 + (dz * dz) / 50.0) * s
	Return Array As Float(screenX, screenY, s)
End Sub

' Scanline rasterizer
Private Sub FillQuad(x1 As Float, y1 As Float, x2 As Float, y2 As Float, x3 As Float, y3 As Float, x4 As Float, y4 As Float, Col As Int)
	Dim minY As Float = Min(Min(y1, y2), Min(y3, y4))
	Dim maxY As Float = Max(Max(y1, y2), Max(y3, y4))
    
	Dim iMinY As Int = Max(0, Floor(minY))
	Dim iMaxY As Int = Min(bc.mHeight - 1, Ceil(maxY))
    
	If iMinY > iMaxY Then Return
    
	For yCoord = iMinY To iMaxY
		Dim xLeft As Float = GetXAtY(x1, y1, x4, y4, yCoord)
		Dim xRight As Float = GetXAtY(x2, y2, x3, y3, yCoord)
        
		If xLeft > xRight Then
			Dim temp As Float = xLeft
			xLeft = xRight
			xRight = temp
		End If
        
		Dim ixL As Int = Max(0, Floor(xLeft))
		Dim ixR As Int = Min(bc.mWidth - 1, Ceil(xRight))
        
		If ixL <= ixR Then
			bc.DrawLine(ixL, yCoord, ixR, yCoord, Col, 1)
		End If
	Next
End Sub

Private Sub GetXAtY(xa As Float, ya As Float, xb As Float, yb As Float, yc As Float) As Float
	If Abs(yb - ya) < 0.001 Then Return xa
	Return xa + (xb - xa) * (yc - ya) / (yb - ya)
End Sub


' Draw a filled ellipse (or a circle, if rx = ry) using scan lines.
Private Sub DrawFilledEllipse(cx As Float, cy As Float, rx As Float, ry As Float, Col As Int)
	If rx <= 0 Or ry <= 0 Then Return
	Dim iMinY As Int = Max(0, Floor(cy - ry))
	Dim iMaxY As Int = Min(bc.mHeight - 1, Ceil(cy + ry))
    
	For yCoord = iMinY To iMaxY
		Dim dy As Float = (yCoord - cy) / ry
		Dim inside As Float = 1.0 - (dy * dy)
		If inside >= 0 Then
			Dim halfW As Float = rx * Sqrt(inside)
			Dim ixL As Int = Max(0, Floor(cx - halfW))
			Dim ixR As Int = Min(bc.mWidth - 1, Ceil(cx + halfW))
			If ixL <= ixR Then
				bc.DrawLine(ixL, yCoord, ixR, yCoord, Col, 1)
			End If
		End If
	Next
End Sub

Public Sub ResetGame
	x = 0: y = 0: z = 0: vy = 0: trackGap = 0
	trackSx = 3: trackSw = 3
	trackRows.Clear
End Sub

' Touch and mouse controls
Private Sub Overlay_Touch (Action As Int, XPos As Float, YPos As Float)
	mouseX = XPos
	Select Action
		Case Overlay.TOUCH_ACTION_DOWN
			mouseDown = 0.1
			mouseJustPressed = True
		Case Overlay.TOUCH_ACTION_MOVE
			mouseX = XPos
		Case Overlay.TOUCH_ACTION_UP
			mouseDown = 0
	End Select
End Sub

' -------------------------
' Helper
' -------------------------

' Floating-point random number generator (0.0, 1.0)
Private Sub Rand As Float
	Return Rnd(0, 1000000) / 1000000.0
End Sub

' Convert HSL to color integer
Private Sub HSL(h As Float, s As Float, l As Float, alpha As Float) As Int
	h = h Mod 360
	If h < 0 Then h = h + 360
	s = Max(0, Min(100, s)) / 100.0
	l = Max(0, Min(100, l)) / 100.0
    
	Dim c As Float = (1.0 - Abs(2.0 * l - 1.0)) * s
	Dim xVal As Float = c * (1.0 - Abs(((h / 60.0) Mod 2) - 1.0))
	Dim m As Float = l - c / 2.0
	Dim r1, g1, b1 As Float
    
	If h < 60 Then
		r1 = c: g1 = xVal: b1 = 0
	Else If h < 120 Then
		r1 = xVal: g1 = c: b1 = 0
	Else If h < 180 Then
		r1 = 0: g1 = c: b1 = xVal
	Else If h < 240 Then
		r1 = 0: g1 = xVal: b1 = c
	Else If h < 300 Then
		r1 = xVal: g1 = 0: b1 = c
	Else
		r1 = c: g1 = 0: b1 = xVal
	End If
	
	Dim aa As Int = Max(0, Min(255, Round(alpha * 255)))
	Dim rr As Int = Max(0, Min(255, Round((r1 + m) * 255)))
	Dim gg As Int = Max(0, Min(255, Round((g1 + m) * 255)))
	Dim bb As Int = Max(0, Min(255, Round((b1 + m) * 255)))
	
	Return xui.Color_ARGB(aa, rr, gg, bb)
End Sub
