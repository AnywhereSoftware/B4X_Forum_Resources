B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Clickable, DisplayName: Clickable, FieldType: Boolean, DefaultValue: False
#Event: ItemClick (Index As Int)

'ModernUI timeline (ReUI look): events in chronological order along a vertical line. Each item has a
'title, an optional time and description, and a marker: a small dot, or an icon inside a tinted circle
'(Tone: neutral, primary, success, info, warning, destructive). Use PreferredHeight to size the view.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private items As List
	Private mClickable As Boolean
	Private mDescription As String = "Timeline"
	Private mDisposed As Boolean
	Private Const MARK_SIZE As Int = 28dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	items.Initialize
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
	If items.IsInitialized = False Then items.Initialize
	mClickable = Props.GetDefault("Clickable", mClickable)
	mBase.Color = xui.Color_Transparent
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

'Adds an event with a small dot as the marker. Time and Description can be empty.
Public Sub AddItem (Title As String, Time As String, Description As String)
	AddItem2(Title, Time, Description, "", "neutral")
End Sub

'Adds an event with an icon (a name from MUIcons, or "" for a dot) and a tone for the marker.
Public Sub AddItem2 (Title As String, Time As String, Description As String, Icon As String, Tone As String)
	Dim m As Map
	m.Initialize
	m.Put("title", Title)
	m.Put("time", Time)
	m.Put("description", Description)
	m.Put("icon", Icon)
	m.Put("tone", NormalizeTone(Tone))
	items.Add(m)
	Rebuild
End Sub

Public Sub ClearItems
	items.Clear
	Rebuild
End Sub

Public Sub getCount As Int
	Return items.Size
End Sub

Private Sub TextWidth As Int
	Return Max(1dip, mBase.Width - MARK_SIZE - 12dip)
End Sub

Private Sub DescriptionHeight (Value As String) As Int
	Dim l As Label
	l.Initialize("")
	Dim x As B4XView = l
	x.Font = MUTheme.Font(13, 400)
	x.Text = Value
	Return MUNative.MeasureHeight(x, TextWidth)
End Sub

Private Sub RowHeight (Index As Int) As Int
	Dim m As Map = items.Get(Index)
	Dim h As Int = 22dip
	If m.Get("time") <> "" Then h = h + 18dip
	If m.Get("description") <> "" Then h = h + DescriptionHeight(m.Get("description")) + 2dip
	h = Max(MARK_SIZE, h)
	If Index < items.Size - 1 Then h = h + 18dip
	Return h
End Sub

'Height in pixels that fits every item at the current width.
Public Sub PreferredHeight As Int
	Dim total As Int = 0
	For i = 0 To items.Size - 1
		total = total + RowHeight(i)
	Next
	Return Max(MARK_SIZE, total)
End Sub

Private Sub ToneColor (Tone As String) As Int
	Select Tone
		Case "primary"
			Return MUTheme.GetColor(MUTheme.PRIMARY)
		Case "success"
			Return MUTheme.GetColor(MUTheme.SUCCESS_TEXT)
		Case "info"
			Return MUTheme.GetColor(MUTheme.INFO_TEXT)
		Case "warning"
			Return MUTheme.GetColor(MUTheme.WARNING_TEXT)
		Case "destructive"
			Return MUTheme.GetColor(MUTheme.DESTRUCTIVE_TEXT)
	End Select
	Return MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
End Sub

Private Sub ToneRole (Tone As String) As Int
	Select Tone
		Case "primary"
			Return MUTheme.PRIMARY
		Case "success"
			Return MUTheme.SUCCESS
		Case "info"
			Return MUTheme.INFO
		Case "warning"
			Return MUTheme.WARNING
		Case "destructive"
			Return MUTheme.DESTRUCTIVE
	End Select
	Return MUTheme.MUTED
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	Dim n As Int = items.Size
	If n = 0 Then Return
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim textLeft As Int = MARK_SIZE + 12dip
	Dim y As Int = 0
	Dim summary As StringBuilder
	summary.Initialize
	For i = 0 To n - 1
		Dim m As Map = items.Get(i)
		Dim tone As String = m.Get("tone")
		Dim rowH As Int = RowHeight(i)
		If i < n - 1 Then
			Dim line As B4XView = xui.CreatePanel("")
			line.Color = MUTheme.GetColor(MUTheme.BORDER)
			mBase.AddView(line, MARK_SIZE / 2 - 1dip, y + MARK_SIZE + 4dip, 2dip, Max(1dip, rowH - MARK_SIZE - 8dip))
			MUNative.SetDecorative(line)
		End If
		Dim marker As B4XView = xui.CreatePanel("")
		mBase.AddView(marker, 0, y, MARK_SIZE, MARK_SIZE)
		MUNative.SetDecorative(marker)
		Dim icon As String = m.Get("icon")
		If icon <> "" Then
			marker.SetColorAndBorder(MUTheme.Tint(ToneRole(tone), MUTheme.BACKGROUND), 1dip, MUTheme.TintBorder(ToneRole(tone), MUTheme.BACKGROUND), MARK_SIZE / 2)
			MUKit.MakeIcon(marker, icon, 14dip, ToneColor(tone), 2, (MARK_SIZE - 14dip) / 2, (MARK_SIZE - 14dip) / 2)
		Else
			marker.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 0, 0, MARK_SIZE / 2)
			Dim dot As B4XView = xui.CreatePanel("")
			marker.AddView(dot, (MARK_SIZE - 10dip) / 2, (MARK_SIZE - 10dip) / 2, 10dip, 10dip)
			Dim dotColor As Int = ToneColor(tone)
			If tone = "neutral" Then dotColor = MUTheme.GetColor(MUTheme.CONTROL)
			dot.SetColorAndBorder(dotColor, 0, 0, 5dip)
		End If
		Dim ty As Int = y + (MARK_SIZE - 22dip) / 2
		Dim title As B4XView = MUKit.MakeLabel(mBase, m.Get("title"), 14, 600, fore, "LEFT", textLeft, ty, TextWidth, 22dip)
		MUNative.SetDecorative(title)
		MUNative.SetSingleLineEllipsis(title)
		Dim cursor As Int = ty + 22dip
		If m.Get("time") <> "" Then
			Dim tl As B4XView = MUKit.MakeLabel(mBase, m.Get("time"), 12, 400, muted, "LEFT", textLeft, cursor - 2dip, TextWidth, 18dip)
			MUNative.SetDecorative(tl)
			cursor = cursor + 16dip
		End If
		If m.Get("description") <> "" Then
			Dim dh As Int = DescriptionHeight(m.Get("description"))
			Dim dl As B4XView = MUKit.MakeLabel(mBase, m.Get("description"), 13, 400, muted, "LEFT", textLeft, cursor, TextWidth, dh)
			dl.SetTextAlignment("TOP", "LEFT")
			MUNative.SetDecorative(dl)
		End If
		Dim t As B4XView = xui.CreatePanel("item")
		t.Color = xui.Color_Transparent
		t.Tag = i
		mBase.AddView(t, 0, y, mBase.Width, Max(MARK_SIZE, rowH - 12dip))
		t.Enabled = mClickable
		If mClickable Then
			MUNative.SetRipple(t, MUTheme.WithAlpha(fore, 0.08), MUTheme.ControlRadius, 0)
		Else
			MUNative.SetClickable(t, False)
		End If
		Dim say As String = m.Get("title")
		If m.Get("time") <> "" Then say = say & ", " & m.Get("time")
		If m.Get("description") <> "" Then say = say & ". " & m.Get("description")
		MUNative.SetContentDescription(t, say)
		y = y + rowH
	Next
	MUNative.SetContentDescription(mBase, mDescription)
End Sub

Private Sub item_Click
	If mDisposed Or mClickable = False Then Return
	Dim t As B4XView = Sender
	Dim index As Int = t.Tag
	MUKit.Raise1(mCallback, mEventName, "_ItemClick", index)
End Sub
#if B4J
Private Sub item_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then item_Click
End Sub
#end if

Public Sub ApplyTheme
	Rebuild
End Sub

Private Sub NormalizeTone (Value As String) As String
	Dim v As String = Value.ToLowerCase
	Select v
		Case "neutral", "primary", "success", "info", "warning", "destructive"
			Return v
	End Select
	Log("MUTimeline: unknown Tone '" & Value & "', using neutral.")
	Return "neutral"
End Sub

Public Sub setClickable (Value As Boolean)
	mClickable = Value
	Rebuild
End Sub

Public Sub getClickable As Boolean
	Return mClickable
End Sub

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
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
