B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Name, DisplayName: Name, FieldType: String, DefaultValue:
#DesignerProperty: Key: Text, DisplayName: Text (overrides the initials), FieldType: String, DefaultValue:
#DesignerProperty: Key: Ring, DisplayName: Ring, FieldType: Boolean, DefaultValue: False

'ModernUI avatar (ReUI look): a circle with a photo, or with initials on the muted color when there is
'no photo. Sizes are up to you: 24, 32, 40 and 56 dip are the usual ones (sm, default, lg, xl).
'Ring draws a 2dip ring in the background color, so overlapped avatars (a negative Gap in an MUStack)
'stay separated. Text replaces the initials, for example "+3".
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private ringView, body, photo, initialsView As B4XView
	Private mName As String
	Private mText As String
	Private mRing As Boolean
	Private mHasPhoto As Boolean
	Private mDescription As String
	Private mDisposed As Boolean
	Private Const RING_WIDTH As Int = 2dip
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
	mName = Props.GetDefault("Name", mName)
	mText = Props.GetDefault("Text", mText)
	mRing = Props.GetDefault("Ring", mRing)
	mBase.Color = xui.Color_Transparent
	ringView = xui.CreatePanel("")
	body = xui.CreatePanel("")
	Dim iv As ImageView
	iv.Initialize("")
	photo = iv
	photo.Visible = False
	MUNative.SetCenterCrop(photo)
	Dim l As Label
	l.Initialize("")
	initialsView = l
	initialsView.SetTextAlignment("CENTER", "CENTER")
	mBase.AddView(ringView, 0, 0, 1dip, 1dip)
	mBase.AddView(body, 0, 0, 1dip, 1dip)
	body.AddView(photo, 0, 0, 1dip, 1dip)
	body.AddView(initialsView, 0, 0, 1dip, 1dip)
	MUNative.SetClipToOutline(body)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
	ApplyTheme
End Sub

Private Sub Diameter As Int
	Return Min(mBase.Width, mBase.Height)
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If body.IsInitialized = False Then Return
	Dim d As Int = Min(Width, Height)
	Dim left As Int = (Width - d) / 2
	Dim top As Int = (Height - d) / 2
	Dim inset As Int = 0
	If mRing Then inset = RING_WIDTH
	ringView.SetLayoutAnimated(0, left, top, d, d)
	body.SetLayoutAnimated(0, left + inset, top + inset, Max(1dip, d - 2 * inset), Max(1dip, d - 2 * inset))
	photo.SetLayoutAnimated(0, 0, 0, Max(1dip, d - 2 * inset), Max(1dip, d - 2 * inset))
	initialsView.SetLayoutAnimated(0, 0, 0, Max(1dip, d - 2 * inset), Max(1dip, d - 2 * inset))
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim d As Int = Diameter
	Dim inset As Int = 0
	If mRing Then inset = RING_WIDTH
	ringView.Visible = mRing
	ringView.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 0, 0, d / 2)
	body.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, (d - 2 * inset) / 2)
	MUNative.SetClipToOutline(body)
	photo.Visible = mHasPhoto
	initialsView.Visible = Not(mHasPhoto)
	initialsView.Text = Initials
	initialsView.Font = MUTheme.Font(InitialsSize(d), 500)
	initialsView.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim description As String = mDescription
	If description = "" Then description = mName
	If description = "" Then description = mText
	If description = "" Then description = "Avatar"
	MUNative.SetContentDescription(mBase, description)
End Sub

'Text size that fits the circle: 12 for 24dip, 14 for 32dip, 16 for 40dip, 20 for 56dip and more.
Private Sub InitialsSize (DiameterPx As Int) As Float
	Dim dips As Float = DiameterPx / 1dip
	If dips <= 28 Then Return 12
	If dips <= 36 Then Return 14
	If dips <= 48 Then Return 16
	Return 20
End Sub

'Text if set, otherwise the first letter of the first and the last word of Name: "Ada Lovelace" is AL.
Private Sub Initials As String
	If mText <> "" Then Return mText
	Dim words As List
	words.Initialize
	For Each part As String In Regex.Split("\s+", mName.Trim)
		If part <> "" Then words.Add(part)
	Next
	If words.Size = 0 Then Return ""
	Dim first As String = words.Get(0)
	Dim result As String = first.SubString2(0, 1)
	If words.Size > 1 Then
		Dim last As String = words.Get(words.Size - 1)
		result = result & last.SubString2(0, 1)
	End If
	Return result.ToUpperCase
End Sub

'Shows a photo cropped to the circle. Pass Null to go back to the initials.
Public Sub SetImage (Picture As B4XBitmap)
	mHasPhoto = Picture <> Null
	If photo.IsInitialized Then
		If mHasPhoto Then photo.SetBitmap(Picture)
		ApplyTheme
	End If
End Sub

Public Sub setName (Value As String)
	mName = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getName As String
	Return mName
End Sub

Public Sub setText (Value As String)
	mText = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getText As String
	Return mText
End Sub

Public Sub setRing (Value As Boolean)
	mRing = Value
	If mBase.IsInitialized Then
		Layout(mBase.Width, mBase.Height)
		ApplyTheme
	End If
End Sub

Public Sub getRing As Boolean
	Return mRing
End Sub

'What a screen reader says (the name by default).
Public Sub setContentDescription (Value As String)
	mDescription = Value
	If mBase.IsInitialized Then ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
