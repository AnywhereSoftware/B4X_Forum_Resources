### [BANano] Theme daisyUI by FabioRome
### 11/15/2026
[B4X Forum - B4J - Libraries](https://www.b4x.com/android/forum/threads/172570/)

This module lets you apply DaisyUI themes (<https://daisyui.com>) to BANanoSkeleton without modifying any code you’ve already written. The module changes ONLY the colors.  
  
  

```B4X
Sub Process_Globals  
    Private DaisyColors As daisyColorBridge  
End Sub  
  
Sub AppStart(Form1 As Form, Args() As String)  
     
    ' With this little snippet, the new B4J 9.30 logs with jump are activated  
    #if Debug  
        ' MUST be literally this line if you want to use the B4J Logs jump to code feature!  
        Log("BANanoLOGS")  
    #End if  
…  
  
'==========================================================================================  
' Daisy 5 + Tailwind CSS 4  
' https://daisyui.com/components/  
'——————————————————————————————  
    'Versione CSS adottato dalla libreria BANanoSweetAlert 1.00 adottata in questa PWA  
    BANano.Header.AddCSSFile("https://cdn.jsdelivr.net/npm/sweetalert2@7.33.1/dist/sweetalert2.min.css")  
    BANano.Header.AddCSSFile("https://cdn.jsdelivr.net/npm/daisyui@5/daisyui.css")  
    BANano.Header.AddCSSFile("https://cdn.jsdelivr.net/npm/daisyui@5/themes.css")  
    BANano.Header.AddJavascriptFile("https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4")  
'==========================================================================================  
  
…  
  
End Sub  
  
Private Sub BANano_Ready()  
…  
  
    ' 1. Inizializza i due moduli  
    DaisyColors.Initialize  
  
    ' 2. Carica il tema DaisyUI salvato (o imposta un default)  
    ' Questo inietta il CSS dei colori (Color Bridge)  
    DaisyColors.LoadSavedTheme  
     
    InizializzaComboTemi  
…  
End Sub  
  
private Sub InizializzaComboTemi  
  
    SKCambiaTema.AddOption("abyss","Abyss")  
    SKCambiaTema.AddOption("acid","Acid")  
    SKCambiaTema.AddOption("aqua","Aqua")  
    SKCambiaTema.AddOption("autumn","Autumn")  
    SKCambiaTema.AddOption("alack","Black")  
    SKCambiaTema.AddOption("bumblebee","Bumblebee")  
    SKCambiaTema.AddOption("business","Business")  
    SKCambiaTema.AddOption("caramellatte","Caramellatte")  
    SKCambiaTema.AddOption("cmyk","CMYK")  
    SKCambiaTema.AddOption("coffee","Coffee")  
    SKCambiaTema.AddOption("corporate","Corporate")  
    SKCambiaTema.AddOption("cupcake","Cupcake")  
    SKCambiaTema.AddOption("cyberpunk","Cyberpunk")  
    SKCambiaTema.AddOption("dark","Dark")  
    SKCambiaTema.AddOption("dim","Dim")  
    SKCambiaTema.AddOption("dracula","Dracula")  
    SKCambiaTema.AddOption("emerald","Emerald")  
    SKCambiaTema.AddOption("fantasy","Fantasy")  
    SKCambiaTema.AddOption("forest","Forest")  
    SKCambiaTema.AddOption("garden","Garden")  
    SKCambiaTema.AddOption("halloween","Halloween")  
    SKCambiaTema.AddOption("lemonade","Lemonade")  
    SKCambiaTema.AddOption("light","Light")  
    SKCambiaTema.AddOption("lofi","Lofi")  
    SKCambiaTema.AddOption("luxury","Luxury")  
    SKCambiaTema.AddOption("night","Night")  
    SKCambiaTema.AddOption("nord","Nord")  
    SKCambiaTema.AddOption("pastel","Pastel")  
    SKCambiaTema.AddOption("retro","Retro")  
    SKCambiaTema.AddOption("silk","Silk")  
    SKCambiaTema.AddOption("sunset","Sunset")  
    SKCambiaTema.AddOption("synthwave","Synthwave")  
    SKCambiaTema.AddOption("valentine","Valentine")  
    SKCambiaTema.AddOption("winter","Winter")  
    SKCambiaTema.AddOption("wireframe","Wireframe")  
     
    Dim ThemeName As String = BANano.GetLocalStorage2(DaisyColors.THEME_KEY)  
    If ThemeName = "" Then ThemeName = "light"  
     
    Wait For (AttendiComboTemi(ThemeName)) Complete (Result As Boolean)  
  
End Sub  
  
Private Sub AttendiComboTemi(ThemeName As String) As ResumableSub  
  
    Dim Tentativo As Int = 0  
  
    Do While Tentativo < 20  
        Sleep(100)  
        Tentativo = Tentativo + 1  
  
        If SKCambiaTema.Element.GetAttr("id") <> Null Then  
            SKCambiaTema.Element.SetValue(ThemeName)  
            Return True  
        End If  
    Loop  
  
    SKCambiaTema.Element.SetValue(ThemeName)  
    Return False  
  
End Sub  
Private Sub SKCambiaTema_Change (event As BANanoEvent)  
    Dim appTemaSelezionato As String = SKCambiaTema.Value  
    DaisyColors.SetDaisyTheme(appTemaSelezionato)  
End Sub
```