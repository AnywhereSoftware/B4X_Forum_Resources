B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Class - SetupPanel.bas (B4A)
'Pannello "Setup" a tutto schermo costruito interamente in codice (nessun layout .bal).
'Legge/scrive le impostazioni in AppSetup.bas.
'
'Uso (vedi Main_B4A.bas):
'   Dim sp As SetupPanel
'   sp.Initialize(pnlParent, Me, "setup")    'crea il pannello (nascosto) dentro pnlParent
'   sp.Show                                  'lo mostra
'   Sub setup_Applied                        'chiamata quando l'utente preme "Applica"

Sub Class_Globals
	Private mCallback As Object
	Private mEvent As String
	Private pnl As Panel
	Private sv As ScrollView
	
	Private spnMode As Spinner
	Private edtIP As EditText
	Private spnRes As Spinner
	Private spnTile As Spinner
	Private sbFps As SeekBar
	Private sbQuality As SeekBar
	Private sbThr As SeekBar
	Private sbRefresh As SeekBar
	Private lblFps As Label
	Private lblQuality As Label
	Private lblThr As Label
	Private lblRefresh As Label
	Private chkAudio As CheckBox
	Private btnOk As Button
	Private btnCancel As Button
	
	Private resW() As Int = Array As Int(176, 320, 352, 640)
	Private resH() As Int = Array As Int(144, 240, 288, 480)
	Private tileSizes() As Int = Array As Int(32, 48, 64, 80, 96, 128)
	Private rowY As Int
	Private pw As Int      'larghezza del contenitore
	Private ph As Int      'altezza del contenitore
End Sub

'Parent: il Panel dentro cui mettere il Setup (es. il pannello radice della Activity).
Public Sub Initialize(Parent As Panel, Callback As Object, EventName As String)
	mCallback = Callback
	mEvent = EventName
	pw = Parent.Width
	ph = Parent.Height
	
	pnl.Initialize("pnl")
	pnl.Color = Colors.RGB(245, 245, 245)
	pnl.Visible = False
	Parent.AddView(pnl, 0, 0, pw, ph)
	
	sv.Initialize(900dip)
	pnl.AddView(sv, 0, 0, pw, ph - 56dip)
	
	rowY = 10dip
	
	AddLabel("Modalita' video")
	spnMode.Initialize("")
	spnMode.AddAll(Array As String("Tessere (invia solo le parti che cambiano)", "Frame intero (JPEG)"))
	AddControl(spnMode, 44dip)
	
	AddLabel("Destinazione (IP del PC, oppure 255.255.255.255 = broadcast)")
	edtIP.Initialize("")
	edtIP.SingleLine = True
	edtIP.TextColor = Colors.Black
	edtIP.Color = Colors.White
	AddControl(edtIP, 44dip)
	
	AddLabel("Risoluzione fotocamera")
	spnRes.Initialize("")
	For i = 0 To resW.Length - 1
		spnRes.Add(resW(i) & " x " & resH(i))
	Next
	AddControl(spnRes, 44dip)
	
	lblFps = AddLabel("")
	sbFps.Initialize("sbFps")
	sbFps.Max = 29                'valore reale = progresso + 1  (1..30)
	AddControl(sbFps, 36dip)
	
	lblQuality = AddLabel("")
	sbQuality.Initialize("sbQuality")
	sbQuality.Max = 70            'valore reale = progresso + 20 (20..90)
	AddControl(sbQuality, 36dip)
	
	AddLabel("Dimensione tessera (px) - solo modalita' tessere")
	spnTile.Initialize("")
	For i = 0 To tileSizes.Length - 1
		spnTile.Add(tileSizes(i) & " x " & tileSizes(i))
	Next
	AddControl(spnTile, 44dip)
	
	lblThr = AddLabel("")
	sbThr.Initialize("sbThr")
	sbThr.Max = 39                'valore reale = progresso + 1 (1..40)
	AddControl(sbThr, 36dip)
	
	lblRefresh = AddLabel("")
	sbRefresh.Initialize("sbRefresh")
	sbRefresh.Max = 30            'valore reale = progresso (0..30)
	AddControl(sbRefresh, 36dip)
	
	chkAudio.Initialize("")
	chkAudio.Text = "Invia audio"
	chkAudio.TextColor = Colors.Black
	AddControl(chkAudio, 44dip)
	
	sv.Panel.Height = rowY + 10dip
	
	btnOk.Initialize("btnOk")
	btnOk.Text = "Applica"
	pnl.AddView(btnOk, 10dip, ph - 52dip, pw / 2 - 15dip, 48dip)
	btnCancel.Initialize("btnCancel")
	btnCancel.Text = "Annulla"
	pnl.AddView(btnCancel, pw / 2 + 5dip, ph - 52dip, pw / 2 - 15dip, 48dip)
	
	StyleSpinner(spnMode)
	StyleSpinner(spnRes)
	StyleSpinner(spnTile)
End Sub

Private Sub StyleSpinner(s As Spinner)
	s.TextColor = Colors.Black
	s.Color = Colors.LightGray
End Sub

'--- aiuti per costruire le righe ---
Private Sub AddLabel(Caption As String) As Label
	Dim l As Label
	l.Initialize("")
	l.Text = Caption
	l.TextSize = 14
	l.TextColor = Colors.Black
	sv.Panel.AddView(l, 10dip, rowY, pw - 20dip, 34dip)
	rowY = rowY + 36dip
	Return l
End Sub

Private Sub AddControl(v As View, Height As Int)
	sv.Panel.AddView(v, 10dip, rowY, pw - 20dip, Height)
	rowY = rowY + Height + 14dip
End Sub

'--- etichette dei cursori ---
Sub sbFps_ValueChanged (Value As Int, UserChanged As Boolean)
	lblFps.Text = "Frame al secondo massimi: " & (Value + 1)
End Sub

Sub sbQuality_ValueChanged (Value As Int, UserChanged As Boolean)
	lblQuality.Text = "Qualita' JPEG: " & (Value + 20) & "   (piu' alta = piu' nitida e piu' pesante)"
End Sub

Sub sbThr_ValueChanged (Value As Int, UserChanged As Boolean)
	lblThr.Text = "Sensibilita' ai cambiamenti: soglia " & (Value + 1) & "   (piu' bassa = invia piu' tessere)"
End Sub

Sub sbRefresh_ValueChanged (Value As Int, UserChanged As Boolean)
	If Value = 0 Then
		lblRefresh.Text = "Ripristino tessere: mai (rischio immagine rovinata se si perdono pacchetti)"
	Else
		lblRefresh.Text = "Ripristino: ogni " & Value & " frame rimanda la tessera piu' vecchia"
	End If
End Sub

'--- mostra / nascondi ---
Public Sub Show
	'carica i valori correnti nei controlli
	spnMode.SelectedIndex = AppSetup.Mode
	edtIP.Text = AppSetup.TargetIP
	
	Dim r As Int = 1
	For i = 0 To resW.Length - 1
		If resW(i) = AppSetup.CamWidth And resH(i) = AppSetup.CamHeight Then r = i
	Next
	spnRes.SelectedIndex = r
	
	Dim t As Int = 3
	For i = 0 To tileSizes.Length - 1
		If tileSizes(i) = AppSetup.TileSize Then t = i
	Next
	spnTile.SelectedIndex = t
	
	sbFps.Value = AppSetup.MaxFps - 1
	sbFps_ValueChanged(sbFps.Value, False)
	sbQuality.Value = AppSetup.Quality - 20
	sbQuality_ValueChanged(sbQuality.Value, False)
	sbThr.Value = AppSetup.Threshold - 1
	sbThr_ValueChanged(sbThr.Value, False)
	sbRefresh.Value = AppSetup.RefreshEvery
	sbRefresh_ValueChanged(sbRefresh.Value, False)
	chkAudio.Checked = AppSetup.SendAudio
	
	pnl.Visible = True
	pnl.BringToFront
End Sub

Public Sub Hide
	pnl.Visible = False
End Sub

Public Sub IsVisible As Boolean
	Return pnl.Visible
End Sub

Sub btnOk_Click
	AppSetup.Mode = spnMode.SelectedIndex
	AppSetup.TargetIP = edtIP.Text.Trim
	AppSetup.CamWidth = resW(spnRes.SelectedIndex)
	AppSetup.CamHeight = resH(spnRes.SelectedIndex)
	AppSetup.MaxFps = sbFps.Value + 1
	AppSetup.Quality = sbQuality.Value + 20
	AppSetup.TileSize = tileSizes(spnTile.SelectedIndex)
	AppSetup.Threshold = sbThr.Value + 1
	AppSetup.RefreshEvery = sbRefresh.Value
	AppSetup.SendAudio = chkAudio.Checked
	AppSetup.Save
	Hide
	If SubExists(mCallback, mEvent & "_Applied") Then CallSub(mCallback, mEvent & "_Applied")
End Sub

Sub btnCancel_Click
	Hide
End Sub

'impedisce che i tocchi attraversino il pannello e arrivino alla camera sotto
Sub pnl_Touch (Action As Int, X As Float, Y As Float)
End Sub