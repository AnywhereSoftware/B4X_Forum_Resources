B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#Event: TextChanged (Old As String, New As String)
#Event: EnterPressed
#Event: FocusChanged (HasFocus As Boolean)

'Internal text box of the ModernUI inputs (not a public component): an EditText on B4A, a TextField (or a TextArea when it is
'multiline) on B4J, with the small set of properties the inputs need. It raises EventName_TextChanged, EventName_EnterPressed
'and EventName_FocusChanged on the callback, so the input that owns it handles them like the events of the native view.
'On B4J it has no border, no background and no focus color: the input draws its own frame and ring around it.
Sub Class_Globals
	Private xui As XUI
	Private mCallback As Object
	Private mEvent As String
	Private mView As B4XView
	Private mMode As String = "default"
	Private mAlign As String = "left"
	Private mTextColor, mHintColor As Int
	Private mTextColorSet, mHintColorSet, mTransparent As Boolean
	Private mMultiline As Boolean
#if B4A
	Private ed As EditText
#else if B4J
	Private tf As TextField
	Private ta As TextArea
	Private mBusy As Boolean
#end if
End Sub

'Multiline True gives a text area that wraps and takes Enter as a new line; False a single line field.
Public Sub Initialize (Callback As Object, EventName As String, Multiline As Boolean)
	mCallback = Callback
	mEvent = EventName
	mMultiline = Multiline
#if B4A
	ed.Initialize("ed")
	ed.SingleLine = (Multiline = False)
	mView = ed
#else if B4J
	If Multiline Then
		ta.Initialize("ed")
		ta.WrapText = True
		mView = ta
	Else
		tf.Initialize("ed")
		mView = tf
	End If
	Restyle
#end if
End Sub

'The view to add to a parent.
Public Sub getView As B4XView
	Return mView
End Sub

'The platform control (an EditText or a TextField / TextArea), for what the library does not wrap.
Public Sub getNative As Object
#if B4A
	Return ed
#else if B4J
	If mMultiline Then Return ta
	Return tf
#end if
End Sub

Public Sub setText (Value As String)
	mView.Text = Value
End Sub

Public Sub getText As String
	Return mView.Text
End Sub

Public Sub setHint (Value As String)
#if B4A
	ed.Hint = Value
#else if B4J
	Dim jo As JavaObject = mView
	jo.RunMethod("setPromptText", Array(Value))
#end if
End Sub

Public Sub setHintColor (Value As Int)
	mHintColor = Value
	mHintColorSet = True
#if B4A
	ed.HintColor = Value
#else if B4J
	Restyle
#end if
End Sub

Public Sub setTextColor (Value As Int)
	mTextColor = Value
	mTextColorSet = True
#if B4A
	mView.TextColor = Value
#else if B4J
	Restyle
#end if
End Sub

Public Sub setFont (Value As B4XFont)
#if B4A
	mView.Font = Value
#else if B4J
	Dim jo As JavaObject = mView
	Dim native As Font = Value.ToNativeFont
	jo.RunMethod("setFont", Array(native))
#end if
End Sub

'No background of its own: the input draws the frame.
Public Sub MakeTransparent
	mTransparent = True
#if B4A
	mView.Color = xui.Color_Transparent
#else if B4J
	Restyle
#end if
End Sub

'"default", "text", "numbers" (digits), "decimal" (digits, point, comma and minus), "phone" or "multiline".
Public Sub setMode (Value As String)
	mMode = Value
#if B4A
	Select Value
		Case "text"
			ed.InputType = ed.INPUT_TYPE_TEXT
		Case "numbers"
			ed.InputType = ed.INPUT_TYPE_NUMBERS
		Case "phone"
			ed.InputType = ed.INPUT_TYPE_PHONE
		Case "multiline"
			ed.InputType = 0x20001
	End Select
#end if
End Sub

'A number keyboard: Signed allows a minus sign and Decimals a decimal separator.
Public Sub SetNumberKind (Signed As Boolean, Decimals As Boolean)
#if B4A
	'TYPE_CLASS_NUMBER = 2, TYPE_NUMBER_FLAG_SIGNED = 4096, TYPE_NUMBER_FLAG_DECIMAL = 8192
	Dim kind As Int = 2
	If Signed Then kind = Bit.Or(kind, 4096)
	If Decimals Then kind = Bit.Or(kind, 8192)
	Dim jo As JavaObject = ed
	jo.RunMethod("setInputType", Array(kind))
#else if B4J
	If Decimals Or Signed Then mMode = "decimal" Else mMode = "numbers"
#end if
End Sub

'"left", "center" or "topleft" (text area).
Public Sub setAlign (Value As String)
	mAlign = Value
#if B4A
	Select Value
		Case "center"
			ed.Gravity = Bit.Or(Gravity.CENTER_HORIZONTAL, Gravity.CENTER_VERTICAL)
		Case "topleft"
			ed.Gravity = Bit.Or(Gravity.TOP, Gravity.LEFT)
	End Select
#else if B4J
	Restyle
#end if
End Sub

Public Sub setSelectionStart (Value As Int)
#if B4A
	ed.SelectionStart = Value
#else if B4J
	Dim jo As JavaObject = mView
	jo.RunMethod("positionCaret", Array(Value))
#end if
End Sub

Public Sub getSelectionStart As Int
#if B4A
	Return ed.SelectionStart
#else if B4J
	Dim jo As JavaObject = mView
	Dim pos As Int = jo.RunMethod("getCaretPosition", Null)
	Return pos
#end if
End Sub

Public Sub RequestFocus
	mView.RequestFocus
End Sub

'-------------------------------------------------------------------------------------------------
' Events
'-------------------------------------------------------------------------------------------------

Private Sub Raise (Suffix As String, ParamCount As Int, A As Object, B As Object)
	If mCallback = Null Then Return
	If xui.SubExists(mCallback, mEvent & Suffix, ParamCount) = False Then Return
	Select ParamCount
		Case 0
			CallSub(mCallback, mEvent & Suffix)
		Case 1
			CallSub2(mCallback, mEvent & Suffix, A)
		Case Else
			CallSub3(mCallback, mEvent & Suffix, A, B)
	End Select
End Sub

#if B4A
Private Sub ed_TextChanged (Old As String, New As String)
	Raise("_TextChanged", 2, Old, New)
End Sub

Private Sub ed_EnterPressed
	Raise("_EnterPressed", 0, Null, Null)
End Sub

Private Sub ed_FocusChanged (HasFocus As Boolean)
	Raise("_FocusChanged", 1, HasFocus, Null)
End Sub
#else if B4J
Private Sub ed_TextChanged (Old As String, New As String)
	If mBusy Then Return
	Dim kept As String = KeepAllowed(New)
	If kept <> New Then
		'Characters the mode does not accept are taken out before anyone sees them.
		mBusy = True
		mView.Text = kept
		mBusy = False
		If kept = Old Then Return
		Raise("_TextChanged", 2, Old, kept)
		Return
	End If
	Raise("_TextChanged", 2, Old, New)
End Sub

Private Sub ed_Action
	Raise("_EnterPressed", 0, Null, Null)
End Sub

Private Sub ed_FocusChanged (HasFocus As Boolean)
	Raise("_FocusChanged", 1, HasFocus, Null)
End Sub

Private Sub KeepAllowed (Value As String) As String
	Dim allowed As String = ""
	Select mMode
		Case "numbers"
			allowed = "0123456789"
		Case "decimal"
			allowed = "0123456789.,-"
		Case "phone"
			allowed = "0123456789 +-()."
		Case Else
			Return Value
	End Select
	Dim sb As StringBuilder
	sb.Initialize
	For i = 0 To Value.Length - 1
		Dim c As String = Value.SubString2(i, i + 1)
		If allowed.Contains(c) Then sb.Append(c)
	Next
	Return sb.ToString
End Sub

'JavaFX styles the control with CSS: no background, no border, no focus color and the colors that were set.
Private Sub Restyle
	If mView.IsInitialized = False Then Return
	Dim css As String = "-fx-background-color: transparent; -fx-background-insets: 0; -fx-background-radius: 0; -fx-padding: 0;" & _
		" -fx-focus-color: transparent; -fx-faint-focus-color: transparent; -fx-control-inner-background: transparent; -fx-background: transparent;" & _
		" -fx-text-box-border: transparent; -fx-highlight-fill: " & Rgba(HighlightColor) & "; -fx-highlight-text-fill: " & Rgba(TextOrDefault) & ";"
	If mTextColorSet Then css = css & " -fx-text-fill: " & Rgba(mTextColor) & ";"
	If mHintColorSet Then css = css & " -fx-prompt-text-fill: " & Rgba(mHintColor) & ";"
	If mAlign = "center" Then css = css & " -fx-alignment: center;"
	Dim jo As JavaObject = mView
	jo.RunMethod("setStyle", Array(css))
End Sub

Private Sub TextOrDefault As Int
	If mTextColorSet Then Return mTextColor
	Return 0xFF000000
End Sub

'The text selection: the theme ring color at a low alpha, so selected text stays readable.
Private Sub HighlightColor As Int
	Return MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), 0.35)
End Sub

Private Sub Rgba (Value As Int) As String
	Dim r As Int = Bit.And(Bit.ShiftRight(Value, 16), 255)
	Dim g As Int = Bit.And(Bit.ShiftRight(Value, 8), 255)
	Dim b As Int = Bit.And(Value, 255)
	Dim a As Double = Bit.And(Bit.ShiftRight(Value, 24), 255) / 255
	Return "rgba(" & r & "," & g & "," & b & "," & a & ")"
End Sub
#end if
