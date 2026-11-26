B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Activity
Version=14.2
@EndOfDesignText@
#Region  Activity Attributes 
	#FullScreen: true
	#IncludeTitle: false
#End Region

Sub Process_Globals
	Private xui As XUI
End Sub

Sub Globals
	Private ime As IME
	Private root As B4XView
	Private onboarding As OnBoardingPage
End Sub

Sub Activity_Create(FirstTime As Boolean)
	ime.Initialize("ime")
	root = xui.CreatePanel("")
	Dim Content As Rect = ime.GetContentRect
	Activity.AddView(root, Content.Left, Content.Top, Content.Width, Content.Height)
	ime.UpdatePercentageReference(root.Width, root.Height)

	ApplyBackgroundAndContrast
	ConfigureOnboarding
End Sub

Private Sub ApplyBackgroundAndContrast
	Dim Colors1 As List
	Colors1.Initialize

	Select Main.SelectedStyle
		Case 1, 3, 7, 9
			' Dark backgrounds inspired by Bingo Bongo; light text stays readable.
			Colors1.Add(0xFF38205E)
			Colors1.Add(0xFF22213F)
			Colors1.Add(0xFF102A3B)
			root.Color = 0xFF22213F
		Case 2, 4, 5, 6, 8
			' Soft, high-contrast light backgrounds inspired by MyTherapy.
			Colors1.Add(0xFFE0E7FF)
			Colors1.Add(0xFFE9D5FF)
			Colors1.Add(0xFFCFFAFE)
			root.Color = 0xFFE8ECF8
	End Select

	' The onboarding view is attached to Activity, so its background must carry the
	' same palette behind transparent status/navigation bars and exposed areas.
	Dim gradient As UIGradientMarket
	gradient.Initialize
	gradient.SetGradient(Activity, "TL_BR", Colors1)
End Sub

Private Sub ConfigureOnboarding
	onboarding.Initialize(Me, "onboarding")
	onboarding.ActiveStyle = Main.SelectedStyle
	onboarding.TextNext = "Continue"
	onboarding.TextGetStarted = "Start Exploring"
	onboarding.TextBack = "Back"
	onboarding.TextSkip = "Skip"

	onboarding.SetColors(0xFF17243A, 0xFFEC4899, 0xFF94A3B8, 0xFF6D28D9, 0xFF4F46E5)
	onboarding.ColorButtonBg = 0xFF6D28D9
	onboarding.ColorButtonText = 0xFFFFFFFF
	onboarding.ColorActiveDot = 0xFFF472B6
	onboarding.ColorInactiveDot = 0x8094A3B8
	onboarding.ColorBlobBg = 0xFFE0E7FF

	If Main.SelectedStyle = 1 Or Main.SelectedStyle = 7 Or Main.SelectedStyle = 9 Or _
		(Main.SelectedStyle = 3 And Main.SelectedGlass = "dark") Then
		onboarding.ColorTitle = 0xFFFFFFFF
		onboarding.ColorDescription = 0xFFE2E8F0
		onboarding.ColorSkipText = 0xFFE2E8F0
		onboarding.ColorBackText = 0xFFE2E8F0
	Else
		onboarding.ColorTitle = 0xFF17243A
		onboarding.ColorDescription = 0xFF475569
		onboarding.ColorSkipText = 0xFF475569
		onboarding.ColorBackText = 0xFF475569
	End If

	If Main.SelectedStyle = 3 Then onboarding.GlassEffect = Main.SelectedGlass
	If Main.SelectedStyle = 6 Then
		onboarding.SetWaveColors(Array As Int(0xFF14B8A6, 0xFF8B5CF6, 0xFFFF7A59))
	End If

	' Three English sample pages with illustrations from the MyTherapy reference project.
	onboarding.AddPage(File.DirAssets, "medicine-amico.png", _
		"Medication, organized", _
		"Keep your treatment and medication inventory in one clear place.")
	onboarding.AddPage(File.DirAssets, "medical prescription-amico.png", _
		"Your health at a glance", _
		"Review prescriptions and keep the health details that matter close.")
	onboarding.AddPage(File.DirAssets, "online doctor-amico.png", _
		"Care that stays on schedule", _
		"Remember appointments and keep moving through your care plan.")

	onboarding.show(Activity)
End Sub

Private Sub onboarding_PageChanged(PageIndex As Int)
	Log("Page " & (PageIndex + 1) & " of " & onboarding.GetPageCount)
End Sub

Private Sub onboarding_NextClick(PageIndex As Int)
	Log("Next tapped from page " & (PageIndex + 1))
End Sub

Private Sub onboarding_PrevClick(PageIndex As Int)
	Log("Back tapped to page " & (PageIndex + 1))
End Sub

Private Sub onboarding_Finished
	ReturnToGallery
End Sub

Private Sub onboarding_SkipClick
	ReturnToGallery
End Sub

Private Sub ReturnToGallery
	onboarding.Close
	Activity.Finish
End Sub

Sub Activity_KeyPress (KeyCode As Int) As Boolean
	If KeyCode = KeyCodes.KEYCODE_BACK Then
		ReturnToGallery
		Return True
	End If
	Return False
End Sub

Sub Activity_Resume
End Sub

Sub Activity_Pause (UserClosed As Boolean)
End Sub
