B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Min, DisplayName: Min, FieldType: Float, DefaultValue: 0
#DesignerProperty: Key: Max, DisplayName: Max, FieldType: Float, DefaultValue: 100
#DesignerProperty: Key: Step, DisplayName: Step, FieldType: Float, DefaultValue: 1
#DesignerProperty: Key: Value, DisplayName: Value, FieldType: Float, DefaultValue: 0
#DesignerProperty: Key: Decimals, DisplayName: Decimals, FieldType: Int, DefaultValue: 0
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: ValueChanged (Value As Double)

'ModernUI number field (ReUI look): a bordered field with a minus button, a number you can type and a plus
'button. Value stays between Min and Max; the buttons move it by Step. A typed number is accepted when the
'field loses focus or Enter is pressed, and is clamped to the range. ValueChanged is raised for the
'buttons and for typing, never for a change made by code. The base view should be at least 48dip high.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private ring, frame, minusTouch, plusTouch, dividerLeft, dividerRight, minusIcon, plusIcon, editView As B4XView
	Private edit As MUTextBox
	Private mMin As Double = 0
	Private mMax As Double = 100
	Private mStep As Double = 1
	Private mValue As Double
	Private mDecimals As Int
	Private mEnabled As Boolean = True
	Private mFocused As Boolean
	Private mDescription As String = "Number"
	Private mDecreaseText As String = "Decrease"
	Private mIncreaseText As String = "Increase"
	Private mDisposed As Boolean
	Private Const BUTTON_W As Int = 44dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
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
	mMin = Props.GetDefault("Min", mMin)
	mMax = Props.GetDefault("Max", mMax)
	mStep = Props.GetDefault("Step", mStep)
	mValue = Props.GetDefault("Value", mValue)
	mDecimals = Props.GetDefault("Decimals", mDecimals)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	If mStep <= 0 Then mStep = 1
	If mMax <= mMin Then mMax = mMin + mStep
	mValue = Clamp(mValue)
	mBase.Color = xui.Color_Transparent
	ring = xui.CreatePanel("")
	frame = xui.CreatePanel("")
	dividerLeft = xui.CreatePanel("")
	dividerRight = xui.CreatePanel("")
	Dim ivMinus, ivPlus As ImageView
	ivMinus.Initialize("")
	ivPlus.Initialize("")
	minusIcon = ivMinus
	plusIcon = ivPlus
	edit.Initialize(Me, "edit", False)
	editView = edit.View
	edit.MakeTransparent
	minusTouch = xui.CreatePanel("minus")
	plusTouch = xui.CreatePanel("plus")
	minusTouch.Color = xui.Color_Transparent
	plusTouch.Color = xui.Color_Transparent
	mBase.AddView(ring, 0, 0, 1dip, 1dip)
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(dividerLeft, 0, 0, 1dip, 1dip)
	mBase.AddView(dividerRight, 0, 0, 1dip, 1dip)
	mBase.AddView(minusIcon, 0, 0, 1dip, 1dip)
	mBase.AddView(plusIcon, 0, 0, 1dip, 1dip)
	mBase.AddView(editView, 0, 0, 1dip, 1dip)
	mBase.AddView(minusTouch, 0, 0, 1dip, 1dip)
	mBase.AddView(plusTouch, 0, 0, 1dip, 1dip)
	MUNative.SetClipChildren(mBase, False)
	MUNative.SetPadding(editView, 0, 0, 0, 0)
	ConfigureKeyboard
	edit.Text = Format(mValue)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub ConfigureKeyboard
	edit.SetNumberKind(mMin < 0, mDecimals > 0)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If frame.IsInitialized = False Then Return
	Dim ringSize As Int = 3dip
	Dim h As Int = Min(Height, 36dip)
	Dim top As Int = (Height - h) / 2
	frame.SetLayoutAnimated(0, 0, top, Width, h)
	ring.SetLayoutAnimated(0, -ringSize, top - ringSize, Width + 2 * ringSize, h + 2 * ringSize)
	minusTouch.SetLayoutAnimated(0, 0, 0, BUTTON_W, Height)
	plusTouch.SetLayoutAnimated(0, Width - BUTTON_W, 0, BUTTON_W, Height)
	dividerLeft.SetLayoutAnimated(0, BUTTON_W, top + 1dip, 1dip, h - 2dip)
	dividerRight.SetLayoutAnimated(0, Width - BUTTON_W - 1dip, top + 1dip, 1dip, h - 2dip)
	minusIcon.SetLayoutAnimated(0, (BUTTON_W - 16dip) / 2, top + (h - 16dip) / 2, 16dip, 16dip)
	plusIcon.SetLayoutAnimated(0, Width - BUTTON_W + (BUTTON_W - 16dip) / 2, top + (h - 16dip) / 2, 16dip, 16dip)
	editView.SetLayoutAnimated(0, BUTTON_W + 4dip, top, Max(1dip, Width - 2 * BUTTON_W - 8dip), h)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim borderColor As Int = MUTheme.GetColor(MUTheme.CONTROL)
	If mFocused Then
		borderColor = MUTheme.GetColor(MUTheme.RING)
		ring.SetColorAndBorder(xui.Color_Transparent, 3dip, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), 0.5), MUTheme.ControlRadius + 3dip)
		ring.Visible = True
	Else
		ring.Visible = False
	End If
	frame.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 1dip, borderColor, MUTheme.ControlRadius)
	dividerLeft.Color = MUTheme.GetColor(MUTheme.BORDER)
	dividerRight.Color = MUTheme.GetColor(MUTheme.BORDER)
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim canDown As Boolean = mEnabled And mValue > mMin
	Dim canUp As Boolean = mEnabled And mValue < mMax
	Dim off As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim downColor As Int = off
	Dim upColor As Int = off
	If canDown Then downColor = fore
	If canUp Then upColor = fore
	Dim bm As B4XBitmap = MUIcons.Render("minus", 16dip, downColor, 2)
	If bm.IsInitialized Then minusIcon.SetBitmap(bm)
	Dim bp As B4XBitmap = MUIcons.Render("plus", 16dip, upColor, 2)
	If bp.IsInitialized Then plusIcon.SetBitmap(bp)
	MUNative.SetDecorative(minusIcon)
	MUNative.SetDecorative(plusIcon)
	Dim ripple As Int = MUTheme.WithAlpha(fore, 0.1)
	MUNative.SetRipple2(minusTouch, ripple, MUTheme.ControlRadius, 0, Max(0, (mBase.Height - 36dip) / 2))
	MUNative.SetRipple2(plusTouch, ripple, MUTheme.ControlRadius, 0, Max(0, (mBase.Height - 36dip) / 2))
	'The buttons stay enabled at the limits (the icon turns gray and a tap does nothing): a view that becomes enabled
	'asks for the keyboard focus, and the page would scroll to it when the app starts after a keyboard was used.
	minusTouch.Enabled = mEnabled
	plusTouch.Enabled = mEnabled
	MUNative.SetContentDescription(minusTouch, mDecreaseText)
	MUNative.SetContentDescription(plusTouch, mIncreaseText)
	edit.Font = MUTheme.Font(14, 500)
	edit.TextColor = fore
	edit.Align = "center"
	editView.Enabled = mEnabled
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	MUNative.SetContentDescription(editView, mDescription)
End Sub

Private Sub Clamp (Value As Double) As Double
	Return Round2(Min(mMax, Max(mMin, Value)), Max(mDecimals, 6))
End Sub

Private Sub Format (Value As Double) As String
	Return NumberFormat2(Value, 1, mDecimals, mDecimals, False)
End Sub

'Moves the value by Delta and tells the app when it changed.
Private Sub Change (NewValue As Double, Notify As Boolean)
	Dim v As Double = Clamp(NewValue)
	Dim changed As Boolean = (v <> mValue)
	mValue = v
	edit.Text = Format(mValue)
	ApplyTheme
	If changed And Notify Then
		MUNative.Announce(editView, Format(mValue))
		MUKit.Raise1(mCallback, mEventName, "_ValueChanged", mValue)
	End If
End Sub

Private Sub minus_Click
	If mDisposed Or mEnabled = False Then Return
	CommitText
	Change(mValue - mStep, True)
End Sub
#if B4J
Private Sub minus_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then minus_Click
End Sub
#end if

Private Sub plus_Click
	If mDisposed Or mEnabled = False Then Return
	CommitText
	Change(mValue + mStep, True)
End Sub
#if B4J
Private Sub plus_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then plus_Click
End Sub
#end if

'Reads what was typed. Text that is not a number goes back to the last good value.
Private Sub CommitText
	Dim raw As String = edit.Text.Trim.Replace(",", ".")
	If raw = "" Or raw = "-" Or raw = "." Then
		edit.Text = Format(mValue)
		Return
	End If
	If IsNumber(raw) = False Then
		edit.Text = Format(mValue)
		Return
	End If
	If Clamp(raw) <> mValue Then Change(raw, True) Else edit.Text = Format(mValue)
End Sub

Private Sub edit_EnterPressed
	CommitText
	MUNative.HideKeyboard(editView)
End Sub

Private Sub edit_FocusChanged (HasFocus As Boolean)
	mFocused = HasFocus
	If HasFocus = False Then CommitText
	ApplyTheme
End Sub

'Changing it by code does not raise ValueChanged.
Public Sub setValue (Value As Double)
	If mBase.IsInitialized Then Change(Value, False) Else mValue = Value
End Sub

Public Sub getValue As Double
	Return mValue
End Sub

Public Sub setMin (Value As Double)
	mMin = Value
	If mMax <= mMin Then mMax = mMin + mStep
	If edit.IsInitialized Then
		ConfigureKeyboard
		Change(mValue, False)
	End If
End Sub

Public Sub getMin As Double
	Return mMin
End Sub

Public Sub setMax (Value As Double)
	mMax = Value
	If mMax <= mMin Then mMax = mMin + mStep
	If edit.IsInitialized Then Change(mValue, False)
End Sub

Public Sub getMax As Double
	Return mMax
End Sub

Public Sub setStep (Value As Double)
	If Value <= 0 Then
		Log("MUNumberField: Step must be greater than zero, using 1.")
		Value = 1
	End If
	mStep = Value
End Sub

Public Sub getStep As Double
	Return mStep
End Sub

'Digits after the decimal point that are shown and accepted (0 for whole numbers).
Public Sub setDecimals (Value As Int)
	mDecimals = Max(0, Min(6, Value))
	If edit.IsInitialized Then
		ConfigureKeyboard
		Change(mValue, False)
	End If
End Sub

Public Sub getDecimals As Int
	Return mDecimals
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

'What a screen reader says for the field ("Quantity").
Public Sub setContentDescription (Value As String)
	mDescription = Value
	ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

'Names of the two buttons for a screen reader, to translate the control.
Public Sub SetTexts (DecreaseText As String, IncreaseText As String)
	mDecreaseText = DecreaseText
	mIncreaseText = IncreaseText
	ApplyTheme
End Sub

#if B4A
Public Sub getEditText As EditText
	Dim e As EditText = edit.Native
	Return e
End Sub
#else if B4J
Public Sub getEditText As Object
	Return edit.Native
End Sub
#end if

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If editView.IsInitialized Then editView.Enabled = False
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
