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
	Private mRoot As B4XView
	Private mAC As AnimationClock
	Private mReport As Timer
	Private mAutoPause As Boolean = True
	Private mWasRunning As Boolean
	Private mFirstTick As Boolean
	Private mRestartInTick As Boolean
	Private mThrowInTick As Boolean
	Private mTicks As Int
	Private mZeroTicks As Int
	Private mSumDt As Long
	Private mMaxDt As Long
	Private mAutoPauseButton As B4XView
	Private Button1 As B4XView

	Private Const txtRestart As String = "Stop + Start inside Tick"
	Private Const txtThrow As String = "Exception inside Tick"
	Private Const txtAutoPauseOn As String = "Auto pause: ON"
	Private Const txtAutoPauseOff As String = "Auto pause: OFF"
	Private Const txtStart As String = "start"
	Private Const txtStop As String = "stop"
End Sub

' Test page for AnimationClock 0.11 (CreateEvent instead of CreateEventFromUI on B4A).
' Logs a report every second: ticks per second, average and max ElapsedTime,
' and the number of ticks with ElapsedTime below 1 ms (sign of two callback chains).
' On the first Tick after Start it logs whether the Tick runs on the UI thread and
' whether it is called directly from Choreographer.doFrame (B4A) or AnimationTimer (B4J).
Public Sub Initialize
End Sub

'This event will be called once, before the page becomes visible.
Private Sub B4XPage_Created (Root1 As B4XView)
	mRoot = Root1
	mRoot.LoadLayout("MainPage")
	mAC.Initialize("AC", Me)
	mReport.Initialize("Report", 1000)
	mReport.Enabled = True
	AddTestButton(txtRestart, "restart", 0)
	AddTestButton(txtThrow, "throw", 1)
	mAutoPauseButton = AddTestButton(txtAutoPauseOn, "autopause", 2)
	UpdateButton1
End Sub

' Adds a test button at the bottom of the page.
' Text - button text. Tag - identifies the button in btnTest_Click.
' Index - 0 is the lowest button.
' Returns the button as B4XView.
Private Sub AddTestButton(Text As String, Tag As String, Index As Int) As B4XView
	Dim b As Button
	b.Initialize("btnTest")
	Dim xb As B4XView = b
	xb.Text = Text
	xb.Tag = Tag
	mRoot.AddView(xb, 10dip, mRoot.Height - (Index + 1) * 60dip, mRoot.Width - 20dip, 50dip)
	Return xb
End Sub

Private Sub btnTest_Click
	Dim xb As B4XView = Sender
	Select xb.Tag
		Case "restart"
			mRestartInTick = True
		Case "throw"
			mThrowInTick = True
		Case "autopause"
			mAutoPause = Not(mAutoPause)
			mAutoPauseButton.Text = IIf(mAutoPause, txtAutoPauseOn, txtAutoPauseOff)
			Log($"Auto pause = ${mAutoPause}"$)
	End Select
End Sub

Private Sub B4XPage_Background
	Log($"B4XPage_Background, Running=${mAC.Running}, auto pause=${mAutoPause}"$)
	If mAutoPause Then
		mWasRunning = mAC.Running
		If mWasRunning Then mAC.Stop
	End If
	UpdateButton1
End Sub

Private Sub B4XPage_Foreground
	Log($"B4XPage_Foreground, Running=${mAC.Running}, auto pause=${mAutoPause}"$)
	ResetCounters
	If mAutoPause And mWasRunning Then
		mWasRunning = False
		mFirstTick = True
		mAC.Start
	End If
	UpdateButton1
End Sub

Private Sub Button1_Click
	If mAC.Running Then
		mAC.Stop
		Log("Stop")
	Else
		ResetCounters
		mFirstTick = True
		mAC.Start
		Log("Start")
	End If
	UpdateButton1
End Sub

' Sets the Button1 text to match the clock state: txtStart when stopped, txtStop when running.
Private Sub UpdateButton1
	Button1.Text = IIf(mAC.Running, txtStop, txtStart)
End Sub

' Raised once per display frame by AnimationClock.
' ElapsedTime - time since the previous frame in microseconds (µs).
Private Sub AC_Tick(ElapsedTime As Long)
	If mFirstTick Then
		mFirstTick = False
		LogThreadInfo
	End If

	mTicks = mTicks + 1
	mSumDt = mSumDt + ElapsedTime
	mMaxDt = Max(mMaxDt, ElapsedTime)
	If ElapsedTime < 1000 Then mZeroTicks = mZeroTicks + 1

	If mRestartInTick Then
		mRestartInTick = False
		Log("Stop + Start called inside Tick")
		mAC.Stop
		mAC.Start
		Return
	End If

	If mThrowInTick Then
		mThrowInTick = False
		Log("Throwing NumberFormatException inside Tick")
		Dim s As String = "not a number"
		Dim n As Int = s
		Log(n)
	End If
End Sub

' Logs whether the current Tick runs on the UI thread and whether it is called
' directly from the frame source (Choreographer.doFrame on B4A, AnimationTimer on B4J),
' followed by the top of the stack trace.
Private Sub LogThreadInfo
	#If B4A
	Dim jl As JavaObject
	jl.InitializeStatic("android.os.Looper")
	Dim mainLooper As JavaObject = jl.RunMethodJO("getMainLooper", Null)
	Dim myLooper As JavaObject = jl.RunMethodJO("myLooper", Null)
	Log($"On UI thread: ${mainLooper.RunMethod("equals", Array(myLooper))}"$)
	Dim marker As String = "android.view.Choreographer.doFrame"
	#Else If B4J
	Dim jp As JavaObject
	jp.InitializeStatic("javafx.application.Platform")
	Log($"On UI thread: ${jp.RunMethod("isFxApplicationThread", Null)}"$)
	Dim marker As String = "AnimationTimer"
	#End If

	Dim jt As JavaObject
	jt.InitializeStatic("java.lang.Thread")
	Dim th As JavaObject = jt.RunMethodJO("currentThread", Null)
	Dim st() As Object = th.RunMethod("getStackTrace", Null)
	Dim found As Boolean = False
	Dim sb As StringBuilder
	sb.Initialize
	For i = 0 To Min(st.Length, 25) - 1
		Dim line As String = st(i)
		sb.Append(line).Append(CRLF)
	Next
	For Each o As Object In st
		Dim line2 As String = o
		If line2.Contains(marker) Then found = True
	Next
	Log($"Called from ${marker}: ${found}"$)
	Log(sb.ToString)
End Sub

' Logs the statistics for the last second and flags failures.
Private Sub Report_Tick
	Dim avg As Long = 0
	If mTicks > 0 Then avg = mSumDt / mTicks
	Log($"Running=${mAC.Running} ticks/s=${mTicks} avg=${avg} µs max=${mMaxDt} µs dt<1ms=${mZeroTicks}"$)
	If mAC.Running And mTicks = 0 Then Log("FAIL: Running is True but no Tick in the last second (loop has died)")
	If mZeroTicks > 0 Then Log("FAIL: ticks with ElapsedTime < 1 ms (more than one callback chain)")
	ResetCounters
End Sub

' Resets the per-second statistics.
Private Sub ResetCounters
	mTicks = 0
	mZeroTicks = 0
	mSumDt = 0
	mMaxDt = 0
End Sub
