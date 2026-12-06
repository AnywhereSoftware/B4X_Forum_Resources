B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Hint, DisplayName: Hint, FieldType: String, DefaultValue: Search
#DesignerProperty: Key: LeadingIcon, DisplayName: Leading icon (name from MUIcons), FieldType: String, DefaultValue: search
#DesignerProperty: Key: MaxSuggestions, DisplayName: Max suggestions, FieldType: Int, DefaultValue: 5
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: ItemSelected (Text As String, Index As Int)
#Event: TextChanged (Old As String, New As String)
#Event: Submitted (Text As String)

'ModernUI autocomplete (ReUI look): a text field that suggests items from a list while you type. Items that
'start with the text come first, then the ones that contain it. A tap on a suggestion fills the field and
'raises ItemSelected with the item and its position in the list you gave. Free text is allowed: Enter raises
'Submitted with whatever is typed. The suggestions open over the page; call HandleBack from Activity_KeyPress.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private input As MUInput
	Private listView As B4XView
	Private items, matches As List
	Private mMax As Int = 5
	Private mEmptyText As String = "No results"
	Private mEnabled As Boolean = True
	Private mDescription As String
	Private mSilent As Boolean
	Private mListOpen As Boolean
	Private mSuggestionsWord As String = "suggestions"
	Private mDisposed As Boolean
	Private Const ROW_H As Int = 44dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	items.Initialize
	matches.Initialize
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
	If items.IsInitialized = False Then
		items.Initialize
		matches.Initialize
	End If
	mMax = Max(1, Props.GetDefault("MaxSuggestions", mMax))
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	input.Initialize(Me, "input")
	input.AddToParent(mBase, 0, 0, mBase.Width, mBase.Height)
	input.Hint = Props.GetDefault("Hint", "Search")
	input.LeadingIcon = Props.GetDefault("LeadingIcon", "search")
	input.Enabled = mEnabled
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	If input.IsInitialized = False Then Return
	input.mBase.SetLayoutAnimated(0, 0, 0, Width, Height)
	input.Base_Resize(Width, Height)
End Sub

'The list the suggestions come from (strings).
Public Sub SetItems (Values As List)
	items.Clear
	For Each s As String In Values
		items.Add(s)
	Next
End Sub

Public Sub ItemList As List
	Dim result As List
	result.Initialize
	result.AddAll(items)
	Return result
End Sub

Private Sub input_TextChanged (Old As String, New As String)
	If mDisposed Or mSilent Then Return
	MUKit.Raise2(mCallback, mEventName, "_TextChanged", Old, New)
	Refresh(New)
End Sub

Private Sub input_FocusChanged (HasFocus As Boolean)
	If HasFocus = False Then CloseList
End Sub

Private Sub input_EnterPressed
	Dim v As String = input.Text
	CloseList
	MUKit.Raise1(mCallback, mEventName, "_Submitted", v)
End Sub

'Finds the items for Query and shows them.
Private Sub Refresh (Query As String)
	Dim q As String = Query.Trim.ToLowerCase
	matches.Clear
	If q = "" Then
		CloseList
		Return
	End If
	For i = 0 To items.Size - 1
		Dim s As String = items.Get(i)
		If s.ToLowerCase.StartsWith(q) Then matches.Add(i)
	Next
	For i = 0 To items.Size - 1
		Dim s2 As String = items.Get(i)
		Dim low As String = s2.ToLowerCase
		If low.StartsWith(q) = False And low.Contains(q) Then matches.Add(i)
	Next
	Do While matches.Size > mMax
		matches.RemoveAt(matches.Size - 1)
	Loop
	ShowList
End Sub

Private Sub ShowList
	CloseList
	If matches.Size = 0 And mEmptyText = "" Then Return
	Dim root As B4XView = MUOverlay.FindRoot(mBase)
	Dim rows As Int = Max(1, matches.Size)
	Dim h As Int = rows * ROW_H + 8dip
	Dim pos() As Int = MUOverlay.PositionIn(root, mBase)
	Dim w As Int = mBase.Width
	Dim left As Int = Max(8dip, Min(pos(0), root.Width - w - 8dip))
	'The keyboard covers the bottom of the screen: only the visible part counts when choosing above or below.
	Dim visibleH As Int = root.Height
	Try
		Dim r As JavaObject
		r.InitializeNewInstance("android.graphics.Rect", Null)
		Dim rootJo As JavaObject = root
		rootJo.RunMethod("getWindowVisibleDisplayFrame", Array(r))
		Dim loc() As Int = MUNative.LocationOnScreen(root)
		Dim bottom As Int = r.GetField("bottom")
		visibleH = Max(h + 16dip, Min(root.Height, bottom - loc(1)))
	Catch
		visibleH = root.Height
	End Try
	Dim top As Int = MUOverlay.PopupTop(pos(1), pos(1) + mBase.Height, h, visibleH)
	listView = xui.CreatePanel("")
	mListOpen = True
	root.AddView(listView, left, top, w, h)
	listView.SetColorAndBorder(MUTheme.GetColor(MUTheme.CARD), 1dip, MUTheme.GetColor(MUTheme.BORDER), MUTheme.ControlRadius + 2dip)
	MUNative.SetClickable(listView, True)
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	If matches.Size = 0 Then
		Dim empty As B4XView = MUKit.MakeLabel(listView, mEmptyText, 14, 400, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), "CENTER", 12dip, 4dip, w - 24dip, ROW_H)
		MUNative.SetContentDescription(empty, mEmptyText)
		Return
	End If
	For i = 0 To matches.Size - 1
		Dim index As Int = matches.Get(i)
		Dim row As B4XView = xui.CreatePanel("row")
		row.Color = xui.Color_Transparent
		row.Tag = index
		listView.AddView(row, 4dip, 4dip + i * ROW_H, w - 8dip, ROW_H)
		Dim text As String = items.Get(index)
		Dim lbl As B4XView = MUKit.MakeLabel(row, text, 14, 400, fore, "LEFT", 8dip, 0, w - 24dip, ROW_H)
		MUNative.SetSingleLineEllipsis(lbl)
		MUNative.SetDecorative(lbl)
		MUNative.SetRipple2(row, MUTheme.WithAlpha(fore, 0.08), MUTheme.ControlRadius, 0, 2dip)
		MUNative.SetContentDescription(row, text)
	Next
	MUNative.Announce(listView, matches.Size & " " & mSuggestionsWord)
End Sub

Private Sub row_Click
	Dim r As B4XView = Sender
	Dim index As Int = r.Tag
	Dim text As String = items.Get(index)
	CloseList
	mSilent = True
	input.Text = text
	mSilent = False
	MUNative.HideKeyboard(input.mBase)
	MUKit.Raise2(mCallback, mEventName, "_ItemSelected", text, index)
End Sub
#if B4J
Private Sub row_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then row_Click
End Sub
#end if

Private Sub CloseList
	If mListOpen Then
		listView.RemoveViewFromParent
		mListOpen = False
	End If
End Sub

Public Sub IsOpen As Boolean
	Return mListOpen
End Sub

'Call it from Activity_KeyPress: closes the suggestions and returns True when the back button was used on them.
Public Sub HandleBack As Boolean
	If mListOpen Then
		CloseList
		Return True
	End If
	Return False
End Sub

Public Sub ApplyTheme
	If input.IsInitialized Then input.ApplyTheme
End Sub

'Changing it by code does not open the suggestions.
Public Sub setText (Value As String)
	mSilent = True
	input.Text = Value
	mSilent = False
End Sub

Public Sub getText As String
	Return input.Text
End Sub

Public Sub setHint (Value As String)
	input.Hint = Value
End Sub

Public Sub getHint As String
	Return input.Hint
End Sub

Public Sub setLeadingIcon (Value As String)
	input.LeadingIcon = Value
End Sub

Public Sub getLeadingIcon As String
	Return input.LeadingIcon
End Sub

Public Sub setMaxSuggestions (Value As Int)
	mMax = Max(1, Value)
End Sub

Public Sub getMaxSuggestions As Int
	Return mMax
End Sub

'Text of the row shown when nothing matches. "" shows nothing at all.
Public Sub setEmptyText (Value As String)
	mEmptyText = Value
End Sub

Public Sub getEmptyText As String
	Return mEmptyText
End Sub

'The word a screen reader says after the count ("4 suggestions"), to translate the control.
Public Sub SetSuggestionsWord (Value As String)
	mSuggestionsWord = Value
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	If input.IsInitialized Then input.Enabled = Value
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	If input.IsInitialized Then input.ContentDescription = Value
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

#if B4A
Public Sub getEditText As EditText
	Return input.EditText
End Sub
#else if B4J
Public Sub getEditText As Object
	Return input.EditText
End Sub
#end if

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	CloseList
	If input.IsInitialized Then input.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
