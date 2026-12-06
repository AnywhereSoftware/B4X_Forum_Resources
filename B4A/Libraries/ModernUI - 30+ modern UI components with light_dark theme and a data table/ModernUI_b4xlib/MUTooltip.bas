B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'ModernUI tooltip (ReUI look): a small dark bubble with a short text that appears over a view while it is held
'(a long press) and goes away by itself. It explains icon-only controls to people who can see them; a screen
'reader reads the ContentDescription of the view as usual, so keep that too.
'
'    Dim tip As MUTooltip
'    tip.Initialize(Me, "tip")
'    tip.Attach(saveButton.mBase, "Save the draft")     'long press shows it
'    tip.Show(otherView, "Shown by code")
Sub Class_Globals
	Private xui As XUI
	Public Tag As Object
	Private bubble As B4XView
	Private mOpen As Boolean
	Private mToken As Int
	Private mHover As Int
	Private targets As Map
	Private mDuration As Int = 2200
	Private mDisposed As Boolean
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	targets.Initialize
End Sub

'Makes a long press on Target (and on the views inside it) show Text.
Public Sub Attach (Target As B4XView, Text As String)
	If targets.IsInitialized = False Then targets.Initialize
	Register(Target, Text)
End Sub

Private Sub Register (V As B4XView, Text As String)
	Dim jo As JavaObject = V
	Dim key As Int = jo.RunMethod("hashCode", Null)
	targets.Put(key, Text)
#if B4A
	Dim listener As Object = jo.CreateEvent("android.view.View$OnLongClickListener", "held", True)
	jo.RunMethod("setOnLongClickListener", Array(listener))
	'Only containers have children; for an image or a label the count is not available.
	Dim count As Int = 0
	Try
		count = V.NumberOfViews
	Catch
		count = 0
	End Try
	For i = 0 To count - 1
		Register(V.GetView(i), Text)
	Next
#else if B4J
	'A mouse has no long press: the bubble shows when the pointer rests on the view and goes when it leaves.
	Dim enter As Object = jo.CreateEvent("javafx.event.EventHandler", "hover", Null)
	jo.RunMethod("setOnMouseEntered", Array(enter))
	jo.RunMethod("setOnMouseExited", Array(enter))
#end if
End Sub

#if B4A
Private Sub held_Event (MethodName As String, Args() As Object) As Object
	Dim target As B4XView = Args(0)
	Dim jo As JavaObject = target
	Dim key As Int = jo.RunMethod("hashCode", Null)
	If targets.ContainsKey(key) Then
		'The text is shown over the view that holds the tooltip, so find the top one with the same text.
		Show(target, targets.Get(key))
	End If
	Return True
End Sub
#else if B4J
Private Sub hover_Event (MethodName As String, Args() As Object) As Object
	Dim ev As JavaObject = Args(0)
	Dim kind As JavaObject = ev.RunMethod("getEventType", Null)
	Dim name As String = kind.RunMethod("getName", Null)
	mHover = mHover + 1
	If name = "MOUSE_ENTERED" Then
		Dim source As Node = ev.RunMethod("getSource", Null)
		Dim target As B4XView = source
		Dim jo As JavaObject = target
		Dim key As Int = jo.RunMethod("hashCode", Null)
		If targets.ContainsKey(key) Then HoverShow(mHover, target, targets.Get(key))
	Else
		Hide
	End If
	Return Null
End Sub

Private Sub HoverShow (Token As Int, Target As B4XView, Text As String)
	Sleep(450)
	If Token = mHover And mDisposed = False Then Show(Target, Text)
End Sub
#end if

'Shows Text over Target now.
Public Sub Show (Target As B4XView, Text As String)
	If mDisposed Then Return
	Hide
	Dim root As B4XView = MUOverlay.FindRoot(Target)
	Dim pos() As Int = MUOverlay.PositionIn(root, Target)
	Dim l As Label
	l.Initialize("")
	Dim lv As B4XView = l
	lv.Font = MUTheme.Font(12, 500)
	lv.Text = Text
	Dim maxW As Int = root.Width - 24dip
	Dim w As Int = Min(maxW, MUNative.MeasureText(lv) + 24dip)
	Dim h As Int = 28dip
	If w >= maxW Then h = Max(28dip, MUNative.MeasureHeight(lv, w - 24dip) + 12dip)
	Dim left As Int = Max(12dip, Min(pos(0) + (Target.Width - w) / 2, root.Width - w - 12dip))
	Dim top As Int = pos(1) - h - 6dip
	If top < 8dip Then top = pos(1) + Target.Height + 6dip
	bubble = xui.CreatePanel("")
	root.AddView(bubble, left, top, w, h)
	bubble.SetColorAndBorder(MUTheme.GetColor(MUTheme.FOREGROUND), 0, 0, MUTheme.ControlRadius)
	mOpen = True
	Dim t As B4XView = MUKit.MakeLabel(bubble, Text, 12, 500, MUTheme.GetColor(MUTheme.BACKGROUND), "CENTER", 12dip, 0, w - 24dip, h)
	MUNative.SetDecorative(t)
	MUNative.SetDecorative(bubble)
	bubble.Alpha = 0
	bubble.SetAlphaAnimated(MUNative.Duration(120), 1)
	mToken = mToken + 1
	Dim mine As Int = mToken
	Sleep(mDuration)
	If mine = mToken And mOpen And mDisposed = False Then Hide
End Sub

Public Sub Hide
	mToken = mToken + 1
	If mOpen Then
		bubble.RemoveViewFromParent
		mOpen = False
	End If
End Sub

Public Sub IsOpen As Boolean
	Return mOpen
End Sub

'Milliseconds the bubble stays. Default 2200.
Public Sub setDuration (Value As Int)
	mDuration = Max(500, Value)
End Sub

Public Sub getDuration As Int
	Return mDuration
End Sub

Public Sub Dispose
	mDisposed = True
	Hide
End Sub
