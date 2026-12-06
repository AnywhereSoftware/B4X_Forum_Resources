B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: Seen

'Internal helper of the ModernUI charts (not a public component): raises EventName_Seen once, the first time part
'of a view is visible on the screen (so an entrance animation plays when a chart scrolls into view, not before).
'It listens to the scroll and layout events of the window instead of polling, so a page full of charts that are
'still out of sight costs nothing while it is not scrolling.
Sub Class_Globals
	Private mCallback As Object
	Private mEvent As String
	Private mTarget As B4XView
	Private scrollListener, layoutListener As Object
	Private mWatching As Boolean
	Private mPolling As Int
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
End Sub

'Starts watching Target. If it is already visible, Seen is raised before Watch returns.
Public Sub Watch (Target As B4XView)
	StopWatching
	mTarget = Target
	If MUNative.IsOnScreen(mTarget) Then
		FireSeen
		Return
	End If
	Try
		Dim jo As JavaObject = mTarget
		Dim observer As JavaObject = jo.RunMethod("getViewTreeObserver", Null)
		scrollListener = observer.CreateEvent("android.view.ViewTreeObserver$OnScrollChangedListener", "scrolled", Null)
		observer.RunMethod("addOnScrollChangedListener", Array(scrollListener))
		layoutListener = observer.CreateEvent("android.view.ViewTreeObserver$OnGlobalLayoutListener", "laidout", Null)
		observer.RunMethod("addOnGlobalLayoutListener", Array(layoutListener))
		mWatching = True
	Catch
		Log("MUVisibility.Watch: " & LastException.Message)
		Poll
	End Try
End Sub

Public Sub StopWatching
	mPolling = mPolling + 1
	If mWatching And mTarget.IsInitialized Then
		Try
			Dim jo As JavaObject = mTarget
			Dim observer As JavaObject = jo.RunMethod("getViewTreeObserver", Null)
			'A detached view has no live observer, and then there is nothing to remove.
			observer.RunMethod("removeOnScrollChangedListener", Array(scrollListener))
			observer.RunMethod("removeOnGlobalLayoutListener", Array(layoutListener))
		Catch
			mWatching = False
		End Try
	End If
	mWatching = False
End Sub

Private Sub scrolled_Event (MethodName As String, Args() As Object) As Object
	If MethodName = "onScrollChanged" Then Check
	Return Null
End Sub

Private Sub laidout_Event (MethodName As String, Args() As Object) As Object
	If MethodName = "onGlobalLayout" Then Check
	Return Null
End Sub

Private Sub Check
	If mWatching = False Or mTarget.IsInitialized = False Then Return
	If MUNative.IsOnScreen(mTarget) Then
		StopWatching
		FireSeen
	End If
End Sub

'Plan B when the observer cannot be reached: look every 300 ms for a few minutes.
Private Sub Poll
	mPolling = mPolling + 1
	Dim token As Int = mPolling
	Dim waited As Int = 0
	Do While waited < 1000
		Sleep(300)
		If token <> mPolling Then Return
		If mTarget.IsInitialized And MUNative.IsOnScreen(mTarget) Then
			FireSeen
			Return
		End If
		waited = waited + 1
	Loop
End Sub

Private Sub FireSeen
	If MUNative.HasSub(mCallback, mEvent & "_Seen", 0) Then CallSub(mCallback, mEvent & "_Seen")
End Sub
