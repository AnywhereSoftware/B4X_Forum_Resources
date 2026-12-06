B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Value, DisplayName: Value (0-100), FieldType: Int, DefaultValue: 0, MinRange: 0, MaxRange: 100
#DesignerProperty: Key: Segments, DisplayName: Segments (0 is continuous), FieldType: Int, DefaultValue: 0, MinRange: 0, MaxRange: 40
#DesignerProperty: Key: Indeterminate, DisplayName: Indeterminate, FieldType: Boolean, DefaultValue: False

'ModernUI progress bar (ReUI look): an 8dip pill, 20% brand color track and a brand color bar.
'Indeterminate slides a bar until you set it back to False or call Dispose.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private track, bar As B4XView
	Private mValue As Int
	Private mIndeterminate, mLooping, mDisposed As Boolean
	Private mDescription As String = "Progress"
	Private mSegments, mFillColor As Int
	Private segViews As List
	Private Const BAR_HEIGHT As Int = 8dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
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
	mValue = Clamp(Props.GetDefault("Value", mValue))
	mIndeterminate = Props.GetDefault("Indeterminate", mIndeterminate)
	mSegments = Max(0, Min(40, Props.GetDefault("Segments", 0)))
	segViews.Initialize
	mBase.Color = xui.Color_Transparent
	track = xui.CreatePanel("")
	bar = xui.CreatePanel("")
	mBase.AddView(track, 0, 0, 1dip, BAR_HEIGHT)
	mBase.AddView(bar, 0, 0, 1dip, BAR_HEIGHT)
	Layout(mBase.Width, mBase.Height, 0)
	ApplyTheme
	If mIndeterminate Then SlideLoop
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height, 0)
End Sub

Private Sub Clamp (Value As Int) As Int
	Return Max(0, Min(100, Value))
End Sub

Private Sub Layout (Width As Double, Height As Double, Duration As Int)
	If track.IsInitialized = False Then Return
	Dim top As Int = (Height - BAR_HEIGHT) / 2
	track.SetLayoutAnimated(0, 0, top, Width, BAR_HEIGHT)
	If mIndeterminate = False Then
		Dim barWidth As Int = Width * mValue / 100
		'Animating a bar that stays 0 wide makes Android scale by 0 / 0.
		If barWidth = 0 Or bar.Width = 0 Then Duration = 0
		bar.SetLayoutAnimated(Duration, 0, top, barWidth, BAR_HEIGHT)
	End If
	DrawSegments(Width, Height)
End Sub

'With Segments above 0 the bar is drawn as that many separate blocks (a level meter) instead of one continuous bar.
Private Sub DrawSegments (Width As Double, Height As Double)
	For Each p As B4XView In segViews
		p.RemoveViewFromParent
	Next
	segViews.Clear
	track.Visible = (mSegments = 0)
	bar.Visible = (mSegments = 0)
	If mSegments = 0 Or mIndeterminate Then
		If mIndeterminate Then
			track.Visible = True
			bar.Visible = True
		End If
		Return
	End If
	Dim gap As Int = 2dip
	Dim segW As Float = (Width - (mSegments - 1) * gap) / mSegments
	Dim lit As Int = Round(mValue / 100 * mSegments)
	Dim brand As Int = MUTheme.GetColor(MUTheme.PRIMARY)
	If mFillColor <> 0 Then brand = mFillColor
	Dim off As Int = MUTheme.WithAlpha(brand, 0.2)
	Dim top As Int = (Height - BAR_HEIGHT) / 2
	For i = 0 To mSegments - 1
		Dim s As B4XView = xui.CreatePanel("")
		mBase.AddView(s, i * (segW + gap), top, Max(1dip, segW), BAR_HEIGHT)
		If i < lit Then s.SetColorAndBorder(brand, 0, 0, 2dip) Else s.SetColorAndBorder(off, 0, 0, 2dip)
		MUNative.SetDecorative(s)
		segViews.Add(s)
	Next
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim brand As Int = MUTheme.GetColor(MUTheme.PRIMARY)
	If mFillColor <> 0 Then brand = mFillColor
	track.SetColorAndBorder(MUTheme.WithAlpha(brand, 0.2), 0, 0, BAR_HEIGHT / 2)
	bar.SetColorAndBorder(brand, 0, 0, BAR_HEIGHT / 2)
	DrawSegments(mBase.Width, mBase.Height)
	Dim description As String = mDescription
	If mIndeterminate = False Then description = description & " " & mValue & "%"
	MUNative.SetContentDescription(mBase, description)
End Sub

Private Sub SlideLoop
	If mLooping Then Return
	mLooping = True
	Do While mIndeterminate And mDisposed = False
		Dim width As Int = mBase.Width
		Dim barWidth As Int = width * 0.4
		Dim top As Int = (mBase.Height - BAR_HEIGHT) / 2
		bar.SetLayoutAnimated(0, -barWidth, top, barWidth, BAR_HEIGHT)
		bar.SetLayoutAnimated(MUNative.Duration(1200), width, top, barWidth, BAR_HEIGHT)
		Sleep(1300)
	Loop
	mLooping = False
	If mDisposed = False And mBase.IsInitialized Then
		Layout(mBase.Width, mBase.Height, 0)
		ApplyTheme
	End If
End Sub

'Number of blocks the bar is drawn as (0, the default, is one continuous bar). A level meter: 10 blocks, 70 lights 7.
Public Sub setSegments (Value As Int)
	mSegments = Max(0, Min(40, Value))
	If mBase.IsInitialized Then Layout(mBase.Width, mBase.Height, 0)
End Sub

Public Sub getSegments As Int
	Return mSegments
End Sub

'Color of the bar or the lit blocks (0 is the brand color).
Public Sub setFillColor (Value As Int)
	mFillColor = Value
	ApplyTheme
End Sub

Public Sub getFillColor As Int
	Return mFillColor
End Sub

'Progress from 0 to 100. Ignored while Indeterminate is True.
Public Sub setValue (Value As Int)
	mValue = Clamp(Value)
	If mBase.IsInitialized Then
		Layout(mBase.Width, mBase.Height, MUNative.Duration(300))
		ApplyTheme
	End If
End Sub

Public Sub getValue As Int
	Return mValue
End Sub

Public Sub setIndeterminate (Value As Boolean)
	mIndeterminate = Value
	If mBase.IsInitialized Then
		ApplyTheme
		If mIndeterminate Then SlideLoop Else Layout(mBase.Width, mBase.Height, 0)
	End If
End Sub

Public Sub getIndeterminate As Boolean
	Return mIndeterminate
End Sub

'Read by TalkBack together with the percentage. Default: Progress.
Public Sub setContentDescription (Value As String)
	mDescription = Value
	ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	mIndeterminate = False
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
