B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Helpers for the components that open something over the page (a select list, a menu, a sheet).
Sub Process_Globals
	Private xui As XUI
End Sub

'The layout that covers the screen: the top-most B4A layout (activity or panel) above Anchor.
'Overlays are added to it so that they are drawn over everything else.
Public Sub FindRoot (Anchor As B4XView) As B4XView
	Dim best As B4XView = Anchor
	Try
		Dim p As B4XView = Anchor.Parent
		Do While p.IsInitialized
			If IsLayout(p) Then best = p
			p = p.Parent
		Loop
	Catch
		'Going up past the top view reaches the ViewRootImpl, which is not a view: that is the end of the walk.
		If LastException.Message.Contains("ViewRootImpl") = False Then Log("MUOverlay.FindRoot: " & LastException.Message)
	End Try
	Return best
End Sub

Private Sub IsLayout (V As B4XView) As Boolean
	'View.toString starts with the class name: "anywheresoftware.b4a.BALayout{...}".
	Dim jo As JavaObject = V
	Dim description As String = jo.RunMethod("toString", Null)
	Return description.StartsWith("anywheresoftware.b4a.BALayout") Or description.StartsWith("anywheresoftware.b4a.objects.PanelWrapper")
End Sub

'Position of Anchor inside Root in pixels: Array(left, top). It includes any scrolling of the parents.
Public Sub PositionIn (Root As B4XView, Anchor As B4XView) As Int()
	Dim a() As Int = MUNative.LocationOnScreen(Anchor)
	Dim r() As Int = MUNative.LocationOnScreen(Root)
	Dim result() As Int = Array As Int(a(0) - r(0), a(1) - r(1))
	Return result
End Sub

'Top of a popup of PopupHeight that opens next to an anchor that occupies AnchorTop..AnchorBottom of a
'root that is RootHeight tall: below the anchor when it fits, above it otherwise.
Public Sub PopupTop (AnchorTop As Int, AnchorBottom As Int, PopupHeight As Int, RootHeight As Int) As Int
	Dim gap As Int = 4dip
	Dim spaceBelow As Int = RootHeight - AnchorBottom - gap
	Dim spaceAbove As Int = AnchorTop - gap
	If spaceBelow >= PopupHeight Or spaceBelow >= spaceAbove Then
		Return Min(AnchorBottom + gap, Max(8dip, RootHeight - PopupHeight - 8dip))
	End If
	Return Max(8dip, AnchorTop - gap - PopupHeight)
End Sub
