B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'What a mouse and a keyboard add on a desktop (B4J), for every ModernUI component at once. Call Enable once, after the form is shown:
'
'    MainForm.Show
'    MUDesktop.Enable(MainForm.RootPane, Me, "desktop")     'the callback and the name are optional (Null, "")
'
'- The pointer is a hand over anything that reacts to a click, and that component dims a little while the mouse is on it.
'- Tab and Shift+Tab move through the text fields and the clickable components in the order they were added. The one that has the
'  keyboard shows a focus ring. Space and Enter click it. Arrow keys, Home and End go to the component that asked for them (the slider).
'- Escape raises EventName_Escape on the callback, so the app can close its dialog or go back.
'On B4A every call does nothing: touch and TalkBack are handled by the components themselves.
Sub Process_Globals
	Private xui As XUI
#if B4J
	Private scene, root As JavaObject
	Private mCallback As Object
	Private mEvent As String
	Private enabled As Boolean
	Private hovered, keyboardNode As JavaObject
	Private hoveredTarget As JavaObject
	Private hoveredOpacity As Double
	Private savedStyle As String
	Private keyHandlers As Map
#end if
End Sub

'AnyView is any view of the window (after the form is shown). Callback and EventName are for the Escape key; pass Null and "" to skip it.
Public Sub Enable (AnyView As B4XView, Callback As Object, EventName As String)
#if B4J
	If enabled Then Return
	Try
		Dim jo As JavaObject = AnyView
		scene = jo.RunMethod("getScene", Null)
		If scene.IsInitialized = False Then
			Log("MUDesktop.Enable: the view is not in a window yet, call it after Show.")
			Return
		End If
		root = scene.RunMethod("getRoot", Null)
		mCallback = Callback
		mEvent = EventName
		If keyHandlers.IsInitialized = False Then keyHandlers.Initialize
		AddFilter("javafx.scene.input.MouseEvent", "MOUSE_MOVED", "mv")
		AddFilter("javafx.scene.input.MouseEvent", "MOUSE_PRESSED", "mp")
		AddFilter("javafx.scene.input.KeyEvent", "KEY_PRESSED", "kd")
		Dim leave As Object = scene.CreateEvent("javafx.event.EventHandler", "mx", Null)
		scene.RunMethod("setOnMouseExited", Array(leave))
		enabled = True
	Catch
		Log("MUDesktop.Enable: " & LastException.Message)
	End Try
#end if
End Sub

'A component that wants the arrow keys, Home, End, Page Up and Page Down while it has the keyboard: Owner.KeySub (Code As String)
'is called with the key name (LEFT, RIGHT, UP, DOWN, HOME, END, PAGE_UP, PAGE_DOWN).
Public Sub RegisterKeys (View As B4XView, Owner As Object, KeySub As String)
#if B4J
	If keyHandlers.IsInitialized = False Then keyHandlers.Initialize
	Dim jo As JavaObject = View
	keyHandlers.Put(Id(jo), Array(Owner, KeySub))
#end if
End Sub

'Where the focus ring is, as "x,y,w,h" in the window (empty when no component has the keyboard). For tests.
Public Sub RingInfo As String
#if B4J
	If keyboardNode.IsInitialized = False Then Return ""
	Dim local As JavaObject = keyboardNode.RunMethod("getLayoutBounds", Null)
	Dim b As JavaObject = keyboardNode.RunMethod("localToScene", Array(local))
	Dim x As Int = b.RunMethod("getMinX", Null)
	Dim y As Int = b.RunMethod("getMinY", Null)
	Dim w As Int = b.RunMethod("getWidth", Null)
	Dim h As Int = b.RunMethod("getHeight", Null)
	Return x & "," & y & "," & w & "," & h
#else
	Return ""
#end if
End Sub

#if B4J
Private Sub AddFilter (EventClass As String, TypeName As String, Name As String)
	Dim cls As JavaObject
	cls.InitializeStatic(EventClass)
	Dim h As Object = scene.CreateEvent("javafx.event.EventHandler", Name, Null)
	scene.RunMethod("addEventFilter", Array(cls.GetField(TypeName), h))
End Sub

'---------------------------------------------------------------------------------------------- helpers

Private Sub Id (N As JavaObject) As Int
	Dim h As Int = N.RunMethod("hashCode", Null)
	Return h
End Sub

'A node reacts to the mouse when it has a click handler or asked for keys (the slider).
Private Sub ClickHandler (N As JavaObject) As Boolean
	If keyHandlers.IsInitialized Then
		If keyHandlers.ContainsKey(Id(N)) Then Return True
	End If
	Dim h As JavaObject = N.RunMethod("getOnMouseClicked", Null)
	Return h.IsInitialized
End Sub

Private Sub ParentOf (N As JavaObject) As JavaObject
	Dim p As JavaObject = N.RunMethod("getParent", Null)
	Return p
End Sub

'The nearest node, from Start up, that reacts to a click and is enabled.
Private Sub FindClickable (Start As JavaObject) As JavaObject
	Dim n As JavaObject = Start
	Dim hops As Int = 0
	Do While n.IsInitialized And hops < 40
		If n.RunMethod("isDisabled", Null) = True Then Exit
		If ClickHandler(n) Then Return n
		n = ParentOf(n)
		hops = hops + 1
	Loop
	Dim none As JavaObject
	Return none
End Sub

Private Sub Cursor (Name As String)
	Dim cursors As JavaObject
	cursors.InitializeStatic("javafx.scene.Cursor")
	scene.RunMethod("setCursor", Array(cursors.GetField(Name)))
End Sub

Private Sub Rgba (Value As Int) As String
	Dim r As Int = Bit.And(Bit.ShiftRight(Value, 16), 255)
	Dim g As Int = Bit.And(Bit.ShiftRight(Value, 8), 255)
	Dim b As Int = Bit.And(Value, 255)
	Dim a As Double = Bit.And(Bit.ShiftRight(Value, 24), 255) / 255
	Return "rgba(" & r & "," & g & "," & b & "," & a & ")"
End Sub

'---------------------------------------------------------------------------------------------- hover

Private Sub ClearHover
	If hoveredTarget.IsInitialized Then
		hoveredTarget.RunMethod("setOpacity", Array(hoveredOpacity))
	End If
	Dim none As JavaObject
	hovered = none
	hoveredTarget = none
End Sub

'The mouse moved: hand cursor and a light dim over what can be clicked.
Private Sub mv_Event (MethodName As String, Args() As Object) As Object
	Try
		Dim ev As JavaObject = Args(0)
		Dim target As JavaObject = ev.RunMethod("getTarget", Null)
		Dim found As JavaObject
		If GetType(target).Contains("Scene") = False Then found = FindClickable(target)
		If found.IsInitialized Then
			If hovered.IsInitialized And Id(found) = Id(hovered) Then Return Null
			ClearHover
			hovered = found
			Dim visual As JavaObject = found
			Dim asNode As Node = found
			Dim box As B4XView = asNode
			'A transparent touch panel sits over the visible body, so the body (its parent) is what dims.
			If box.Color = 0 Then
				Dim up As JavaObject = ParentOf(found)
				If up.IsInitialized Then visual = up
			End If
			hoveredTarget = visual
			hoveredOpacity = visual.RunMethod("getOpacity", Null)
			Dim dimmed As Double = Min(hoveredOpacity, 0.86)
			visual.RunMethod("setOpacity", Array(dimmed))
			Cursor("HAND")
		Else
			If hovered.IsInitialized Then
				ClearHover
				Cursor("DEFAULT")
			End If
		End If
	Catch
		Log("MUDesktop.mv: " & LastException.Message)
	End Try
	Return Null
End Sub

'---------------------------------------------------------------------------------------------- keyboard ring

Private Sub HideRing
	If keyboardNode.IsInitialized Then
		keyboardNode.RunMethod("setStyle", Array(savedStyle))
		Dim none As JavaObject
		keyboardNode = none
	End If
End Sub

Private Sub ShowRing (N As JavaObject)
	HideRing
	keyboardNode = N
	savedStyle = N.RunMethod("getStyle", Null)
	Dim ring As String = Rgba(MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), 0.9))
	Dim radius As Double = MUTheme.ControlRadius + 2
	N.RunMethod("setStyle", Array(savedStyle & "; -fx-border-color: " & ring & "; -fx-border-width: 2; -fx-border-radius: " & radius & ";"))
End Sub

'The mouse left the window: nothing is hovered any more.
Private Sub mx_Event (MethodName As String, Args() As Object) As Object
	If hovered.IsInitialized Then
		ClearHover
		Cursor("DEFAULT")
	End If
	Return Null
End Sub

'Clicking with the mouse takes the keyboard ring away.
Private Sub mp_Event (MethodName As String, Args() As Object) As Object
	If keyboardNode.IsInitialized Then HideRing
	Return Null
End Sub

'The nodes Tab can reach, in the order they were added.
Private Sub Collect (N As JavaObject, Into As List)
	If N.RunMethod("isVisible", Null) = False Then Return
	If N.RunMethod("isDisabled", Null) = True Then Return
	Dim cls As String = GetType(N)
	Dim input As Boolean = (cls.Contains("TextField") Or cls.Contains("TextArea")) And cls.Contains("$") = False
	If input Or ClickHandler(N) Then
		Dim bounds As JavaObject = N.RunMethod("getLayoutBounds", Null)
		Dim w As Double = bounds.RunMethod("getWidth", Null)
		Dim h As Double = bounds.RunMethod("getHeight", Null)
		If w > 4 And h > 4 Then Into.Add(N)
	End If
	Dim kids As List
	Try
		kids = N.RunMethod("getChildrenUnmodifiable", Null)
	Catch
		Return	'A leaf (an image, a text) has no children.
	End Try
	If kids.IsInitialized = False Then Return
	For i = 0 To kids.Size - 1
		Dim k As JavaObject = kids.Get(i)
		Collect(k, Into)
	Next
End Sub

Private Sub MoveFocus (Backwards As Boolean)
	Dim all As List
	all.Initialize
	Collect(root, all)
	If all.Size = 0 Then Return
	Dim current As Int = -1
	Dim at As JavaObject
	If keyboardNode.IsInitialized Then
		at = keyboardNode
	Else
		at = scene.RunMethod("getFocusOwner", Null)
	End If
	If at.IsInitialized Then
		For i = 0 To all.Size - 1
			Dim n As JavaObject = all.Get(i)
			If Id(n) = Id(at) Then
				current = i
				Exit
			End If
		Next
	End If
	Dim nextIndex As Int
	If Backwards Then
		nextIndex = (current - 1 + all.Size) Mod all.Size
		If current = -1 Then nextIndex = all.Size - 1
	Else
		nextIndex = (current + 1) Mod all.Size
	End If
	Dim target As JavaObject = all.Get(nextIndex)
	Dim cls As String = GetType(target)
	If (cls.Contains("TextField") Or cls.Contains("TextArea")) And cls.Contains("$") = False Then
		HideRing
		target.RunMethod("requestFocus", Null)
	Else
		'Nothing else may keep the typing focus while the ring is on a component.
		root.RunMethod("setFocusTraversable", Array(True))
		root.RunMethod("requestFocus", Null)
		ShowRing(target)
	End If
	ClearHover
End Sub

Private Sub Click (N As JavaObject)
	Try
		Dim types, buttons, cls As JavaObject
		types.InitializeStatic("javafx.scene.input.MouseEvent")
		buttons.InitializeStatic("javafx.scene.input.MouseButton")
		Dim zero As Double = 0
		Dim ev As JavaObject
		ev.InitializeNewInstance("javafx.scene.input.MouseEvent", Array(types.GetField("MOUSE_CLICKED"), zero, zero, zero, zero, buttons.GetField("PRIMARY"), 1, False, False, False, False, True, False, False, False, True, False, Null))
		cls.InitializeStatic("javafx.event.Event")
		cls.RunMethod("fireEvent", Array(N, ev))
	Catch
		Log("MUDesktop.Click: " & LastException.Message)
	End Try
End Sub

Private Sub kd_Event (MethodName As String, Args() As Object) As Object
	Try
		Dim ev As JavaObject = Args(0)
		Dim code As String = ev.RunMethod("getCode", Null)
		Select code
			Case "TAB"
				Dim shift As Boolean = ev.RunMethod("isShiftDown", Null)
				ev.RunMethod("consume", Null)
				MoveFocus(shift)
			Case "ESCAPE"
				HideRing
				If mCallback <> Null And mEvent <> "" Then
					If xui.SubExists(mCallback, mEvent & "_Escape", 0) Then CallSub(mCallback, mEvent & "_Escape")
				End If
			Case "SPACE", "ENTER"
				If keyboardNode.IsInitialized Then
					ev.RunMethod("consume", Null)
					Click(keyboardNode)
				End If
			Case "LEFT", "RIGHT", "UP", "DOWN", "HOME", "END", "PAGE_UP", "PAGE_DOWN"
				If keyboardNode.IsInitialized Then
					Dim key As Object = keyHandlers.Get(Id(keyboardNode))
					If key <> Null Then
						Dim pair() As Object = key
						ev.RunMethod("consume", Null)
						CallSub2(pair(0), pair(1), code)
					End If
				End If
		End Select
	Catch
		Log("MUDesktop.kd: " & LastException.Message)
	End Try
	Return Null
End Sub
#end if
