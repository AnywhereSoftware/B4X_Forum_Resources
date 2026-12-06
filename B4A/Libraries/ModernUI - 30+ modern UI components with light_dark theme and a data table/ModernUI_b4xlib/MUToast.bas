B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@

'ModernUI toast (ReUI look): a small card that floats over the page and disappears by itself.
'Several toasts stack. Tone is "neutral", "success", "info", "warning" or "destructive".
'
'  Dim toast As MUToast
'  toast.Initialize(Me, "")
'  toast.Show(Activity, "Saved", "success")
'  toast.Show2(Activity, "Message sent", "We will reply soon.", "info", 4000)
Sub Class_Globals
	Private xui As XUI
	Public Tag As Object
	Private entries As List
	Private mRoot As B4XView
	Private mPosition As String = "bottom"
	Private mDuration As Int = 3000
	Private Const GAP As Int = 8dip
	Private Const EDGE As Int = 24dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	entries.Initialize
End Sub

'Shows a one-line toast for the default duration (3 seconds).
Public Sub Show (Root As B4XView, Title As String, Tone As String)
	Show2(Root, Title, "", Tone, mDuration)
End Sub

'Shows a toast with a title and an optional message for DurationMs milliseconds.
Public Sub Show2 (Root As B4XView, Title As String, Message As String, Tone As String, DurationMs As Int)
	mRoot = Root
	Dim w As Int = Min(Root.Width - 32dip, 400dip)
	Dim left As Int = (Root.Width - w) / 2
	Dim card As MUCard
	card.Initialize(Me, "")
	card.Padding = "sm"
	card.AddToParent(Root, left, Root.Height, w, 60dip)
	Dim content As B4XView = card.Content
	Dim contentWidth As Int = content.Width
	Dim textLeft As Int = 0
	Dim toneRole As Int = RoleOfTone(Tone)
	If toneRole >= 0 Then
		textLeft = 16dip
		Dim dot As B4XView = xui.CreatePanel("")
		content.AddView(dot, 0, 6dip, 8dip, 8dip)
		dot.SetColorAndBorder(MUTheme.GetColor(toneRole), 0, 0, 4dip)
	End If
	Dim titleView As B4XView = MakeLabel(content, Title, 14, 600, MUTheme.GetColor(MUTheme.FOREGROUND))
	titleView.SetLayoutAnimated(0, textLeft, 0, contentWidth - textLeft, 20dip)
	MUNative.SetSingleLineEllipsis(titleView)
	Dim textHeight As Int = 20dip
	Dim description As String = Title
	If Message <> "" Then
		Dim messageView As B4XView = MakeLabel(content, Message, 14, 400, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND))
		Dim messageHeight As Int = MUNative.MeasureHeight(messageView, contentWidth - textLeft)
		messageView.SetLayoutAnimated(0, textLeft, 24dip, contentWidth - textLeft, messageHeight)
		textHeight = 24dip + messageHeight
		description = Title & ". " & Message
	End If
	Dim h As Int = textHeight + 2 * card.PaddingSize
	card.mBase.SetLayoutAnimated(0, left, Root.Height, w, h)
	card.Base_Resize(w, h)
	card.mBase.Alpha = 0
	MUNative.SetContentDescription(card.mBase, description)
	MUNative.Announce(card.mBase, description)
	Dim entry As Map = CreateMap("card": card, "view": card.mBase, "height": h)
	entries.Add(entry)
	Restack(MUNative.Duration(200))
	AutoDismiss(card.mBase, DurationMs)
End Sub

Private Sub MakeLabel (Parent As B4XView, Value As String, Size As Float, Weight As Int, Color As Int) As B4XView
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Text = Value
	x.Font = MUTheme.Font(Size, Weight)
	x.TextColor = Color
	x.SetTextAlignment("TOP", "LEFT")
	Parent.AddView(x, 0, 0, 10dip, 20dip)
	Return x
End Sub

Private Sub RoleOfTone (Tone As String) As Int
	Select Tone.ToLowerCase
		Case "success"
			Return MUTheme.SUCCESS
		Case "info"
			Return MUTheme.INFO
		Case "warning"
			Return MUTheme.WARNING
		Case "destructive"
			Return MUTheme.DESTRUCTIVE
	End Select
	Return -1
End Sub

'Places the toasts: the newest nearest to the edge, the older ones beyond it.
Private Sub Restack (Duration As Int)
	If mRoot.IsInitialized = False Then Return
	Dim y As Int = mRoot.Height - EDGE
	If mPosition = "top" Then y = EDGE
	For i = entries.Size - 1 To 0 Step -1
		Dim entry As Map = entries.Get(i)
		Dim view As B4XView = entry.Get("view")
		Dim h As Int = entry.Get("height")
		Dim target As Int
		If mPosition = "top" Then
			target = y
			y = y + h + GAP
		Else
			y = y - h
			target = y
			y = y - GAP
		End If
		view.SetLayoutAnimated(Duration, view.Left, target, view.Width, h)
		view.SetAlphaAnimated(Duration, 1)
	Next
End Sub

Private Sub AutoDismiss (View As B4XView, DurationMs As Int)
	Sleep(DurationMs)
	Remove(View)
End Sub

Private Sub Remove (View As B4XView)
	Dim found As Map
	For i = 0 To entries.Size - 1
		Dim entry As Map = entries.Get(i)
		Dim candidate As B4XView = entry.Get("view")
		If candidate = View Then
			found = entry
			entries.RemoveAt(i)
			Exit
		End If
	Next
	If found.IsInitialized = False Then Return
	View.SetAlphaAnimated(MUNative.Duration(150), 0)
	Restack(MUNative.Duration(200))
	Sleep(MUNative.Duration(200) + 60)
	Dim card As MUCard = found.Get("card")
	card.Dispose
	View.RemoveViewFromParent
End Sub

'Closes every toast now.
Public Sub DismissAll
	Do While entries.Size > 0
		Dim entry As Map = entries.Get(0)
		Remove(entry.Get("view"))
	Loop
End Sub

'Edge of the screen where toasts appear: "bottom" (default) or "top".
Public Sub setPosition (Value As String)
	If Value.ToLowerCase = "top" Then mPosition = "top" Else mPosition = "bottom"
End Sub

Public Sub getPosition As String
	Return mPosition
End Sub

'Duration in milliseconds used by Show. Default 3000.
Public Sub setDuration (Value As Int)
	mDuration = Max(500, Value)
End Sub

Public Sub getDuration As Int
	Return mDuration
End Sub

Public Sub Dispose
	DismissAll
End Sub
