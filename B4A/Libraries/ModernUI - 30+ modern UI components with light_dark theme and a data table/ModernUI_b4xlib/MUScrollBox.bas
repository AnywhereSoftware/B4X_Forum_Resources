B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Internal scroll view of the ModernUI components (not a public component): a ScrollView or HorizontalScrollView on B4A,
'a ScrollPane on B4J. Add View to a parent, add the content to Panel and read or set ScrollPosition in pixels.
Sub Class_Globals
	Private mHorizontal As Boolean
	Private mView As B4XView
#if B4A
	Private hs As HorizontalScrollView
	Private vs As ScrollView
#else if B4J
	Private sp As ScrollPane
	Private inner As Pane
#end if
End Sub

'ContentSize is the length of the content along the scrolling direction. Horizontal True scrolls sideways.
Public Sub Initialize (ContentSize As Int, Horizontal As Boolean)
	mHorizontal = Horizontal
#if B4A
	If Horizontal Then
		hs.Initialize(ContentSize, "")
		mView = hs
	Else
		vs.Initialize(ContentSize)
		mView = vs
	End If
#else if B4J
	sp.Initialize("")
	inner.Initialize("")
	sp.InnerNode = inner
	mView = sp
	Dim jo As JavaObject = sp
	jo.RunMethod("setStyle", Array("-fx-background-color: transparent; -fx-background: transparent; -fx-background-insets: 0; -fx-padding: 0; -fx-focus-color: transparent; -fx-faint-focus-color: transparent;"))
	jo.RunMethod("setFitToWidth", Array(Horizontal = False))
	jo.RunMethod("setFitToHeight", Array(Horizontal))
	SetContentSize(ContentSize)
#end if
End Sub

'The view to add to a parent.
Public Sub getView As B4XView
	Return mView
End Sub

'Where the content goes.
Public Sub getPanel As B4XView
#if B4A
	Dim p As B4XView
	If mHorizontal Then p = hs.Panel Else p = vs.Panel
	Return p
#else if B4J
	Dim p As B4XView = inner
	Return p
#end if
End Sub

'Changes the length of the content along the scrolling direction.
Public Sub SetContentSize (Size As Int)
#if B4A
	Dim p As B4XView = getPanel
	If mHorizontal Then p.Width = Size Else p.Height = Size
#else if B4J
	Dim s As Double = Size
	Dim jo As JavaObject = inner
	If mHorizontal Then
		jo.RunMethod("setMinWidth", Array(s))
		jo.RunMethod("setPrefWidth", Array(s))
	Else
		jo.RunMethod("setMinHeight", Array(s))
		jo.RunMethod("setPrefHeight", Array(s))
	End If
#end if
End Sub

'Pixels scrolled from the start.
Public Sub getScrollPosition As Int
#if B4A
	If mHorizontal Then Return hs.ScrollPosition
	Return vs.ScrollPosition
#else if B4J
	Dim jo As JavaObject = sp
	Dim room As Double = MoveRoom
	If room <= 0 Then Return 0
	Dim value As Double
	If mHorizontal Then value = jo.RunMethod("getHvalue", Null) Else value = jo.RunMethod("getVvalue", Null)
	Return Round(value * room)
#end if
End Sub

Public Sub setScrollPosition (Value As Int)
#if B4A
	If mHorizontal Then hs.ScrollPosition = Value Else vs.ScrollPosition = Value
#else if B4J
	Dim jo As JavaObject = sp
	Dim room As Double = MoveRoom
	If room <= 0 Then Return
	Dim fraction As Double = Max(0, Min(1, Value / room))
	If mHorizontal Then jo.RunMethod("setHvalue", Array(fraction)) Else jo.RunMethod("setVvalue", Array(fraction))
#end if
End Sub

#if B4J
'How far the content can move: its length minus the length of the view.
Private Sub MoveRoom As Double
	Dim p As B4XView = inner
	If mHorizontal Then Return p.Width - mView.Width
	Return p.Height - mView.Height
End Sub
#end if
