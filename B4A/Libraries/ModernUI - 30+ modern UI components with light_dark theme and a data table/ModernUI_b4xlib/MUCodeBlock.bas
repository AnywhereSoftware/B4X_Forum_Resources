B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Title, DisplayName: Title (a file name), FieldType: String, DefaultValue:
#DesignerProperty: Key: Language, DisplayName: Language, FieldType: String, DefaultValue: plain, List: plain|b4x|js|json|sql
#DesignerProperty: Key: LineNumbers, DisplayName: Line numbers, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: ShowCopy, DisplayName: Copy button, FieldType: Boolean, DefaultValue: True
#Event: Copied (Text As String)

'ModernUI code block (ReUI look): code in a monospace font on a muted card, with an optional title (a file name),
'a copy button, line numbers and a simple color for comments, strings, numbers and keywords in B4X, JavaScript
'(and the C family), JSON and SQL. The colors are the text colors of the theme, so they keep their contrast in
'every preset. Long lines scroll sideways. Use PreferredHeight to size the view.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private mCode As String
	Private mTitle As String
	Private mLanguage As String = "plain"
	Private mLineNumbers As Boolean
	Private mShowCopy As Boolean = True
	Private mDescription As String
	Private copy As MUCopyButton
	Private mDisposed As Boolean
	Private Const HEADER_H As Int = 44dip
	Private Const PAD As Int = 14dip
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
	mTitle = Props.GetDefault("Title", mTitle)
	mLanguage = NormalizeLanguage(Props.GetDefault("Language", mLanguage))
	mLineNumbers = Props.GetDefault("LineNumbers", mLineNumbers)
	mShowCopy = Props.GetDefault("ShowCopy", mShowCopy)
	mBase.Color = xui.Color_Transparent
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

Private Sub copy_Copied (Text As String)
	MUKit.Raise1(mCallback, mEventName, "_Copied", Text)
End Sub

Private Sub LineList As List
	Dim lines As List
	lines.Initialize
	Dim parts() As String = Regex.Split("\r?\n", mCode)
	For Each s As String In parts
		lines.Add(s)
	Next
	Return lines
End Sub

Private Sub HasHeader As Boolean
	Return mTitle <> "" Or mShowCopy
End Sub

Private Sub LineHeight As Int
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Font = MUTheme.Font(12.5, 400)
	x.Text = "M"
	SetMonospace(x)
	Return Max(16dip, MUNative.MeasureHeight(x, 1000dip))
End Sub

'Height in pixels that fits the header and every line of code.
Public Sub PreferredHeight As Int
	Dim h As Int = LineList.Size * LineHeight + 2 * PAD - 4dip
	If HasHeader Then h = h + HEADER_H
	Return h
End Sub

Private Sub MonoFont As B4XFont
	Return xui.CreateDefaultFont(12.5)
End Sub

Private Sub SetMonospace (Target As B4XView)
	Dim jo As JavaObject = Target
#if B4A
	Dim tf As JavaObject
	tf.InitializeStatic("android.graphics.Typeface")
	jo.RunMethod("setTypeface", Array(tf.GetField("MONOSPACE")))
#else if B4J
	Dim current As JavaObject = jo.RunMethod("getFont", Null)
	Dim size As Double = current.RunMethod("getSize", Null)
	Dim fonts As JavaObject
	fonts.InitializeStatic("javafx.scene.text.Font")
	jo.RunMethod("setFont", Array(fonts.RunMethod("font", Array("Monospaced", size))))
#end if
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	Dim w As Int = mBase.Width
	Dim h As Int = PreferredHeight
	If mBase.Height <> h Then mBase.SetLayoutAnimated(0, mBase.Left, mBase.Top, w, h)
	Dim card As B4XView = xui.CreatePanel("")
	mBase.AddView(card, 0, 0, w, h)
	card.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.CardRadius)
	MUNative.SetDecorative(card)
	Dim y As Int = 0
	If HasHeader Then
		Dim title As B4XView = MUKit.MakeLabel(mBase, mTitle, 13, 500, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), "LEFT", PAD, 0, w - PAD - 56dip, HEADER_H)
		MUNative.SetSingleLineEllipsis(title)
		If mTitle <> "" Then MUNative.SetHeading(title, True)
		Dim line As B4XView = xui.CreatePanel("")
		line.Color = MUTheme.GetColor(MUTheme.BORDER)
		mBase.AddView(line, 0, HEADER_H - 1dip, w, 1dip)
		MUNative.SetDecorative(line)
		If mShowCopy Then
			copy.Initialize(Me, "copy")
			copy.AddToParent(mBase, w - 52dip, (HEADER_H - 44dip) / 2, 44dip, 44dip)
			copy.Text = ""
			copy.Variant = "ghost"
			copy.Size = "sm"
			copy.Value = mCode
			copy.ContentDescription = "Copy code"
		End If
		y = HEADER_H
	End If
	Dim lines As List = LineList
	Dim lineH As Int = LineHeight
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim bodyTop As Int = y + PAD - 2dip
	Dim gutter As Int = 0
	If mLineNumbers Then
		gutter = 40dip
		Dim sb As StringBuilder
		sb.Initialize
		For i = 1 To lines.Size
			If i > 1 Then sb.Append(Chr(10))
			sb.Append(i)
		Next
		Dim nums As B4XView = MUKit.MakeLabel(mBase, sb.ToString, 12.5, 400, MUKit.CodeCommentColor, "RIGHT", 0, bodyTop, gutter - 10dip, lines.Size * lineH)
		SetMonospace(nums)
		nums.SetTextAlignment("TOP", "RIGHT")
		MUNative.SetDecorative(nums)
	End If
	'The text is as wide as the longest line, inside a scroller.
	Dim probe As B4XView = MUKit.MakeLabel(mBase, "M", 12.5, 400, fore, "LEFT", 0, 0, 10dip, 10dip)
	SetMonospace(probe)
	Dim charW As Int = MUNative.MeasureText(probe)
	probe.RemoveViewFromParent
	Dim longest As Int = 1
	For Each s As String In lines
		longest = Max(longest, s.Length)
	Next
	Dim textW As Int = Max(w - gutter - PAD, longest * charW + 8dip)
	Dim hsv As MUScrollBox
	hsv.Initialize(textW, True)
	mBase.AddView(hsv.View, gutter, bodyTop - 2dip, w - gutter - 4dip, lines.Size * lineH + 4dip)
	Dim code As B4XView = MUKit.MakeLabel(hsv.Panel, "", 12.5, 400, fore, "LEFT", 4dip, 2dip, textW, lines.Size * lineH)
	SetMonospace(code)
	code.SetTextAlignment("TOP", "LEFT")
	ApplyColors(code)
	If mDescription = "" Then MUNative.SetContentDescription(code, mCode) Else MUNative.SetContentDescription(code, mDescription & ". " & mCode)
End Sub

'---------------------------------------------------------------------- colors

Private Sub Keywords As Map
	Dim m As Map
	m.Initialize
	Dim list() As String
	Select mLanguage
		Case "b4x"
			list = Array As String("sub", "end", "if", "then", "else", "for", "each", "to", "next", "do", "while", "loop", "until", "select", "case", "return", "dim", "private", "public", "as", "true", "false", "null", "and", "or", "not", "exit", "continue", "const", "type", "class_globals", "me", "step", "try", "catch", "wait", "for", "sleep", "process_globals", "mod")
		Case "js"
			list = Array As String("function", "return", "if", "else", "for", "while", "do", "switch", "case", "break", "continue", "var", "let", "const", "new", "class", "extends", "import", "export", "from", "true", "false", "null", "undefined", "this", "try", "catch", "finally", "throw", "async", "await", "typeof", "in", "of", "public", "private", "static", "void", "int", "string", "boolean", "default")
		Case "sql"
			list = Array As String("select", "from", "where", "and", "or", "not", "insert", "into", "values", "update", "set", "delete", "create", "table", "alter", "drop", "join", "left", "right", "inner", "outer", "on", "group", "by", "order", "having", "limit", "as", "null", "is", "in", "like", "distinct", "union", "primary", "key", "index", "asc", "desc", "count", "sum", "avg", "min", "max")
		Case "json"
			list = Array As String("true", "false", "null")
		Case Else
			Dim none(0) As String
			list = none
	End Select
	For Each k As String In list
		m.Put(k, True)
	Next
	Return m
End Sub

'The pattern with one group per kind of token: 1 comment, 2 string, 3 number, 4 word.
Private Sub TokenPattern As String
	Select mLanguage
		Case "b4x"
			Return "('[^\n]*)|(" & Chr(34) & "(?:[^" & Chr(34) & "\n]|" & Chr(34) & Chr(34) & ")*" & Chr(34) & ")|(\b\d+(?:\.\d+)?\b)|(\b[A-Za-z_][A-Za-z0-9_]*\b)"
		Case "sql"
			Return "(--[^\n]*)|('(?:[^'\n]|'')*')|(\b\d+(?:\.\d+)?\b)|(\b[A-Za-z_][A-Za-z0-9_]*\b)"
		Case "json"
			Return "((?!))|(" & Chr(34) & "(?:[^" & Chr(34) & "\\\n]|\\.)*" & Chr(34) & ")|(-?\b\d+(?:\.\d+)?(?:[eE][+-]?\d+)?\b)|(\b[A-Za-z_][A-Za-z0-9_]*\b)"
	End Select
	Return "(//[^\n]*)|(" & Chr(34) & "(?:[^" & Chr(34) & "\\\n]|\\.)*" & Chr(34) & "|'(?:[^'\\\n]|\\.)*')|(\b\d+(?:\.\d+)?\b)|(\b[A-Za-z_][A-Za-z0-9_]*\b)"
End Sub

'Colors the text of Target by kind of token. Spans are Android's ForegroundColorSpan on a SpannableStringBuilder;
'on B4J the tokens are Text nodes of a TextFlow.
Private Sub ApplyColors (Target As B4XView)
#if B4A
	Dim spannable As JavaObject
	spannable.InitializeNewInstance("android.text.SpannableStringBuilder", Array(mCode))
	If mLanguage <> "plain" Then
		Dim kw As Map = Keywords
		Dim cComment As Int = MUKit.CodeCommentColor
		Dim cString As Int = MUTheme.GetColor(MUTheme.SUCCESS_TEXT)
		Dim cNumber As Int = MUTheme.GetColor(MUTheme.WARNING_TEXT)
		Dim cKeyword As Int = MUTheme.GetColor(MUTheme.INFO_TEXT)
		Dim mt As Matcher = Regex.Matcher(TokenPattern, mCode)
		Do While mt.Find
			Dim color As Int = 0
			If mt.Group(1) <> Null Then
				color = cComment
			Else If mt.Group(2) <> Null Then
				color = cString
			Else If mt.Group(3) <> Null Then
				color = cNumber
			Else If mt.Group(4) <> Null Then
				Dim word As String = mt.Group(4)
				If mLanguage = "js" Then
					If kw.ContainsKey(word) Then color = cKeyword
				Else
					If kw.ContainsKey(word.ToLowerCase) Then color = cKeyword
				End If
			End If
			If color <> 0 Then
				Dim span As JavaObject
				span.InitializeNewInstance("android.text.style.ForegroundColorSpan", Array(color))
				'33 is SPAN_EXCLUSIVE_EXCLUSIVE.
				spannable.RunMethod("setSpan", Array(span, mt.GetStart(0), mt.GetEnd(0), 33))
			End If
		Loop
	End If
	Dim tv As JavaObject = Target
	tv.RunMethod("setText", Array(spannable))
#else if B4J
	'A JavaFX label has one color, so the tokens go into a TextFlow of colored Text nodes laid over the (emptied) label.
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim lab As JavaObject = Target
	Dim font As JavaObject = lab.RunMethod("getFont", Null)
	Dim flow As JavaObject
	flow.InitializeNewInstance("javafx.scene.text.TextFlow", Null)
	Dim node As Node = flow
	Dim holder As B4XView = node
	Dim at As Int = 0
	If mLanguage <> "plain" Then
		Dim kw As Map = Keywords
		Dim cComment As Int = MUKit.CodeCommentColor
		Dim cString As Int = MUTheme.GetColor(MUTheme.SUCCESS_TEXT)
		Dim cNumber As Int = MUTheme.GetColor(MUTheme.WARNING_TEXT)
		Dim cKeyword As Int = MUTheme.GetColor(MUTheme.INFO_TEXT)
		Dim mt As Matcher = Regex.Matcher(TokenPattern, mCode)
		Do While mt.Find
			Dim color As Int = 0
			If mt.Group(1) <> Null Then
				color = cComment
			Else If mt.Group(2) <> Null Then
				color = cString
			Else If mt.Group(3) <> Null Then
				color = cNumber
			Else If mt.Group(4) <> Null Then
				Dim word As String = mt.Group(4)
				If mLanguage = "js" Then
					If kw.ContainsKey(word) Then color = cKeyword
				Else
					If kw.ContainsKey(word.ToLowerCase) Then color = cKeyword
				End If
			End If
			If color <> 0 Then
				If mt.GetStart(0) > at Then AddRun(holder, mCode.SubString2(at, mt.GetStart(0)), fore, font)
				AddRun(holder, mCode.SubString2(mt.GetStart(0), mt.GetEnd(0)), color, font)
				at = mt.GetEnd(0)
			End If
		Loop
	End If
	If at < mCode.Length Then AddRun(holder, mCode.SubString(at), fore, font)
	Dim parent As B4XView = Target.Parent
	parent.AddView(holder, Target.Left, Target.Top, Target.Width, Target.Height)
	Target.Text = ""
#end if
End Sub

#if B4J
Private Sub AddRun (Flow As B4XView, Value As String, Tint As Int, Font As JavaObject)
	Dim piece As JavaObject
	piece.InitializeNewInstance("javafx.scene.text.Text", Array(Value))
	piece.RunMethod("setFont", Array(Font))
	Dim colors As JavaObject
	colors.InitializeStatic("javafx.scene.paint.Color")
	Dim r As Int = Bit.And(Bit.ShiftRight(Tint, 16), 255)
	Dim g As Int = Bit.And(Bit.ShiftRight(Tint, 8), 255)
	Dim b As Int = Bit.And(Tint, 255)
	Dim a As Double = Bit.And(Bit.ShiftRight(Tint, 24), 255) / 255
	piece.RunMethod("setFill", Array(colors.RunMethod("rgb", Array(r, g, b, a))))
	Dim textNode As Node = piece
	Dim piece2 As B4XView = textNode
	Flow.AddView(piece2, 0, 0, 1, 1)
End Sub
#end if

'---------------------------------------------------------------------- properties

Private Sub NormalizeLanguage (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "plain", "b4x", "js", "json", "sql"
			Return v
		Case "javascript", "java", "c", "cs", "kotlin", "ts"
			Return "js"
		Case "b4a", "b4i", "b4j", "basic", "vb"
			Return "b4x"
	End Select
	Log("MUCodeBlock: unknown Language '" & Value & "', using plain.")
	Return "plain"
End Sub

Public Sub ApplyTheme
	Rebuild
End Sub

'The code. Tabs are shown as four spaces.
Public Sub setCode (Value As String)
	mCode = Value.Replace(Chr(9), "    ")
	Rebuild
End Sub

Public Sub getCode As String
	Return mCode
End Sub

Public Sub setTitle (Value As String)
	mTitle = Value
	Rebuild
End Sub

Public Sub getTitle As String
	Return mTitle
End Sub

'plain, b4x, js, json or sql (a few names such as javascript, java or kotlin are accepted).
Public Sub setLanguage (Value As String)
	mLanguage = NormalizeLanguage(Value)
	Rebuild
End Sub

Public Sub getLanguage As String
	Return mLanguage
End Sub

Public Sub setLineNumbers (Value As Boolean)
	mLineNumbers = Value
	Rebuild
End Sub

Public Sub getLineNumbers As Boolean
	Return mLineNumbers
End Sub

Public Sub setShowCopy (Value As Boolean)
	mShowCopy = Value
	Rebuild
End Sub

Public Sub getShowCopy As Boolean
	Return mShowCopy
End Sub

'What a screen reader says before the code ("Example in B4X"). The code itself is read after it.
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
	If copy.IsInitialized Then copy.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
