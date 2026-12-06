B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Value, DisplayName: Value, FieldType: Float, DefaultValue: 0
#DesignerProperty: Key: Count, DisplayName: Number of stars, FieldType: Int, DefaultValue: 5
#DesignerProperty: Key: StarSize, DisplayName: Star size (dip), FieldType: Int, DefaultValue: 28
#DesignerProperty: Key: AllowHalf, DisplayName: Allow half stars, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: ReadOnly, DisplayName: Read only, FieldType: Boolean, DefaultValue: False
#Event: ValueChanged (Value As Double)

'ModernUI rating (ReUI look): stars that fill from the left. Interactive by default: tap a star or drag across
'them. ReadOnly shows a score (4.5 of 5) and is read as one text. With AllowHalf the left half of a star
'gives x.5. For a screen reader every star is one stop ("Rate 3 of 5"); set ContentDescription to say what is rated.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private picture As B4XView
	Private cv As MUCanvas
	Private stops As List
	Private mValue As Double
	Private mCount As Int = 5
	Private mStarDip As Int = 28
	Private mHalf As Boolean
	Private mReadOnly As Boolean
	Private mColor As Int
	Private mDescription As String = "Rating"
	Private mRateText As String = "Rate"
	Private mOfText As String = "of"
	Private mDisposed As Boolean
	Private dragging As Boolean
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	stops.Initialize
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
	If stops.IsInitialized = False Then stops.Initialize
	mValue = Props.GetDefault("Value", mValue)
	mCount = Max(1, Props.GetDefault("Count", mCount))
	mStarDip = Max(12, Props.GetDefault("StarSize", mStarDip))
	mHalf = Props.GetDefault("AllowHalf", mHalf)
	mReadOnly = Props.GetDefault("ReadOnly", mReadOnly)
	mBase.Color = xui.Color_Transparent
	Dim iv As ImageView
	iv.Initialize("")
	picture = iv
	mBase.AddView(picture, 0, 0, 1dip, 1dip)
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

Private Sub StarPx As Int
	Return mStarDip * 1dip
End Sub

'Width in pixels of all the stars, to size the view.
Public Sub PreferredWidth As Int
	Return mCount * StarPx + (mCount - 1) * 4dip
End Sub

Private Sub FilledColor As Int
	If mColor <> 0 Then Return mColor
	Return MUTheme.GetColor(MUTheme.WARNING)
End Sub

Private Sub OutlineColor As Int
	If mColor <> 0 Then Return mColor
	Return MUTheme.GetColor(MUTheme.WARNING_TEXT)
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim gap As Int = 4dip
	Dim w As Int = PreferredWidth
	Dim h As Int = Max(StarPx, mBase.Height)
	If cv.IsInitialized Then cv.Release
	cv.Initialize(w, StarPx)
	picture.SetLayoutAnimated(0, 0, (h - StarPx) / 2, w, StarPx)
	picture.SetBitmap(cv.Bitmap)
	MUNative.SetDecorative(picture)
	For Each s As B4XView In stops
		s.RemoveViewFromParent
	Next
	stops.Clear
	For i = 0 To mCount - 1
		Dim t As B4XView = xui.CreatePanel("star")
		t.Color = xui.Color_Transparent
		t.Tag = i
		Dim slot As Int = StarPx + gap
		mBase.AddView(t, i * slot, 0, slot, h)
		stops.Add(t)
		If mReadOnly Then
			MUNative.SetClickable(t, False)
			MUNative.SetDecorative(t)
		Else
			MUNative.SetContentDescription(t, mRateText & " " & (i + 1) & " " & mOfText & " " & mCount)
		End If
	Next
	If mReadOnly Then MUNative.SetContentDescription(mBase, mDescription & ", " & ValueText & " " & mOfText & " " & mCount)
	Draw
End Sub

Private Sub ValueText As String
	Return NumberFormat2(mValue, 1, 1, 0, False)
End Sub

Private Sub StarPath (Cx As Float, Cy As Float, Outer As Float)
	Dim inner As Float = Outer * 0.5
	cv.PathReset
	For k = 0 To 9
		Dim r As Float = Outer
		If k Mod 2 = 1 Then r = inner
		Dim a As Double = (-90 + k * 36) * cPI / 180
		Dim x As Float = Cx + r * Cos(a)
		Dim y As Float = Cy + r * Sin(a)
		If k = 0 Then cv.PathMove(x, y) Else cv.PathLine(x, y)
	Next
	cv.PathClose
End Sub

Private Sub Draw
	If cv.IsInitialized = False Or cv.IsReady = False Then Return
	cv.Clear
	Dim s As Float = StarPx
	Dim gap As Float = 4dip
	Dim empty As Int = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 0.7)
	Dim strokeW As Float = Max(1.5dip, s / 16)
	For i = 0 To mCount - 1
		Dim left As Float = i * (s + gap)
		Dim cx As Float = left + s / 2
		Dim cy As Float = s / 2
		Dim outer As Float = s / 2 - strokeW
		StarPath(cx, cy, outer)
		cv.PathStroke(empty, strokeW)
		Dim fraction As Double = Min(1, Max(0, mValue - i))
		If fraction > 0 Then
			cv.Save
			cv.ClipRect(left, 0, left + s * fraction, s)
			StarPath(cx, cy, outer)
			cv.PathFill(FilledColor)
			StarPath(cx, cy, outer)
			cv.PathStroke(OutlineColor, strokeW)
			cv.Restore
		End If
	Next
	picture.SetBitmap(cv.Bitmap)
End Sub

Private Sub star_Touch (Action As Int, X As Float, Y As Float)
	If mDisposed Or mReadOnly Then Return
	Dim t As B4XView = Sender
	Dim index As Int = t.Tag
	Dim slot As Float = StarPx + 4dip
	Dim gx As Float = index * slot + X
	Select Action
		Case 0
			dragging = False
			Pick(gx)
		Case 2
			dragging = True
			MUNative.SetDisallowIntercept(mBase, True)
			Pick(gx)
		Case 1
			Commit
	End Select
End Sub

Private Sub star_Click
	'The screen reader activates a star with a click; the touch handler does the rest for the finger.
	If mDisposed Or mReadOnly Then Return
	Dim t As B4XView = Sender
	Dim index As Int = t.Tag
	If dragging Then Return
	Dim newValue As Double = index + 1
	If newValue <> mValue Then
		mValue = newValue
		Draw
		MUKit.Raise1(mCallback, mEventName, "_ValueChanged", mValue)
	End If
End Sub
#if B4J
Private Sub star_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then star_Click
End Sub
#end if

Private Sub Pick (Gx As Float)
	Dim slot As Float = StarPx + 4dip
	Dim index As Int = Min(mCount - 1, Max(0, Floor(Gx / slot)))
	Dim within As Float = Min(1, Max(0, (Gx - index * slot) / StarPx))
	Dim v As Double = index + 1
	If mHalf And within <= 0.5 Then v = index + 0.5
	If Gx <= 0 And mHalf Then v = 0.5
	If v <> mValue Then
		mValue = v
		Draw
	End If
End Sub

Private Sub Commit
	dragging = False
	MUKit.Raise1(mCallback, mEventName, "_ValueChanged", mValue)
End Sub

Public Sub ApplyTheme
	Draw
End Sub

'The score, from 0 to Count. Half values are kept as they are (4.5) even when AllowHalf is off,
'so a read only rating can show an average. Setting it by code does not raise ValueChanged.
Public Sub setValue (Value As Double)
	mValue = Min(mCount, Max(0, Value))
	If mBase.IsInitialized Then
		Draw
		If mReadOnly Then MUNative.SetContentDescription(mBase, mDescription & ", " & ValueText & " " & mOfText & " " & mCount)
	End If
End Sub

Public Sub getValue As Double
	Return mValue
End Sub

Public Sub setCount (Value As Int)
	mCount = Max(1, Value)
	mValue = Min(mValue, mCount)
	Rebuild
End Sub

Public Sub getCount As Int
	Return mCount
End Sub

Public Sub setStarSize (Value As Int)
	mStarDip = Max(12, Value)
	Rebuild
End Sub

Public Sub getStarSize As Int
	Return mStarDip
End Sub

Public Sub setAllowHalf (Value As Boolean)
	mHalf = Value
End Sub

Public Sub getAllowHalf As Boolean
	Return mHalf
End Sub

Public Sub setReadOnly (Value As Boolean)
	mReadOnly = Value
	Rebuild
End Sub

Public Sub getReadOnly As Boolean
	Return mReadOnly
End Sub

'Color of the filled part. 0 uses the theme's warning color.
Public Sub setColor (Value As Int)
	mColor = Value
	Draw
End Sub

Public Sub getColor As Int
	Return mColor
End Sub

'Words for a screen reader ("Rate 3 of 5"). Use them to translate the control.
Public Sub SetTexts (RateWord As String, OfWord As String)
	mRateText = RateWord
	mOfText = OfWord
	Rebuild
End Sub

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
	If cv.IsInitialized Then cv.Release
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
