B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: Closed (Confirmed As Boolean)

'ModernUI dialog (ReUI look): a card over a dimmed page with a title, a message and one or two buttons.
'
'  Dim dialog As MUDialog
'  dialog.Initialize(Me, "dialog")
'  Wait For (dialog.Show(Activity, "Delete file?", "This cannot be undone.", "Delete", "Cancel", True)) Complete (Confirmed As Boolean)
'  If Confirmed Then DeleteIt
'
'Pass an empty CancelText for an alert with a single button. Tapping outside the card or pressing the
'back button cancels (call HandleBack from Activity_KeyPress). The Closed event is raised as well.
Sub Class_Globals
	Private xui As XUI
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private mRoot, scrim As B4XView
	Private dialogCard As MUCard
	Private mOpen, mResult As Boolean
	Private mCancelable As Boolean = True
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
End Sub

'Shows the dialog over Root and returns the answer: True when the user confirmed.
Public Sub Show (Root As B4XView, Title As String, Message As String, ConfirmText As String, CancelText As String, Destructive As Boolean) As ResumableSub
	If mOpen Then Finish(False)
	mRoot = Root
	mOpen = True
	mResult = False
	Build(Title, Message, ConfirmText, CancelText, Destructive)
	Do While mOpen
		Sleep(40)
	Loop
	Return mResult
End Sub

Private Sub Build (Title As String, Message As String, ConfirmText As String, CancelText As String, Destructive As Boolean)
	scrim = xui.CreatePanel("scrim")
	scrim.Color = 0x80000000
	mRoot.AddView(scrim, 0, 0, mRoot.Width, mRoot.Height)
	Dim w As Int = Min(mRoot.Width - 32dip, 400dip)
	dialogCard.Initialize(Me, "")
	dialogCard.AddToParent(scrim, (mRoot.Width - w) / 2, 0, w, 200dip)
	MUNative.SetClickable(dialogCard.mBase, True)
	Dim inner As MUStack
	inner.Initialize(Me, "")
	inner.AddToParent(dialogCard.Content, 0, 0, dialogCard.Content.Width, 50dip)
	inner.Padding = 8dip
	inner.Gap = 8dip
	Dim innerWidth As Int = inner.mBase.Width - 2 * inner.Padding
	Dim titleView As B4XView = MakeLabel(inner, Title, 18, 600, MUTheme.GetColor(MUTheme.FOREGROUND))
	inner.Add2(titleView, 24dip)
	Dim messageView As B4XView = MakeLabel(inner, Message, 14, 400, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND))
	inner.Add2(messageView, MUNative.MeasureHeight(messageView, innerWidth))
	Dim spacer As B4XView = xui.CreatePanel("")
	spacer.Color = xui.Color_Transparent
	inner.mBase.AddView(spacer, 0, 0, 10dip, 8dip)
	inner.Add2(spacer, 8dip)
	Dim row As MUStack
	row.Initialize(Me, "")
	row.AddToParent(inner.mBase, 0, 0, innerWidth, 48dip)
	row.Direction = "horizontal"
	row.Gap = 8dip
	row.Equal = True
	row.FitSize = False
	inner.Add2(row.mBase, 48dip)
	If CancelText <> "" Then
		Dim cancel As MUButton
		cancel.Initialize(Me, "cancel")
		cancel.Text = CancelText
		cancel.Variant = "outline"
		cancel.AddToParent(row.mBase, 0, 0, 100dip, 48dip)
		row.Add(cancel.mBase)
	End If
	Dim confirm As MUButton
	confirm.Initialize(Me, "confirm")
	confirm.Text = ConfirmText
	If Destructive Then confirm.Variant = "destructive"
	confirm.AddToParent(row.mBase, 0, 0, 100dip, 48dip)
	row.Add(confirm.mBase)
	Dim h As Int = inner.mBase.Height + 2 * dialogCard.PaddingSize
	Dim top As Int = (mRoot.Height - h) / 2
	dialogCard.mBase.SetLayoutAnimated(0, (mRoot.Width - w) / 2, top, w, h)
	dialogCard.Base_Resize(w, h)
	MUNative.SetContentDescription(dialogCard.mBase, Title & ". " & Message)
	MUNative.SetPaneTitle(dialogCard.mBase, Title)
	scrim.Alpha = 0
	scrim.SetAlphaAnimated(MUNative.Duration(150), 1)
End Sub

Private Sub MakeLabel (Stack As MUStack, Value As String, Size As Float, Weight As Int, Color As Int) As B4XView
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Text = Value
	x.Font = MUTheme.Font(Size, Weight)
	x.TextColor = Color
	x.SetTextAlignment("TOP", "LEFT")
	Stack.mBase.AddView(x, 0, 0, 10dip, 24dip)
	Return x
End Sub

Private Sub cancel_Click
	Finish(False)
End Sub
#if B4J
Private Sub cancel_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then cancel_Click
End Sub
#end if

Private Sub confirm_Click
	Finish(True)
End Sub
#if B4J
Private Sub confirm_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then confirm_Click
End Sub
#end if

Private Sub scrim_Click
	If mCancelable Then Finish(False)
End Sub
#if B4J
Private Sub scrim_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then scrim_Click
End Sub
#end if

Private Sub Finish (Result As Boolean)
	If mOpen = False Then Return
	mOpen = False
	mResult = Result
	If scrim.IsInitialized Then scrim.RemoveViewFromParent
	dialogCard.Dispose
	If mCallback <> Null And xui.SubExists(mCallback, mEventName & "_Closed", 1) Then
		CallSub2(mCallback, mEventName & "_Closed", Result)
	End If
End Sub

'Closes the dialog as cancelled.
Public Sub Dismiss
	Finish(False)
End Sub

'Call it from Activity_KeyPress: returns True (and closes the dialog) when the back button was used on it.
Public Sub HandleBack As Boolean
	If mOpen And mCancelable Then
		Finish(False)
		Return True
	End If
	Return mOpen
End Sub

Public Sub IsOpen As Boolean
	Return mOpen
End Sub

'False makes the dialog ignore taps outside the card and the back button. Default True.
Public Sub setCancelable (Value As Boolean)
	mCancelable = Value
End Sub

Public Sub getCancelable As Boolean
	Return mCancelable
End Sub

Public Sub Dispose
	Finish(False)
End Sub
