B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Internal math of the ModernUI charts (not a public component): easing, axis scales, number formats and the
'smooth curve through the points of a line. Plain numbers only, nothing here touches a view.
Sub Process_Globals
	Private mDensity As Float
	Private mScaled As Float
End Sub

'-------------------------------------------------------------------------------------------------
' Units
'-------------------------------------------------------------------------------------------------

Private Sub ReadMetrics
	If mDensity > 0 Then Return
	mDensity = 100dip / 100
	mScaled = mDensity
#if B4A
	Try
		Dim ctxt As JavaObject
		ctxt.InitializeContext
		Dim res As JavaObject = ctxt.RunMethod("getResources", Null)
		Dim metrics As JavaObject = res.RunMethod("getDisplayMetrics", Null)
		Dim sd As Float = metrics.GetField("scaledDensity")
		If sd > 0 Then mScaled = sd
	Catch
		Log("MUChartKit.ReadMetrics: " & LastException.Message)
	End Try
#end if
End Sub

'Density independent pixels as a float (1dip rounds to a whole number).
Public Sub Dp (Value As Float) As Float
	ReadMetrics
	Return Value * mDensity
End Sub

'Scaled pixels (text size that follows the font scale of the system) as a float of pixels.
Public Sub Sp (Value As Float) As Float
	ReadMetrics
	Return Value * mScaled
End Sub

'-------------------------------------------------------------------------------------------------
' Easing
'-------------------------------------------------------------------------------------------------

'The ReUI entrance curve, cubic-bezier(0.22, 1, 0.36, 1): fast start, long soft landing. T and the result go from 0 to 1.
Public Sub Ease (T As Float) As Float
	If T <= 0 Then Return 0
	If T >= 1 Then Return 1
	Dim x1 As Double = 0.22
	Dim y1 As Double = 1
	Dim x2 As Double = 0.36
	Dim y2 As Double = 1
	Dim lo As Double = 0
	Dim hi As Double = 1
	Dim u As Double = T
	For i = 1 To 14
		Dim x As Double = Bezier(u, x1, x2)
		If x < T Then lo = u Else hi = u
		u = (lo + hi) / 2
	Next
	Return Bezier(u, y1, y2)
End Sub

Private Sub Bezier (U As Double, P1 As Double, P2 As Double) As Double
	Dim inv As Double = 1 - U
	Return 3 * inv * inv * U * P1 + 3 * inv * U * U * P2 + U * U * U
End Sub

Public Sub Lerp (A As Double, B As Double, T As Double) As Double
	Return A + (B - A) * T
End Sub

'Part of the 0..1 clock that belongs to an item that starts at Start and lasts Length (both 0..1 of the clock).
Public Sub Slice (T As Float, Start As Float, Length As Float) As Float
	If Length <= 0 Then
		If T >= Start Then Return 1
		Return 0
	End If
	Dim v As Float = (T - Start) / Length
	If v < 0 Then Return 0
	If v > 1 Then Return 1
	Return v
End Sub

'-------------------------------------------------------------------------------------------------
' Scales
'-------------------------------------------------------------------------------------------------

Private Sub NiceNumber (Range As Double, RoundIt As Boolean) As Double
	Dim exponent As Double = Floor(Logarithm(Range, 10))
	Dim magnitude As Double = Power(10, exponent)
	Dim f As Double = Range / magnitude
	Dim nf As Double
	If RoundIt Then
		If f < 1.5 Then
			nf = 1
		Else If f < 3 Then
			nf = 2
		Else If f < 7 Then
			nf = 5
		Else
			nf = 10
		End If
	Else
		If f <= 1 Then
			nf = 1
		Else If f <= 2 Then
			nf = 2
		Else If f <= 5 Then
			nf = 5
		Else
			nf = 10
		End If
	End If
	Return nf * magnitude
End Sub

'A tidy axis for data between MinValue and MaxValue with about TargetTicks lines: Array(axisMin, axisMax, step).
Public Sub NiceScale (MinValue As Double, MaxValue As Double, TargetTicks As Int) As Double()
	Dim lo As Double = MinValue
	Dim hi As Double = MaxValue
	If hi < lo Then
		Dim swap As Double = lo
		lo = hi
		hi = swap
	End If
	If hi - lo < 0.0000001 Then
		Dim pad As Double = Max(1, Abs(hi) * 0.1)
		lo = lo - pad
		hi = hi + pad
	End If
	Dim ticks As Int = Max(2, TargetTicks)
	Dim span As Double = NiceNumber(hi - lo, False)
	Dim unitStep As Double = NiceNumber(span / (ticks - 1), True)
	Dim axisMin As Double = Floor(lo / unitStep) * unitStep
	Dim axisMax As Double = Ceil(hi / unitStep) * unitStep
	Return Array As Double(axisMin, axisMax, unitStep)
End Sub

'-------------------------------------------------------------------------------------------------
' Numbers
'-------------------------------------------------------------------------------------------------

'Formats Value with a pattern made of an optional prefix, a number part and an optional suffix, for example
'"$#,##0", "0.0%", "#,##0.00 USD" or "0 ms". The number part decides the decimals (zeros after the point are
'always shown, # ones only when needed) and whether thousands are grouped. An empty pattern gives a plain number.
'Compact turns 1250 into 1.3K and 2400000 into 2.4M before the prefix and suffix are added.
Public Sub FormatValue (Value As Double, Pattern As String, Compact As Boolean) As String
	Dim prefix, suffix As String
	Dim minFrac, maxFrac As Int
	Dim grouping As Boolean = False
	Dim hasPattern As Boolean = False
	Dim first As Int = -1
	Dim last As Int = -1
	For i = 0 To Pattern.Length - 1
		Dim ch As String = Pattern.SubString2(i, i + 1)
		If ch = "#" Or ch = "0" Then
			If first = -1 Then first = i
			last = i
		Else If (ch = "," Or ch = ".") And first <> -1 Then
			last = Max(last, i)
		End If
	Next
	If first >= 0 Then
		hasPattern = True
		prefix = Pattern.SubString2(0, first)
		suffix = Pattern.SubString(last + 1)
		Dim core As String = Pattern.SubString2(first, last + 1)
		grouping = core.Contains(",")
		Dim dot As Int = core.IndexOf(".")
		If dot >= 0 Then
			For i = dot + 1 To core.Length - 1
				Dim c As String = core.SubString2(i, i + 1)
				If c = "0" Then
					minFrac = minFrac + 1
					maxFrac = maxFrac + 1
				Else If c = "#" Then
					maxFrac = maxFrac + 1
				End If
			Next
		End If
	End If
	Dim body As String
	If Compact Then
		Dim a As Double = Abs(Value)
		Dim unit As String = ""
		Dim scaled As Double = Value
		If a >= 1000000000 Then
			scaled = Value / 1000000000
			unit = "B"
		Else If a >= 1000000 Then
			scaled = Value / 1000000
			unit = "M"
		Else If a >= 1000 Then
			scaled = Value / 1000
			unit = "K"
		End If
		If unit = "" Then
			body = NumberFormat2(Value, 1, Max(maxFrac, 0), minFrac, False)
		Else
			body = NumberFormat2(scaled, 1, 1, 0, False) & unit
		End If
	Else If hasPattern Then
		body = NumberFormat2(Value, 1, maxFrac, minFrac, grouping)
	Else
		body = NumberFormat2(Value, 1, 2, 0, False)
	End If
	Return prefix & body & suffix
End Sub

'-------------------------------------------------------------------------------------------------
' Curves
'-------------------------------------------------------------------------------------------------

Private Sub Sign (V As Double) As Double
	If V > 0 Then Return 1
	If V < 0 Then Return -1
	Return 0
End Sub

'Slopes of a smooth curve through the points that never overshoots them (monotone cubic, the same as
'd3.curveMonotoneX). Xs must grow. Together with the points they give the control points of each segment:
'(x0 + dx/3, y0 + t0*dx/3) and (x1 - dx/3, y1 - t1*dx/3), where dx = x1 - x0.
Public Sub Tangents (Xs() As Double, Ys() As Double) As Double()
	Dim n As Int = Xs.Length
	Dim t(n) As Double
	If n < 2 Then Return t
	Dim h(n - 1), s(n - 1) As Double
	For i = 0 To n - 2
		h(i) = Xs(i + 1) - Xs(i)
		If h(i) = 0 Then s(i) = 0 Else s(i) = (Ys(i + 1) - Ys(i)) / h(i)
	Next
	If n = 2 Then
		t(0) = s(0)
		t(1) = s(0)
		Return t
	End If
	For i = 1 To n - 2
		Dim p As Double = (s(i - 1) * h(i) + s(i) * h(i - 1)) / (h(i - 1) + h(i))
		Dim m As Double = Min(Abs(s(i - 1)), Min(Abs(s(i)), 0.5 * Abs(p)))
		t(i) = (Sign(s(i - 1)) + Sign(s(i))) * m
	Next
	t(0) = (3 * s(0) - t(1)) / 2
	t(n - 1) = (3 * s(n - 2) - t(n - 2)) / 2
	Return t
End Sub
