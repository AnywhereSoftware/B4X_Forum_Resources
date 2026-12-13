### UNITY ADS class by Almora
### 12/09/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172783/)

Hi…  
  
A simple and easy-to-use solution for integrating **Unity Ads Android SDK 4.22.0 (2026)** into B4A projects.  
  
It supports all three major ad formats  
  

- **Banner Ads**
- **Interstitial Ads**
- **Rewarded Ads**

**No additional custom B4A library is required!**  
  
The implementation uses B4A's built-in **JavaObject** feature to communicate directly with the Unity Ads SDK. A small inline Java bridge is used to handle the SDK initialization callback reliably.  
  
[HEADING=2]Why JavaObject?[/HEADING]  
One of the biggest advantages of this approach is SDK compatibility and easier maintenance.  
  
When Unity releases a new SDK version, you don't have to wait for a custom B4A library to be updated. You can update the required AAR files and make the necessary changes directly in your B4A project.  
  
This approach makes it easier to maintain and update Unity Ads integrations while keeping the implementation inside your B4A project.  
  
[HEADING=2]Supported Features[/HEADING]  

- Unity Ads SDK initialization
- Banner ad loading and display
- Interstitial ad loading and display
- Rewarded ad loading and display
- Initialization and ad event callbacks
- Test mode support
- Consent configuration

**Important:** Don't forget to download and include the Unity Ads AAR file and all required dependencies. You also need a valid Unity Game ID and the correct Ad Unit IDs from the Unity Monetization Dashboard.  
  
  
> #MultiDex: True  
> #AdditionalJar: unity-ads-4.22.0.aar  
>    
> #AdditionalJar: androidx.datastore:datastore-core-android  
> #AdditionalJar: androidx.asynclayoutinflater:asynclayoutinflater  
> #AdditionalJar: androidx.collection:collection  
> #AdditionalJar: androidx.concurrent:concurrent-futures  
> #AdditionalJar: androidx.coordinatorlayout:coordinatorlayout  
> #AdditionalJar: androidx.cursoradapter:cursoradapter  
> #AdditionalJar: androidx.documentfile:documentfile  
> #AdditionalJar: androidx.fragment:fragment  
> #AdditionalJar: androidx.interpolator:interpolator  
> #AdditionalJar: androidx.legacy:legacy-support-core-ui  
> #AdditionalJar: androidx.legacy:legacy-support-core-utils  
> #AdditionalJar: androidx.lifecycle:lifecycle-common  
> #AdditionalJar: androidx.lifecycle:lifecycle-livedata  
> #AdditionalJar: androidx.lifecycle:lifecycle-livedata-core  
> #AdditionalJar: androidx.lifecycle:lifecycle-process  
> #AdditionalJar: androidx.lifecycle:lifecycle-runtime  
> #AdditionalJar: androidx.lifecycle:lifecycle-runtime-ktx  
> #AdditionalJar: androidx.lifecycle:lifecycle-service  
> #AdditionalJar: androidx.lifecycle:lifecycle-viewmodel  
> #AdditionalJar: androidx.lifecycle:lifecycle-viewmodel-ktx  
> #AdditionalJar: androidx.lifecycle:lifecycle-viewmodel-savedstate  
> #AdditionalJar: androidx.localbroadcastmanager:localbroadcastmanager  
> #AdditionalJar: androidx.print:print  
> #AdditionalJar: androidx.profileinstaller:profileinstaller  
> #AdditionalJar: androidx.sqlite:sqlite  
> #AdditionalJar: androidx.sqlite:sqlite-framework  
> #AdditionalJar: androidx.startup:startup-runtime  
> #AdditionalJar: androidx.tracing:tracing  
> #AdditionalJar: androidx.work:work-runtime  
> #AdditionalJar: androidx.work:work-runtime-ktx  
> #AdditionalJar: androidx.webkit:webkit  
> #AdditionalJar: com.google.android.gms:play-services-cronet  
> #AdditionalJar: com.google.android.gms:play-services-base  
> #AdditionalJar: com.google.android.gms:play-services-basement  
> #AdditionalJar: com.google.android.gms:play-services-tasks  
> #AdditionalJar: protobuf-javalite-3.21.12  
> #AdditionalJar: protobuf-kotlin-lite-3.21.12.jar  
> #AdditionalJar: org.chromium.net:cronet-api  
> #AdditionalJar: room-common-2.2.5  
> #AdditionalJar: room-runtime-2.2.5.aar

  
  

```B4X
Sub Globals  
    Private Panel1 As Panel  
    Private unity As unityadshelper  
End Sub  
  
Sub Activity_Create(FirstTime As Boolean)  
  
    Activity.LoadLayout("layout")  
  
    Log("UNITY TEST RUN")  
  
    ' Unity CLASS  
    unity.Initialize(Me, "unity")  
  
    ' Test  
    unity.SetConsent(True)  
  
    ' Unity SDK RUN  
    unity.InitSdk("GAME_ID", True, _  
        "BP_Interstitial_Android", _  
        "BANNERXX", _  
        "BP_Banner_Android")  
  
End Sub  
  
'================================  
' UNITY SDK OK  
'================================  
Sub unity_Initialized  
  
    Log("UNITY SDK READY")  
  
    ' Banner  
    unity.ShowBanner(Panel1)  
  
End Sub  
  
'================================  
' ADS OK  
'================================  
Sub unity_AdLoaded(PlacementId As String)  
  
    Log("AD LOADED: " & PlacementId)  
  
End Sub  
  
'================================  
' ADS ERROR  
'================================  
Sub unity_AdFailed(PlacementId As String)  
  
    Log("ADS ERROR: " & PlacementId)  
  
End Sub  
  
'================================  
' ADS CLOSED  
'================================  
Sub unity_AdClosed(PlacementId As String)  
  
    Log("ADS CLOSED: " & PlacementId)  
  
End Sub  
  
'================================  
' REWARD  
'================================  
Sub unity_Rewarded(PlacementId As String)  
  
    Log("AWARD WON: " & PlacementId)  
  
End Sub  
  
'================================  
' INTERSTITIAL  
'================================  
Sub Button1_Click  
  
    If unity.IsInitialized = False Then  
        Log("UNITY IS NOT READY YET")  
        Return  
    End If  
  
    If unity.InterstitialReady Then  
        unity.ShowInterstitial  
    Else  
        Log("INTERSTITIAL IS NOT READY YET")  
        unity.LoadInterstitial  
    End If  
  
End Sub  
  
'================================  
' ACTIVITY PAUSE  
'================================  
Sub Activity_Pause (UserClosed As Boolean)  
  
    If UserClosed Then  
        unity.HideBanner  
    End If  
  
End Sub
```

  
  
  

```B4X
Sub Class_Globals  
    Private mModule As Object  
    Private mEvent As String  
    Private ctx As JavaObject  
    Private ua As JavaObject  
    Private bannerView As JavaObject  
    Private mHolder As Panel  
    Private mInterId As String  
    Private mRewardedId As String  
    Private mBannerId As String  
    Private mInitialized As Boolean  
    Private mInterReady As Boolean  
    Private mRewardedReady As Boolean  
     
    Private initBridge As JavaObject  
End Sub  
  
'EventName ornegi "unity" -> unity_Initialized, unity_AdLoaded(PlacementId),  
'unity_AdFailed(PlacementId), unity_AdClosed(PlacementId), unity_Rewarded(PlacementId)  
Public Sub Initialize(Module As Object, EventName As String)  
    mModule = Module  
    mEvent = EventName  
    ctx.InitializeContext  
    ua.InitializeStatic("com.unity3d.ads.UnityAds")  
End Sub  
  
   
Public Sub SetConsent(Consent As Boolean)  
    ua.RunMethod("setUserConsent", Array(Consent))  
End Sub  
  
  
  
Public Sub InitSdk(GameId As String, TestMode As Boolean, InterId As String, RewardedId As String, BannerId As String)  
  
    mInterId = InterId  
    mRewardedId = RewardedId  
    mBannerId = BannerId  
  
    Try  
        Log("UNITY ADS")  
  
        Dim builder As JavaObject  
        builder.InitializeNewInstance( _  
            "com.unity3d.ads.InitializationConfiguration$Builder", _  
            Array(GameId))  
  
        builder.RunMethod("withContext", Array(ctx))  
        builder.RunMethod("withTestMode", Array(TestMode))  
  
        Dim config As JavaObject  
        config = builder.RunMethod("build", Null)  
  
        Log("UNITY CONFIG OK")  
  
        initBridge.InitializeNewInstance( _  
            GetType(Me) & "$UnityInitBridge", Array(Me))  
  
        Log("UNITY JAVA BRIDGE OK")  
  
        ua.RunMethod("initialize", Array(config, initBridge))  
  
        Log("UNITY INITIALIZE OK")  
  
    Catch  
        Log("UNITY INIT ERROR: " & LastException)  
    End Try  
  
End Sub  
  
  
Private Sub InitOld_Event(MethodName As String, Args() As Object) As Object  
  
    Log("UNITY OLD CALLBACK: " & MethodName)  
  
    Select MethodName  
  
        Case "onInitializationComplete"  
  
            mInitialized = True  
            Log("UNITY SDK OK")  
  
            LoadInterstitial  
            LoadRewarded  
  
            If SubExists(mModule, mEvent & "_Initialized") Then  
                CallSub(mModule, mEvent & "_Initialized")  
            End If  
  
        Case "onInitializationFailed"  
  
            Log("UNITY INIT FAILED")  
  
            If Args.Length > 0 Then  
                Log("ERROR 1: " & Args(0))  
            End If  
  
            If Args.Length > 1 Then  
                Log("ERROR 2: " & Args(1))  
            End If  
  
    End Select  
  
    Return Null  
  
End Sub  
  
Private Sub InitL_Event(MethodName As String, Args() As Object) As Object  
  
    Log("UNITY CALLBACK: " & MethodName)  
  
    If MethodName = "onInitializationComplete" Then  
  
        mInitialized = True  
        Log("UNITY OK")  
  
        LoadInterstitial  
        LoadRewarded  
  
        If SubExists(mModule, mEvent & "_Initialized") Then  
            CallSub(mModule, mEvent & "_Initialized")  
        End If  
  
    Else If MethodName = "onInitializationFailed" Then  
  
        Log("UNITY INIT FAILED")  
  
        If Args.Length > 0 Then Log("ERROR 11: " & Args(0))  
        If Args.Length > 1 Then Log("ERROR 22: " & Args(1))  
  
    End If  
  
    Return Null  
  
End Sub  
  
  
  
  
Public Sub IsInitialized As Boolean  
    Return mInitialized  
End Sub  
  
Public Sub InterstitialReady As Boolean  
    Return mInterReady  
End Sub  
  
Public Sub RewardedReady As Boolean  
    Return mRewardedReady  
End Sub  
  
'———- INTERSTITIAL ———-  
Public Sub LoadInterstitial  
    If mInitialized = False Then Return  
    LoadPlacement(mInterId)  
End Sub  
  
Public Sub ShowInterstitial  
    If mInterReady = False Then  
        LoadInterstitial  
        Return  
    End If  
    mInterReady = False  
    ShowPlacement(mInterId)  
End Sub  
  
'———- REWARDED ———-  
Public Sub LoadRewarded  
    If mInitialized = False Then Return  
    LoadPlacement(mRewardedId)  
End Sub  
  
Public Sub ShowRewarded  
    If mRewardedReady = False Then  
        LoadRewarded  
        Return  
    End If  
    mRewardedReady = False  
    ShowPlacement(mRewardedId)  
End Sub  
  
'———- BANNER ———-  
'Holder: banner' 320x50 dip)  
Public Sub ShowBanner(Holder As Panel)  
    If mInitialized = False Then Return  
    mHolder = Holder  
    HideBanner  
    Dim size As JavaObject  
    size.InitializeNewInstance("com.unity3d.services.banners.UnityBannerSize", Array(320, 50))  
    bannerView.InitializeNewInstance("com.unity3d.services.banners.BannerView", Array(ctx, mBannerId, size))  
    Dim l As Object = bannerView.CreateEvent("com.unity3d.services.banners.BannerView$IListener", "BannerL", Null)  
    bannerView.RunMethod("setListener", Array(l))  
    bannerView.RunMethod("load", Null)  
End Sub  
  
Public Sub HideBanner  
    If bannerView.IsInitialized Then  
        Try  
            If mHolder.IsInitialized Then  
                Dim jp As JavaObject = mHolder  
                jp.RunMethod("removeView", Array(bannerView))  
            End If  
            bannerView.RunMethod("destroy", Null)  
        Catch  
            Log("Unity HideBanner: " & LastException)  
        End Try  
    End If  
End Sub  
  
'———- fonksi ———-  
Private Sub LoadPlacement(PlacementId As String)  
    Dim l As Object = ua.CreateEvent("com.unity3d.ads.IUnityAdsLoadListener", "LoadL", Null)  
    ua.RunMethod("load", Array(PlacementId, l))  
End Sub  
  
Private Sub ShowPlacement(PlacementId As String)  
    Dim opts As JavaObject  
    opts.InitializeNewInstance("com.unity3d.ads.UnityAdsShowOptions", Null)  
    Dim l As Object = ua.CreateEvent("com.unity3d.ads.IUnityAdsShowListener", "ShowL", Null)  
    ua.RunMethod("show", Array(ctx, PlacementId, opts, l))  
End Sub  
  
Private Sub Raise(Name As String, Param As Object)  
    If SubExists(mModule, mEvent & "_" & Name) Then CallSub2(mModule, mEvent & "_" & Name, Param)  
End Sub  
  
'———- JavaObject event ———-  
   
  
Private Sub LoadL_Event (MethodName As String, Args() As Object) As Object  
    Dim pid As String = Args(0)  
    If MethodName = "onUnityAdsAdLoaded" Then  
        If pid = mInterId Then mInterReady = True  
        If pid = mRewardedId Then mRewardedReady = True  
        Log("Unity added: " & pid)  
        Raise("AdLoaded", pid)  
    Else If MethodName = "onUnityAdsFailedToLoad" Then  
        Log("Unity added error: " & pid & " - " & Args(1) & " - " & Args(2))  
        Raise("AdFailed", pid)  
    End If  
    Return Null  
End Sub  
  
Private Sub ShowL_Event (MethodName As String, Args() As Object) As Object  
    Dim pid As String = Args(0)  
    Select MethodName  
        Case "onUnityAdsShowComplete"  
            Dim state As String = "" & Args(1)  
            If pid = mRewardedId And state = "COMPLETED" Then Raise("Rewarded", pid)  
            Raise("AdClosed", pid)  
            LoadPlacement(pid)  
        Case "onUnityAdsShowFailure"  
            Log("Unity show error: " & pid & " - " & Args(1) & " - " & Args(2))  
            Raise("AdFailed", pid)  
            LoadPlacement(pid)  
        Case "onUnityAdsShowStart"  
            Log("Unity show run: " & pid)  
        Case "onUnityAdsShowClick"  
             Log("Unity tik: " & pid)  
    End Select  
    Return Null  
End Sub  
  
Private Sub BannerL_Event (MethodName As String, Args() As Object) As Object  
    Select MethodName  
        Case "onBannerLoaded"  
            Log("Unity banner added")  
            If mHolder.IsInitialized Then  
                Dim jp As JavaObject = mHolder  
                jp.RunMethod("addView", Array(bannerView))  
            End If  
        Case "onBannerFailedToLoad"  
            Log("Unity banner ERROR: " & Args(1))  
        Case "onBannerClick"  
            Log("Unity banner")  
    End Select  
    Return Null  
End Sub  
  
  
Private Sub unityinit_result(Success As Boolean, ErrorMessage As String)  
  
    Log("UNITY CALLBACK")  
    Log("ok: " & Success)  
    Log("error: " & ErrorMessage)  
  
    If Success Then  
        mInitialized = True  
  
        LoadInterstitial  
        LoadRewarded  
  
        If SubExists(mModule, mEvent & "_Initialized") Then  
            CallSub(mModule, mEvent & "_Initialized")  
        End If  
    Else  
        mInitialized = False  
    End If  
  
End Sub  
  
  
#If Java  
  
public static class UnityInitBridge  
        implements com.unity3d.ads.InitializationListener {  
  
    private final anywheresoftware.b4a.BA ba;  
    private final Object target;  
  
    public UnityInitBridge(B4AClass me) {  
        ba = me.getBA();  
        target = me;  
    }  
  
    @Override  
    public void onInitializationComplete(  
            com.unity3d.ads.UnityAdsError error) {  
  
        final boolean success = (error == null);  
        final String message = success ? "" : error.toString();  
  
        ba.raiseEventFromUI(  
            target,  
            "unityinit_result",  
            success,  
            message  
        );  
    }  
}  
  
#End If
```

  
  
  
> AddPermission("android.permission.ACCESS\_NETWORK\_STATE")  
> AddPermission("com.google.android.gms.permission.AD\_ID")  
> AddManifestText(<queries>  
>  <intent><action android:name="com.attribution.REFERRAL\_PROVIDER" /></intent>  
> </queries>)  
> AddPermission("android.permission.INTERNET")  
> AddPermission("android.permission.ACCESS\_NETWORK\_STATE")  
> AddApplicationText(  
> <activity android:name="com.unity3d.services.ads.adunit.AdUnitActivity"  
>  android:configChanges="fontScale|keyboard|keyboardHidden|locale|mnc|mcc|navigation|orientation|screenLayout|screenSize|smallestScreenSize|uiMode|touchscreen"  
>  android:exported="false" android:hardwareAccelerated="true"  
>  android:theme="@android:style/Theme.NoTitleBar.Fullscreen" />  
> <activity android:name="com.unity3d.services.ads.adunit.AdUnitTransparentActivity"  
>  android:configChanges="fontScale|keyboard|keyboardHidden|locale|mnc|mcc|navigation|orientation|screenLayout|screenSize|smallestScreenSize|uiMode|touchscreen"  
>  android:exported="false" android:hardwareAccelerated="true"  
>  android:theme="@android:style/Theme.Translucent.NoTitleBar.Fullscreen" />  
> <activity android:name="com.unity3d.services.ads.adunit.AdUnitTransparentSoftwareActivity"  
>  android:configChanges="fontScale|keyboard|keyboardHidden|locale|mnc|mcc|navigation|orientation|screenLayout|screenSize|smallestScreenSize|uiMode|touchscreen"  
>  android:exported="false" android:hardwareAccelerated="false"  
>  android:theme="@android:style/Theme.Translucent.NoTitleBar.Fullscreen" />  
> <activity android:name="com.unity3d.services.ads.adunit.AdUnitSoftwareActivity"  
>  android:configChanges="fontScale|keyboard|keyboardHidden|locale|mnc|mcc|navigation|orientation|screenLayout|screenSize|smallestScreenSize|uiMode|touchscreen"  
>  android:exported="false" android:hardwareAccelerated="false"  
>  android:theme="@android:style/Theme.NoTitleBar.Fullscreen" />  
> <activity android:name="com.unity3d.ads.adplayer.FullScreenWebViewDisplay"  
>  android:configChanges="fontScale|keyboard|keyboardHidden|locale|mnc|mcc|navigation|orientation|screenLayout|screenSize|smallestScreenSize|uiMode|touchscreen"  
>  android:exported="false" android:hardwareAccelerated="true"  
>  android:theme="@android:style/Theme.NoTitleBar.Fullscreen" />  
> <provider android:name="androidx.startup.InitializationProvider"  
>  android:authorities="${applicationId}.androidx-startup">  
>  <meta-data android:name="androidx.lifecycle.ProcessLifecycleInitializer" android:value="androidx.startup" />  
>  <meta-data android:name="com.unity3d.services.core.configuration.AdsSdkInitializer" android:value="androidx.startup" />  
> </provider>)