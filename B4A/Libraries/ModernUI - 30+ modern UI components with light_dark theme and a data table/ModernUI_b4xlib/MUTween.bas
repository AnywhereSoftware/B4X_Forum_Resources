B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: Frame (Fraction As Float)
#Event: Done

'Internal animation clock of the ModernUI charts (not a public component): a native ValueAnimator (a 16 ms Timer on B4J) that raises
'EventName_Frame with a linear fraction from 0 to 1 on every screen refresh (so it follows 60, 90 or 120 Hz)
'and EventName_Done at the end. Easing is applied by the caller with MUChartKit.Ease.
Sub Class_Globals
	Private mCallback As Object
	Private mEvent As String
#if B4A
	Private anim As JavaObject
#else if B4J
	Private tm As Timer
	Private startMs As Long
	Private mDuration As Int
#end if
	Private mRunning As Boolean
	Private mLastFraction As Float
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
End Sub

Public Sub getRunning As Boolean
	Return mRunning
End Sub

'Last fraction delivered.
Public Sub getFraction As Float
	Return mLastFraction
End Sub

'Starts from 0. DurationMs 0 (or reduced motion) jumps straight to the end: Frame(1) then Done, before Start returns.
Public Sub Start (DurationMs As Int, DelayMs As Int)
	Cancel
	If DurationMs <= 0 Then
		mLastFraction = 1
		RaiseFrame(1)
		RaiseDone
		Return
	End If
#if B4A
	Try
		Dim values As JavaObject
		values.InitializeStatic("android.animation.ValueAnimator")
		Dim range() As Float = Array As Float(0, 1)
		anim = values.RunMethod("ofFloat", Array(range))
		Dim linear As JavaObject
		linear.InitializeNewInstance("android.view.animation.LinearInterpolator", Null)
		anim.RunMethod("setInterpolator", Array(linear))
		Dim millis As Long = DurationMs
		anim.RunMethod("setDuration", Array(millis))
		If DelayMs > 0 Then
			Dim delay As Long = DelayMs
			anim.RunMethod("setStartDelay", Array(delay))
		End If
		Dim listener As Object = anim.CreateEvent("android.animation.ValueAnimator$AnimatorUpdateListener", "tw", Null)
		anim.RunMethod("addUpdateListener", Array(listener))
		mRunning = True
		mLastFraction = 0
		anim.RunMethod("start", Null)
	Catch
		Log("MUTween.Start: " & LastException.Message)
		mRunning = False
		mLastFraction = 1
		RaiseFrame(1)
		RaiseDone
	End Try
#else if B4J
	If tm.IsInitialized = False Then tm.Initialize("tm", 16)
	mDuration = DurationMs
	startMs = DateTime.Now + DelayMs
	mRunning = True
	mLastFraction = 0
	tm.Enabled = True
#end if
End Sub

'Stops without raising anything.
Public Sub Cancel
#if B4A
	If anim.IsInitialized Then
		Try
			anim.RunMethod("removeAllUpdateListeners", Null)
			anim.RunMethod("cancel", Null)
		Catch
			Log("MUTween.Cancel: " & LastException.Message)
		End Try
	End If
#else if B4J
	If tm.IsInitialized Then tm.Enabled = False
#end if
	mRunning = False
End Sub

#if B4J
Private Sub tm_Tick
	If mRunning = False Then
		tm.Enabled = False
		Return
	End If
	Dim elapsed As Long = DateTime.Now - startMs
	If elapsed < 0 Then Return
	Dim f As Float = Min(1, elapsed / mDuration)
	mLastFraction = f
	RaiseFrame(f)
	If f >= 1 And mRunning Then
		mRunning = False
		tm.Enabled = False
		RaiseDone
	End If
End Sub
#end if

#if B4A
Private Sub tw_Event (MethodName As String, Args() As Object) As Object
	If MethodName <> "onAnimationUpdate" Or mRunning = False Then Return Null
	Dim source As JavaObject = Args(0)
	Dim f As Float = source.RunMethod("getAnimatedFraction", Null)
	mLastFraction = f
	RaiseFrame(f)
	If f >= 1 And mRunning Then
		mRunning = False
		RaiseDone
	End If
	Return Null
End Sub
#end if

Private Sub RaiseFrame (Fraction As Float)
	If MUNative.HasSub(mCallback, mEvent & "_Frame", 1) Then CallSub2(mCallback, mEvent & "_Frame", Fraction)
End Sub

Private Sub RaiseDone
	If MUNative.HasSub(mCallback, mEvent & "_Done", 0) Then CallSub(mCallback, mEvent & "_Done")
End Sub
