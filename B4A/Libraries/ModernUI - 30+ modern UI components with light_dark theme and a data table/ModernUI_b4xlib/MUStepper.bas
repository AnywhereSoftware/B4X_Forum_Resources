B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Orientation, DisplayName: Orientation, FieldType: String, DefaultValue: horizontal, List: horizontal|vertical
#DesignerProperty: Key: Current, DisplayName: Current step (0 based), FieldType: Int, DefaultValue: 0
#DesignerProperty: Key: Clickable, DisplayName: Clickable, FieldType: Boolean, DefaultValue: False
#Event: StepClick (Index As Int)

'ModernUI stepper (ReUI look): numbered circles joined by lines. Steps before Current show a check,
'the current one is filled and the rest are muted. Horizontal fits a short title under each circle;
'vertical shows the title and a description next to it. Add steps with AddStep, then move with Current.
'A step can be marked as failed with SetError. Use PreferredHeight to size the view.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private titles, descriptions, errors As List
	Private mOrientation As String = "horizontal"
	Private mCurrent As Int
	Private mClickable As Boolean
	Private mDescription As String = "Progress"
	Private mDoneText As String = "completed"
	Private mCurrentText As String = "current step"
	Private mUpcomingText As String = "not started"
	Private mErrorText As String = "has an error"
	Private mStepWord As String = "Step"
	Private mOfWord As String = "of"
	Private mDisposed As Boolean
	Private Const CIRCLE As Int = 28dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	titles.Initialize
	descriptions.Initialize
	errors.Initialize
End Sub

Public Sub AddToParent (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim b As B4XView = xui.CreatePanel("")
	Parent.AddView(b, Left, Top, Width, Height)
	Dim props As Map
	props.Initialize
	DesignerCreateView(b, Null, props)
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	If titles.IsInitialized = False Then
		titles.Initialize
		descriptions.Initialize
		errors.Initialize
	End If
	mOrientation = NormalizeOrientation(Props.GetDefault("Orientation", mOrientation))
	mCurrent = Props.GetDefault("Current", mCurrent)
	mClickable = Props.GetDefault("Clickable", mClickable)
	mBase.Color = xui.Color_Transparent
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

'Adds a step. Description is shown only by the vertical stepper (it can be empty).
Public Sub AddStep (Title As String, Description As String)
	titles.Add(Title)
	descriptions.Add(Description)
	errors.Add(False)
	Rebuild
End Sub

Public Sub ClearSteps
	titles.Clear
	descriptions.Clear
	errors.Clear
	Rebuild
End Sub

Public Sub getCount As Int
	Return titles.Size
End Sub

'Marks a step as failed (a red circle with a cross) or clears the mark.
Public Sub SetError (Index As Int, Value As Boolean)
	If Index < 0 Or Index >= errors.Size Then Return
	errors.Set(Index, Value)
	Rebuild
End Sub

Private Sub StatusOf (Index As Int) As String
	If errors.Get(Index) Then Return "error"
	If Index < mCurrent Then Return "done"
	If Index = mCurrent Then Return "current"
	Return "upcoming"
End Sub

Private Sub TitleWidth (Slot As Int) As Int
	Return Max(1dip, Slot - 8dip)
End Sub

'Height in pixels that fits every step at the current width.
Public Sub PreferredHeight As Int
	If mOrientation = "horizontal" Then
		Return CIRCLE + 8dip + 18dip + 2dip
	End If
	Dim total As Int = 0
	For i = 0 To titles.Size - 1
		total = total + RowHeight(i, mBase.Width - CIRCLE - 12dip)
	Next
	Return Max(CIRCLE, total)
End Sub

Private Sub RowHeight (Index As Int, TextWidth As Int) As Int
	Dim h As Int = 22dip
	Dim d As String = descriptions.Get(Index)
	If d <> "" Then
		Dim l As Label
		l.Initialize("")
		Dim x As B4XView = l
		x.Font = MUTheme.Font(13, 400)
		x.Text = d
		h = h + MUNative.MeasureHeight(x, Max(1dip, TextWidth)) + 2dip
	End If
	Dim content As Int = Max(CIRCLE, h)
	If Index = titles.Size - 1 Then Return content
	Return content + 16dip
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	Dim n As Int = titles.Size
	If n = 0 Then Return
	If mOrientation = "horizontal" Then BuildHorizontal Else BuildVertical
	MUNative.SetContentDescription(mBase, mDescription & ", " & mStepWord & " " & Min(mCurrent + 1, n) & " " & mOfWord & " " & n)
End Sub

Private Sub Fill (Status As String) As Int
	Select Status
		Case "done", "current"
			Return MUTheme.GetColor(MUTheme.PRIMARY)
		Case "error"
			Return MUTheme.GetColor(MUTheme.DESTRUCTIVE)
	End Select
	Return MUTheme.GetColor(MUTheme.MUTED)
End Sub

Private Sub OnFill (Status As String) As Int
	Select Status
		Case "done", "current"
			Return MUTheme.GetColor(MUTheme.PRIMARY_FOREGROUND)
		Case "error"
			Return xui.Color_White
	End Select
	Return MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
End Sub

'Draws one circle with its number, check or cross and returns its panel.
Private Sub AddCircle (Index As Int, Left As Int, Top As Int)
	Dim status As String = StatusOf(Index)
	Dim c As B4XView = xui.CreatePanel("")
	mBase.AddView(c, Left, Top, CIRCLE, CIRCLE)
	Dim ringColor As Int = 0
	Dim ringWidth As Int = 0
	If status = "current" Then
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), 0.5)
		ringWidth = 3dip
	End If
	c.SetColorAndBorder(Fill(status), ringWidth, ringColor, CIRCLE / 2)
	Dim fg As Int = OnFill(status)
	Select status
		Case "done"
			MUKit.MakeIcon(c, "check", 16dip, fg, 2.5, (CIRCLE - 16dip) / 2, (CIRCLE - 16dip) / 2)
		Case "error"
			MUKit.MakeIcon(c, "x", 16dip, fg, 2.5, (CIRCLE - 16dip) / 2, (CIRCLE - 16dip) / 2)
		Case Else
			Dim n As B4XView = MUKit.MakeLabel(c, "" & (Index + 1), 13, 600, fg, "CENTER", 0, 0, CIRCLE, CIRCLE)
			MUNative.SetDecorative(n)
	End Select
End Sub

Private Sub AddTouch (Index As Int, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim t As B4XView = xui.CreatePanel("step")
	t.Color = xui.Color_Transparent
	t.Tag = Index
	mBase.AddView(t, Left, Top, Max(1dip, Width), Max(1dip, Height))
	t.Enabled = mClickable
	If mClickable Then
		MUNative.SetRipple(t, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.08), MUTheme.ControlRadius, 0)
	Else
		MUNative.SetClickable(t, False)
	End If
	Dim status As String = StatusOf(Index)
	Dim word As String = mUpcomingText
	Select status
		Case "done"
			word = mDoneText
		Case "current"
			word = mCurrentText
		Case "error"
			word = mErrorText
	End Select
	MUNative.SetContentDescription(t, titles.Get(Index) & ", " & mStepWord & " " & (Index + 1) & " " & mOfWord & " " & titles.Size & ", " & word)
End Sub

Private Sub BuildHorizontal
	Dim n As Int = titles.Size
	Dim slot As Int = mBase.Width / n
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	For i = 0 To n - 1
		Dim cx As Int = slot * i + slot / 2
		If i < n - 1 Then
			Dim lineColor As Int = MUTheme.GetColor(MUTheme.BORDER)
			If i < mCurrent Then lineColor = MUTheme.GetColor(MUTheme.PRIMARY)
			Dim line As B4XView = xui.CreatePanel("")
			line.Color = lineColor
			mBase.AddView(line, cx + CIRCLE / 2 + 6dip, CIRCLE / 2 - 1dip, Max(1dip, slot - CIRCLE - 12dip), 2dip)
			MUNative.SetDecorative(line)
		End If
	Next
	For i = 0 To n - 1
		Dim cx2 As Int = slot * i + slot / 2
		AddCircle(i, cx2 - CIRCLE / 2, 0)
		Dim tcolor As Int = muted
		If i <= mCurrent Then tcolor = fore
		Dim w As Int = 500
		If i = mCurrent Then w = 600
		Dim lbl As B4XView = MUKit.MakeLabel(mBase, titles.Get(i), 12, w, tcolor, "CENTER", slot * i + 4dip, CIRCLE + 8dip, TitleWidth(slot), 18dip)
		MUNative.SetSingleLineEllipsis(lbl)
		MUNative.SetDecorative(lbl)
		AddTouch(i, slot * i, 0, slot, mBase.Height)
	Next
End Sub

Private Sub BuildVertical
	Dim n As Int = titles.Size
	Dim textLeft As Int = CIRCLE + 12dip
	Dim textWidth As Int = Max(1dip, mBase.Width - textLeft)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim y As Int = 0
	For i = 0 To n - 1
		Dim rowH As Int = RowHeight(i, textWidth)
		If i < n - 1 Then
			Dim lineColor As Int = MUTheme.GetColor(MUTheme.BORDER)
			If i < mCurrent Then lineColor = MUTheme.GetColor(MUTheme.PRIMARY)
			Dim line As B4XView = xui.CreatePanel("")
			line.Color = lineColor
			mBase.AddView(line, CIRCLE / 2 - 1dip, y + CIRCLE + 4dip, 2dip, Max(1dip, rowH - CIRCLE - 8dip))
			MUNative.SetDecorative(line)
		End If
		AddCircle(i, 0, y)
		Dim tcolor As Int = muted
		If i <= mCurrent Then tcolor = fore
		Dim lbl As B4XView = MUKit.MakeLabel(mBase, titles.Get(i), 14, 600, tcolor, "LEFT", textLeft, y + (CIRCLE - 22dip) / 2, textWidth, 22dip)
		MUNative.SetSingleLineEllipsis(lbl)
		MUNative.SetDecorative(lbl)
		Dim d As String = descriptions.Get(i)
		If d <> "" Then
			Dim dh As Int = MUNative.MeasureHeight(MeasureProbe(d), textWidth)
			Dim dl As B4XView = MUKit.MakeLabel(mBase, d, 13, 400, muted, "LEFT", textLeft, y + CIRCLE / 2 + 11dip, textWidth, dh)
			dl.SetTextAlignment("TOP", "LEFT")
			MUNative.SetDecorative(dl)
		End If
		AddTouch(i, 0, y, mBase.Width, rowH - 8dip)
		y = y + rowH
	Next
End Sub

Private Sub MeasureProbe (Value As String) As B4XView
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Font = MUTheme.Font(13, 400)
	x.Text = Value
	Return x
End Sub

Private Sub step_Click
	If mDisposed Or mClickable = False Then Return
	Dim t As B4XView = Sender
	Dim index As Int = t.Tag
	MUKit.Raise1(mCallback, mEventName, "_StepClick", index)
End Sub
#if B4J
Private Sub step_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then step_Click
End Sub
#end if

Public Sub ApplyTheme
	Rebuild
End Sub

Private Sub NormalizeOrientation (Value As String) As String
	Dim v As String = Value.ToLowerCase
	If v = "horizontal" Or v = "vertical" Then Return v
	Log("MUStepper: unknown Orientation '" & Value & "', using horizontal.")
	Return "horizontal"
End Sub

'Index of the current step, from 0. A value equal to the number of steps marks all of them as done.
Public Sub setCurrent (Value As Int)
	mCurrent = Max(0, Value)
	Rebuild
	If mBase.IsInitialized And titles.Size > 0 Then MUNative.Announce(mBase, mStepWord & " " & Min(mCurrent + 1, titles.Size) & " " & mOfWord & " " & titles.Size)
End Sub

Public Sub getCurrent As Int
	Return mCurrent
End Sub

Public Sub StepForward
	If mCurrent < titles.Size Then setCurrent(mCurrent + 1)
End Sub

Public Sub StepBack
	If mCurrent > 0 Then setCurrent(mCurrent - 1)
End Sub

Public Sub setOrientation (Value As String)
	mOrientation = NormalizeOrientation(Value)
	Rebuild
End Sub

Public Sub getOrientation As String
	Return mOrientation
End Sub

Public Sub setClickable (Value As Boolean)
	mClickable = Value
	Rebuild
End Sub

Public Sub getClickable As Boolean
	Return mClickable
End Sub

'The words a screen reader says for each state and for "Step 2 of 4". Use them to translate the control.
Public Sub SetTexts (StepWord As String, OfWord As String, Completed As String, CurrentStep As String, NotStarted As String, HasError As String)
	mStepWord = StepWord
	mOfWord = OfWord
	mDoneText = Completed
	mCurrentText = CurrentStep
	mUpcomingText = NotStarted
	mErrorText = HasError
	Rebuild
End Sub

'What a screen reader says for the whole control ("Checkout progress").
Public Sub setContentDescription (Value As String)
	mDescription = Value
	Rebuild
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
