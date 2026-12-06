B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Text, DisplayName: Text, FieldType: String, DefaultValue: Week 40
#Event: Previous
#Event: Next

'ModernUI period navigator: a label between a previous and a next button ("< Week 40 >", "< March 2026 >"). It only
'raises events; the app changes the label and the data of its chart. A screen reader hears the label as a heading
'and the buttons by name. The arrows are 48 dip wide and turn off with SetLimits.
'  nav.Text = "Week 40"
'  Sub nav_Next: nav.Text = "Week 41": chart.SetValues(0, NextWeek)
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEvent As String
	Private prevButton, nextButton As MUButton
	Private titleView As B4XView
	Private mText As String = "Week 40"
	Private mPrevText As String = "Previous"
	Private mNextText As String = "Next"
	Private mCanPrev, mCanNext As Boolean
	Private mDisposed As Boolean
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
	mCanPrev = True
	mCanNext = True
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
	mText = Props.GetDefault("Text", mText)
	mBase.Color = xui.Color_Transparent
	prevButton.Initialize(Me, "prev")
	prevButton.Variant = "ghost"
	prevButton.Icon = "chevron-left"
	prevButton.AddToParent(mBase, 0, 0, 48dip, 48dip)
	nextButton.Initialize(Me, "next")
	nextButton.Variant = "ghost"
	nextButton.Icon = "chevron-right"
	nextButton.AddToParent(mBase, 0, 0, 48dip, 48dip)
	Dim l As Label
	l.Initialize("")
	titleView = l
	titleView.Font = MUTheme.Font(15, 500)
	titleView.SetTextAlignment("CENTER", "CENTER")
	mBase.AddView(titleView, 0, 0, 10dip, 10dip)
	MUNative.SetHeading(titleView, True)
	Layout
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout
End Sub

Private Sub Layout
	If mBase.IsInitialized = False Or prevButton.mBase.IsInitialized = False Then Return
	Dim w As Int = mBase.Width
	Dim h As Int = mBase.Height
	prevButton.mBase.SetLayoutAnimated(0, 0, (h - 48dip) / 2, 48dip, 48dip)
	nextButton.mBase.SetLayoutAnimated(0, w - 48dip, (h - 48dip) / 2, 48dip, 48dip)
	titleView.SetLayoutAnimated(0, 48dip, 0, Max(1dip, w - 96dip), h)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	titleView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	titleView.Text = mText
	prevButton.ContentDescription = mPrevText
	nextButton.ContentDescription = mNextText
	prevButton.Enabled = mCanPrev
	nextButton.Enabled = mCanNext
	prevButton.ApplyTheme
	nextButton.ApplyTheme
End Sub

'What is between the arrows ("Week 40").
Public Sub setText (Value As String)
	mText = Value
	ApplyTheme
End Sub

Public Sub getText As String
	Return mText
End Sub

'Turns an arrow off when there is nothing before or after (the first or the last week).
Public Sub SetLimits (CanGoPrevious As Boolean, CanGoNext As Boolean)
	mCanPrev = CanGoPrevious
	mCanNext = CanGoNext
	ApplyTheme
End Sub

'Names of the arrows for a screen reader, for another language. Default: Previous and Next.
Public Sub SetButtonTexts (PreviousText As String, NextText As String)
	mPrevText = PreviousText
	mNextText = NextText
	ApplyTheme
End Sub

Private Sub prev_Click
	If MUNative.HasSub(mCallback, mEvent & "_Previous", 0) Then CallSub(mCallback, mEvent & "_Previous")
End Sub
#if B4J
Private Sub prev_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then prev_Click
End Sub
#end if

Private Sub next_Click
	If MUNative.HasSub(mCallback, mEvent & "_Next", 0) Then CallSub(mCallback, mEvent & "_Next")
End Sub
#if B4J
Private Sub next_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then next_Click
End Sub
#end if

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	prevButton.Dispose
	nextButton.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
