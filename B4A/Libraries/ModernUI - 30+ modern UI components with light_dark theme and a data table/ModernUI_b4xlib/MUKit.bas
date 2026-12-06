B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Internal helpers shared by the newer components (steppers, chips, trees...). Not part of the public API.
Sub Process_Globals
	Private xui As XUI
End Sub

'A label with the theme font. Align is "LEFT", "CENTER" or "RIGHT"; it is centered vertically.
Public Sub MakeLabel (Parent As B4XView, Value As String, SizeSp As Float, Weight As Int, TextColor As Int, Align As String, Left As Int, Top As Int, Width As Int, Height As Int) As B4XView
	Dim l As Label
	l.Initialize("")
	Dim v As B4XView = l
	v.Font = MUTheme.Font(SizeSp, Weight)
	v.TextColor = TextColor
	v.Text = Value
	v.SetTextAlignment("CENTER", Align)
	Parent.AddView(v, Left, Top, Max(1dip, Width), Max(1dip, Height))
	Return v
End Sub

'A decorative image view that draws a ModernUI icon.
Public Sub MakeIcon (Parent As B4XView, Name As String, SizePx As Int, Color As Int, Stroke As Float, Left As Int, Top As Int) As B4XView
	Dim iv As ImageView
	iv.Initialize("")
	Dim v As B4XView = iv
	Parent.AddView(v, Left, Top, SizePx, SizePx)
	Dim bmp As B4XBitmap = MUIcons.Render(Name, SizePx, Color, Stroke)
	If bmp.IsInitialized Then v.SetBitmap(bmp)
	MUNative.SetDecorative(v)
	Return v
End Sub

'Removes every child of a view, so a component can rebuild itself.
Public Sub Clear (Target As B4XView)
	Do While Target.NumberOfViews > 0
		Target.GetView(0).RemoveViewFromParent
	Loop
End Sub

'Calls Callback_EventName_Suffix when it exists. Returns True when it was raised.
Public Sub Raise0 (Callback As Object, EventName As String, Suffix As String) As Boolean
	If Callback = Null Then Return False
	If xui.SubExists(Callback, EventName & Suffix, 0) Then
		CallSub(Callback, EventName & Suffix)
		Return True
	End If
	Return False
End Sub

Public Sub Raise1 (Callback As Object, EventName As String, Suffix As String, Arg As Object) As Boolean
	If Callback = Null Then Return False
	If xui.SubExists(Callback, EventName & Suffix, 1) Then
		CallSub2(Callback, EventName & Suffix, Arg)
		Return True
	End If
	Return False
End Sub

Public Sub Raise2 (Callback As Object, EventName As String, Suffix As String, Arg1 As Object, Arg2 As Object) As Boolean
	If Callback = Null Then Return False
	If xui.SubExists(Callback, EventName & Suffix, 2) Then
		CallSub3(Callback, EventName & Suffix, Arg1, Arg2)
		Return True
	End If
	Return False
End Sub

'The color of a comment in a code block: the muted text color, moved toward the main text color until it reads
'at 4.5 to 1 on the muted card (the muted text on the muted card is a little under that in the light presets).
Public Sub CodeCommentColor As Int
	Dim bg As Int = MUTheme.GetColor(MUTheme.MUTED)
	Dim c As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim guard As Int = 0
	Do While MUTheme.Contrast(c, bg) < 4.5 And guard < 10
		c = MUTheme.Blend(fore, c, 0.2)
		guard = guard + 1
	Loop
	Return c
End Sub
