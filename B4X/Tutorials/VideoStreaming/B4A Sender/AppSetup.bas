B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Code Module - AppSetup.bas (B4A)
'Impostazioni scelte dall'utente nel pannello Setup, salvate in un file nella
'cartella interna dell'app (File.DirInternal): restano anche dopo la chiusura.
'
'Come modulo "Code module" (non Class). Nessuna libreria extra: usa solo File e Map.

Sub Process_Globals
	'0 = invio a tessere (solo parti cambiate), 1 = frame intero (JPEG)
	Public Mode As Int = 1
	'Destinazione: IP del PC ricevitore, oppure 255.255.255.255 per il broadcast
	Public TargetIP As String = "255.255.255.255"
	'Risoluzione di preview richiesta alla fotocamera (si usa la piu' vicina supportata)
	Public CamWidth As Int = 320
	Public CamHeight As Int = 240
	'Qualita' JPEG 20-90 e frame al secondo massimi
	Public Quality As Int = 30
	Public MaxFps As Int = 20
	'Solo modalita' tessere:
	Public TileSize As Int = 80      'lato della tessera in pixel (numero pari)
	Public Threshold As Int = 5      'variazione media di grigio (0-255) oltre cui una tessera "e' cambiata"
	Public RefreshEvery As Int = 4   'ogni N frame rimanda anche la tessera piu' "vecchia" (0 = mai)
	'Audio
	Public SendAudio As Boolean = False
	
	Private FileName As String = "setup.txt"
End Sub

Public Sub Load
	If File.Exists(File.DirInternal, FileName) = False Then Return
	Try
		Dim m As Map = File.ReadMap(File.DirInternal, FileName)
		Mode = m.GetDefault("Mode", Mode)
		TargetIP = m.GetDefault("TargetIP", TargetIP)
		CamWidth = m.GetDefault("CamWidth", CamWidth)
		CamHeight = m.GetDefault("CamHeight", CamHeight)
		Quality = m.GetDefault("Quality", Quality)
		MaxFps = m.GetDefault("MaxFps", MaxFps)
		TileSize = m.GetDefault("TileSize", TileSize)
		Threshold = m.GetDefault("Threshold", Threshold)
		RefreshEvery = m.GetDefault("RefreshEvery", RefreshEvery)
		Dim a As Int = m.GetDefault("SendAudio", 1)
		SendAudio = (a = 1)
	Catch
		Log("Setup non leggibile, uso i valori predefiniti: " & LastException)
	End Try
	Sanitize
End Sub

Public Sub Save
	Sanitize
	Dim m As Map
	m.Initialize
	m.Put("Mode", Mode)
	m.Put("TargetIP", TargetIP)
	m.Put("CamWidth", CamWidth)
	m.Put("CamHeight", CamHeight)
	m.Put("Quality", Quality)
	m.Put("MaxFps", MaxFps)
	m.Put("TileSize", TileSize)
	m.Put("Threshold", Threshold)
	m.Put("RefreshEvery", RefreshEvery)
	If SendAudio Then m.Put("SendAudio", 1) Else m.Put("SendAudio", 0)
	File.WriteMap(File.DirInternal, FileName, m)
End Sub

'Tiene i valori in intervalli sensati (anche se il file e' stato modificato a mano).
Private Sub Sanitize
	If Mode < 0 Or Mode > 1 Then Mode = 0
	TargetIP = TargetIP.Trim
	If TargetIP.Length = 0 Then TargetIP = "255.255.255.255"
	Quality = Max(20, Min(90, Quality))
	MaxFps = Max(1, Min(30, MaxFps))
	TileSize = Max(16, Min(160, TileSize))
	TileSize = TileSize - (TileSize Mod 2)      'deve essere pari (JPEG da NV21)
	Threshold = Max(1, Min(40, Threshold))
	RefreshEvery = Max(0, Min(60, RefreshEvery))
	If CamWidth < 32 Or CamHeight < 32 Then
		CamWidth = 320
		CamHeight = 240
	End If
End Sub