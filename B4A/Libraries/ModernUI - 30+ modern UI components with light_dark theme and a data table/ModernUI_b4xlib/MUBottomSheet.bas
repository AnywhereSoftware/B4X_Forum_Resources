B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: Closed

'ModernUI bottom sheet (ReUI "sheet"/"drawer"): a panel that slides up from the bottom over a dimmed
'page, with a drag handle and an optional title. Drag it down, tap outside or press back to close.
'
'    Dim sheet As MUBottomSheet
'    sheet.Initialize(Me, "sheet")
'    Dim content As B4XView = sheet.Show(Activity, "Share", 120dip)   'returns the panel of the content
'    'put your views in content, it is as wide as the sheet minus 16dip on each side
'    ...
'    Sub Activity_KeyPress (KeyCode As Int) As Boolean
'        If KeyCode = KeyCodes.KEYCODE_BACK Then Return sheet.HandleBack
'        Return False
'    End Sub
'
'ContentHeight is the height of the content you will add; the sheet adds the handle, the title and a
'bottom margin. It never gets taller than 90 % of the screen. Closed is raised when it is gone.
Sub Class_Globals
	Private xui As XUI
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private mRoot, scrim, sheet, grip As B4XView
	Private mOpen As Boolean
	Private mCancelable As Boolean = True
	Private mRestTop, mSheetHeight, dragStartY As Int
	Private Const HANDLE_ZONE As Int = 24dip
	Private Const TITLE_ZONE As Int = 36dip
	Private Const BOTTOM_PAD As Int = 16dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
End Sub

'Opens the sheet over Root and returns the panel for your content (ContentHeight tall).
Public Sub Show (Root As B4XView, Title As String, ContentHeight As Int) As B4XView
	If mOpen Then Remove
	mRoot = Root
	mOpen = True
	Dim w As Int = Root.Width
	Dim radius As Int = MUTheme.CardRadius
	Dim header As Int = HANDLE_ZONE
	If Title <> "" Then header = header + TITLE_ZONE
	Dim h As Int = Min(header + ContentHeight + BOTTOM_PAD, Root.Height * 0.9)
	mSheetHeight = h
	mRestTop = Root.Height - h
	scrim = xui.CreatePanel("scrim")
	scrim.Color = 0x80000000
	Root.AddView(scrim, 0, 0, w, Root.Height)
	sheet = xui.CreatePanel("")
	'The sheet is taller than shown by one radius, so only its top corners are rounded on screen.
	scrim.AddView(sheet, 0, Root.Height, w, h + radius)
	sheet.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.BORDER), radius)
	MUNative.SetClickable(sheet, True)
	Dim bar As B4XView = xui.CreatePanel("")
	sheet.AddView(bar, (w - 36dip) / 2, 10dip, 36dip, 4dip)
	bar.SetColorAndBorder(MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 0.4), 0, 0, 2dip)
	MUNative.SetDecorative(bar)
	If Title <> "" Then
		Dim l As Label
		l.Initialize("")
		Dim titleView As B4XView = l
		titleView.Text = Title
		titleView.Font = MUTheme.Font(16, 600)
		titleView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
		titleView.SetTextAlignment("CENTER", "LEFT")
		MUNative.SetSingleLineEllipsis(titleView)
		sheet.AddView(titleView, 16dip, HANDLE_ZONE - 4dip, w - 32dip, TITLE_ZONE - 4dip)
		MUNative.SetHeading(titleView, True)
	End If
	Dim content As B4XView = xui.CreatePanel("")
	content.Color = xui.Color_Transparent
	sheet.AddView(content, 16dip, header, w - 32dip, Max(1dip, h - header - BOTTOM_PAD))
	'A transparent strip over the handle and the title takes the drag.
	grip = xui.CreatePanel("grip")
	grip.Color = xui.Color_Transparent
	sheet.AddView(grip, 0, 0, w, header)
	MUNative.SetContentDescription(sheet, Title)
	MUNative.SetPaneTitle(sheet, Title)
	scrim.Alpha = 0
	scrim.SetAlphaAnimated(MUNative.Duration(200), 1)
	sheet.SetLayoutAnimated(MUNative.Duration(250), 0, mRestTop, w, h + radius)
	Return content
End Sub

Private Sub grip_Touch (Action As Int, X As Float, Y As Float)
	If mOpen = False Then Return
	Select Action
		Case 0
			dragStartY = Y
		Case 2
			'The sheet follows the finger, so Y (relative to the sheet) is a distance from the touch point.
			Dim newTop As Int = Max(mRestTop, sheet.Top + (Y - dragStartY))
			sheet.SetLayoutAnimated(0, 0, newTop, sheet.Width, sheet.Height)
		Case 1, 3
			If sheet.Top - mRestTop > mSheetHeight * 0.3 And mCancelable Then
				Dismiss
			Else
				sheet.SetLayoutAnimated(MUNative.Duration(150), 0, mRestTop, sheet.Width, sheet.Height)
			End If
	End Select
End Sub

Private Sub scrim_Click
	If mCancelable Then Dismiss
End Sub
#if B4J
Private Sub scrim_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then scrim_Click
End Sub
#end if

'Closes the sheet with a slide down. Closed is raised when it is gone.
Public Sub Dismiss
	If mOpen = False Then Return
	mOpen = False
	Dim leaving As B4XView = scrim
	Dim panel As B4XView = sheet
	Dim duration As Int = MUNative.Duration(200)
	panel.SetLayoutAnimated(duration, 0, mRoot.Height, panel.Width, panel.Height)
	leaving.SetAlphaAnimated(duration, 0)
	Sleep(duration + 20)
	leaving.RemoveViewFromParent
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_Closed", 0) Then
		CallSub(mCallback, mEventName & "_Closed")
	End If
End Sub

'Removes the sheet at once, without animation and without the Closed event.
Private Sub Remove
	mOpen = False
	If scrim.IsInitialized Then scrim.RemoveViewFromParent
End Sub

'Call it from Activity_KeyPress: closes the sheet and returns True when the back button was used on it.
Public Sub HandleBack As Boolean
	If mOpen And mCancelable Then
		Dismiss
		Return True
	End If
	Return mOpen
End Sub

Public Sub IsOpen As Boolean
	Return mOpen
End Sub

'False makes the sheet ignore taps outside, dragging down and the back button. Default True.
Public Sub setCancelable (Value As Boolean)
	mCancelable = Value
End Sub

Public Sub getCancelable As Boolean
	Return mCancelable
End Sub

Public Sub Dispose
	Remove
End Sub
