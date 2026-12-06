B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: Closed

'ModernUI popover (ReUI look): a small card that opens next to an anchor view, over the page, with
'whatever you put in it. Below the anchor when it fits, above it otherwise. Tapping outside closes it;
'call HandleBack from Activity_KeyPress for the back button. MUMenu and MUDatePicker are built on it.
'
'    Dim pop As MUPopover
'    pop.Initialize(Me, "pop")
'    Dim card As B4XView = pop.Show(infoButton.mBase, 240dip, 120dip)   'the panel to fill
'    'add your views to card
Sub Class_Globals
	Private xui As XUI
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private mAlign As String = "start"
	Private mCancelable As Boolean = True
	Private mOpen As Boolean
	Private mOverlayRoot, scrim, popup As B4XView
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
End Sub

'Opens the popover next to Anchor and returns its panel (Width x Height, with the card look). It is
'made smaller if the screen is smaller. Align "start" lines its left edge up with the anchor and
'"end" lines its right edge up (for a button at the right of the screen).
Public Sub Show (Anchor As B4XView, Width As Int, Height As Int) As B4XView
	If mOpen Then Remove
	Dim root As B4XView = mOverlayRoot
	If root.IsInitialized = False Then root = MUOverlay.FindRoot(Anchor)
	mOpen = True
	scrim = xui.CreatePanel("scrim")
	scrim.Color = xui.Color_Transparent
	root.AddView(scrim, 0, 0, root.Width, root.Height)
	Dim pos() As Int = MUOverlay.PositionIn(root, Anchor)
	Dim w As Int = Min(Width, root.Width - 16dip)
	Dim h As Int = Min(Height, root.Height - 16dip)
	Dim left As Int = pos(0)
	If mAlign = "end" Then left = pos(0) + Anchor.Width - w
	left = Max(8dip, Min(left, root.Width - w - 8dip))
	Dim top As Int = MUOverlay.PopupTop(pos(1), pos(1) + Anchor.Height, h, root.Height)
	popup = xui.CreatePanel("")
	scrim.AddView(popup, left, top, w, h)
	popup.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.ControlRadius + 2dip)
	MUNative.SetClickable(popup, True)
	popup.Alpha = 0
	popup.SetAlphaAnimated(MUNative.Duration(120), 1)
	Return popup
End Sub

Private Sub scrim_Click
	If mCancelable Then Close
End Sub
#if B4J
Private Sub scrim_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then scrim_Click
End Sub
#end if

'Closes the popover. Closed is raised.
Public Sub Close
	If mOpen = False Then Return
	Remove
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_Closed", 0) Then
		CallSub(mCallback, mEventName & "_Closed")
	End If
End Sub

Private Sub Remove
	mOpen = False
	If scrim.IsInitialized Then scrim.RemoveViewFromParent
End Sub

Public Sub IsOpen As Boolean
	Return mOpen
End Sub

'Call it from Activity_KeyPress: closes the popover and returns True when the back button was used on it.
Public Sub HandleBack As Boolean
	If mOpen And mCancelable Then
		Close
		Return True
	End If
	Return mOpen
End Sub

'start (default) or end: which edge of the popover lines up with the anchor.
Public Sub setAlign (Value As String)
	If Value.ToLowerCase = "end" Then mAlign = "end" Else mAlign = "start"
End Sub

Public Sub getAlign As String
	Return mAlign
End Sub

'False makes the popover ignore taps outside it and the back button. Default True.
Public Sub setCancelable (Value As Boolean)
	mCancelable = Value
End Sub

Public Sub getCancelable As Boolean
	Return mCancelable
End Sub

'The layout that receives the popover. By default the top-most layout above the anchor is used.
Public Sub setOverlayRoot (Value As B4XView)
	mOverlayRoot = Value
End Sub

Public Sub Dispose
	Remove
End Sub
