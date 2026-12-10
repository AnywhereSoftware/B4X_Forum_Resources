B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Service
Version=13.1
@EndOfDesignText@
#Region  Service Attributes
	#StartAtBoot: False
	#ExcludeFromLibrary: True
#End Region

'Toute la partie Android Auto vit ici : le Starter tourne même quand
'l'appli est lancée directement par la voiture, sans passer par Main.

Sub Process_Globals
	Public Car As CarApp
	Private Session As CarSession
	Private MainScreen, LiveScreen, SettingsScreen, AboutScreen As CarScreen
	Private tmrLive As Timer
	'Données simulées
	Private Speed As Int
	Private EngineTemp As Double = 82
	Private Battery As Double = 13.8
	Private HeatedGrips As Boolean
	Private AlarmOn As Boolean = True
End Sub

Sub Service_Create
	Car.Initialize("Car")
	tmrLive.Initialize("tmrLive", 2000)
End Sub

Sub Service_Start (StartingIntent As Intent)
	Service.StopAutomaticForeground
End Sub

Sub Service_TaskRemoved
End Sub

Sub Application_Error (Error As Exception, StackTrace As String) As Boolean
	Return True
End Sub

Sub Service_Destroy
End Sub

'==================== ANDROID AUTO ====================

'Levé à chaque connexion à la voiture : on retourne l'écran racine.
Sub Car_CreateScreen (NewSession As CarSession) As Object
	Session = NewSession
	MainScreen.Initialize(Session, "MainScreen")
	Return MainScreen
End Sub

'Levé quand le téléphone se déconnecte de la voiture : on arrête tout.
Sub Car_SessionEnded (OldSession As CarSession)
	tmrLive.Enabled = False
	Log("Android Auto : session terminée")
End Sub

'---------- Écran principal (liste) ----------
Sub MainScreen_GetTemplate As Object
	Dim t As CarListTemplate
	t.Initialize("MainList", "FIVEACES")
	t.AddRow("Données en direct", "Vitesse, moteur, batterie", "live")
	t.AddRow("Réglages", "Poignées chauffantes, alarme", "settings")
	t.AddRow("À propos", "", "about")
	Return t.Build
End Sub

Sub MainList_ItemClick (Tag As Object)
	Select Tag
		Case "live"
			LiveScreen.Initialize(Session, "LiveScreen")
			Session.Push(LiveScreen)
		Case "settings"
			SettingsScreen.Initialize(Session, "SettingsScreen")
			Session.Push(SettingsScreen)
		Case "about"
			AboutScreen.Initialize(Session, "AboutScreen")
			Session.Push(AboutScreen)
	End Select
End Sub

'---------- Données en direct (panneau rafraîchi) ----------
Sub LiveScreen_GetTemplate As Object
	Dim p As CarPaneTemplate
	p.Initialize("LivePane", "Données en direct")
	p.ShowBackButton = True
	p.AddRow("Vitesse", Speed & " km/h")
	p.AddRow("Température moteur", NumberFormat(EngineTemp, 1, 1) & " °C")
	p.AddRow("Batterie", NumberFormat(Battery, 1, 2) & " V")
	p.AddAction("Remise à zéro", "reset")
	Return p.Build
End Sub

Sub LiveScreen_Resume
	tmrLive.Enabled = True
End Sub

Sub LiveScreen_Pause
	tmrLive.Enabled = False
End Sub

Sub tmrLive_Tick
	'Remplacez cette simulation par vos vraies données (BLE, OBD2, NMEA...)
	Speed = Rnd(0, 130)
	EngineTemp = 80 + Rnd(0, 150) / 10
	Battery = 12.5 + Rnd(0, 20) / 10
	LiveScreen.Invalidate
End Sub

Sub LivePane_ActionClick (Tag As Object)
	If Tag = "reset" Then
		Speed = 0
		LiveScreen.Invalidate
		Session.ShowToast("Valeurs remises à zéro", False)
	End If
End Sub

'---------- Réglages (interrupteurs) ----------
Sub SettingsScreen_GetTemplate As Object
	Dim t As CarListTemplate
	t.Initialize("SettingsList", "Réglages")
	t.ShowBackButton = True
	t.AddSection("Confort")
	t.AddToggleRow("Poignées chauffantes", "", HeatedGrips, "grips")
	t.AddSection("Sécurité")
	t.AddToggleRow("Alarme", "Activée au contact coupé", AlarmOn, "alarm")
	t.AddInfoRow("Batterie", NumberFormat(Battery, 1, 2) & " V")
	Return t.Build
End Sub

Sub SettingsList_ToggleChanged (Tag As Object, Checked As Boolean)
	Select Tag
		Case "grips"
			HeatedGrips = Checked
		Case "alarm"
			AlarmOn = Checked
	End Select
	Log("Réglage " & Tag & " = " & Checked)
	SettingsScreen.Invalidate
End Sub

'---------- À propos (message) ----------
Sub AboutScreen_GetTemplate As Object
	Dim m As CarMessageTemplate
	Dim mode As String = "jour"
	If Session.IsDarkMode Then mode = "nuit"
	m.Initialize("AboutMsg", "À propos", "Démo B4ACarApp - Android Auto piloté 100 % en B4A." & CRLF & _
		"Mode " & mode & " - Car API niveau " & Session.CarApiLevel)
	m.ShowBackButton = True
	m.AddAction("Accueil", "home")
	Return m.Build
End Sub

Sub AboutMsg_ActionClick (Tag As Object)
	If Tag = "home" Then Session.PopToRoot
End Sub
