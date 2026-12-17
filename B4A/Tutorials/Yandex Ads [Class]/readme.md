### Yandex Ads [Class] by Almora
### 12/13/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172732/)

Hi  
  
Simple and easy-to-use solution for integrating the latest **Yandex Mobile Ads** **SDK 8.8.0** into B4A projects.  
  
It supports all three major ad formats:  
  
- \*\***Banner Ads**  
- \*\***Interstitial Ads**  
- \*\***Rewarded Ads**  
  
\*\*No additional B4A library is required!  
  
The implementation uses B4A's built-in javaObject feature instead of a custom library.  
  
Why JavaObject  
  
One of the biggest advantages of this approach is SDK compatibility and easier updates. When Yandex releases a new SDK version, you don't have to wait for a custom B4A library to be updated. You can simply update the required AAR files and make the necessary changes directly in your project.  
  
This makes it much easier for everyone to keep their apps up to date with the latest Yandex Ads SDK.  
  
\*\*Important:Don't forget to download and include all the required AAR files and dependencies.  
  
  
> '===== YANDEX ADS SDK 8.x =====  
> #AdditionalJar: mobileads-8.8.0.aar  
> #AdditionalJar: kotlinx-serialization-core-jvm-1.5.1  
> #AdditionalJar: kotlinx-serialization-json-jvm-1.5.1  
> #AdditionalJar: transition-1.7.2.aar  
> '===== APPMETRICA 8.6.0  
> #AdditionalJar: analytics-8.6.0.aar  
> #AdditionalJar: analytics-core-api-8.6.0.aar  
> #AdditionalJar: analytics-core-utils-8.6.0.aar  
> #AdditionalJar: analytics-logger-8.6.0.aar  
> #AdditionalJar: analytics-modules-api-8.6.0.aar  
> #AdditionalJar: analytics-proto-8.6.0.aar  
> #AdditionalJar: analytics-network-8.6.0.aar  
> #AdditionalJar: analytics-network-api-8.6.0.aar  
> #AdditionalJar: analytics-network-okhttp-8.6.0.aar  
> #AdditionalJar: analytics-network-tasks-8.6.0.aar  
> #AdditionalJar: analytics-ad-revenue-8.6.0.aar  
> #AdditionalJar: analytics-appsetid-8.6.0.aar  
> #AdditionalJar: analytics-billing-8.6.0.aar  
> #AdditionalJar: analytics-identifiers-8.6.0.aar  
> #AdditionalJar: analytics-location-8.6.0.aar  
> #AdditionalJar: analytics-location-api-8.6.0.aar  
> #AdditionalJar: analytics-ndkcrashes-api-8.6.0.aar  
> #AdditionalJar: analytics-product-flow-8.6.0.aar  
> #AdditionalJar: analytics-remote-permissions-8.6.0.aar  
> #AdditionalJar: analytics-reporter-extension-8.6.0.aar  
> #AdditionalJar: analytics-screenshot-8.6.0.aar  
> #AdditionalJar: analytics-common-logger-8.6.0.aar  
> #AdditionalJar: analytics-gpllibrary-8.6.0.aar  
>   
> '===== ANDROIDX  
> #AdditionalJar: androidx.appcompat:appcompat  
> #AdditionalJar: androidx.appcompat:appcompat-resources  
> #AdditionalJar: androidx.collection:collection  
> #AdditionalJar: androidx.core:core  
> #AdditionalJar: androidx.core:core-ktx  
> #AdditionalJar: androidx.customview:customview-poolingcontainer  
> #AdditionalJar: androidx.emoji2:emoji2  
> #AdditionalJar: androidx.emoji2:emoji2-views-helper  
> #AdditionalJar: androidx.interpolator:interpolator  
> #AdditionalJar: androidx.profileinstaller:profileinstaller  
> #AdditionalJar: androidx.recyclerview:recyclerview  
> #AdditionalJar: androidx.resourceinspection:resourceinspection-annotation  
> #AdditionalJar: androidx.vectordrawable:vectordrawable  
> #AdditionalJar: androidx.vectordrawable:vectordrawable-animated  
> #AdditionalJar: androidx.viewpager:viewpager  
> #AdditionalJar: androidx.viewpager2:viewpager2  
>   
> #AdditionalJar: com.android.installreferrer:installreferrer  
> #AdditionalJar: com.android.tools:annotations  
> #AdditionalJar: javax.inject-1  
> #AdditionalJar: play-services-appset-16.1.0.aar

  

```B4X
Sub Activity_Create(FirstTime As Boolean)  
   
    Activity.LoadLayout("Layout")  
    Ads.Initialize(Me, "Ads", Activity)  
    Ads.InitSdk  
   
   
End Sub  
  
   
  
Sub Activity_Resume  
End Sub  
  
Sub Activity_Pause (UserClosed As Boolean)  
    If UserClosed Then Ads.Destroy  
End Sub  
  
'—- SDK full —-  
Sub Ads_SdkReady (Info As String)  
    Sleep(100)  
    Log("YANDEX: SDK 8.x.x full")  
    bnr = Ads.CreateBanner("demo-banner-yandex")  
    Dim h As Int = Ads.BannerHeightPx  
    Activity.AddView(bnr, 0, 100%y - h, 100%x, h)  
    Ads.LoadBanner  
    Ads.LoadInterstitial("demo-interstitial-yandex")  
    Ads.LoadRewarded("demo-rewarded-yandex")  
End Sub  
  
'—- Banner —-  
Sub Ads_BannerLoaded (Info As String)  
    Log("Banner ready")  
End Sub  
Sub Ads_BannerFailed (Info As String)  
    Log("Banner error: " & Info)  
End Sub  
  
'—- Interstitial —-  
Sub Ads_InterstitialLoaded (Info As String)  
    Log("Interstitial ready")  
End Sub  
Sub Ads_InterstitialFailed (Info As String)  
    Log("Interstitial error: " & Info)  
End Sub  
Sub Ads_InterstitialDismissed (Info As String)  
    Ads.LoadInterstitial("demo-interstitial-yandex")   'next  
End Sub  
  
'—- Rewarded —-  
Sub Ads_Rewarded (RewardType As String, Amount As Int)  
    Log("Reward: " & RewardType & " x" & Amount)  
End Sub  
Sub Ads_RewardedDismissed (Info As String)  
    Ads.LoadRewarded("demo-rewarded-yandex")  
End Sub  
  
   
Sub Button3_Click  
    If Ads.ShowInterstitial = False Then Log("Not ready yet")  
End Sub  
Sub Button2_Click  
    If Ads.ShowRewarded = False Then Log("Not ready yet")  
End Sub
```

  
  
  

```B4X
'Class module: YandexAds  (SDK 8.x)  
Sub Class_Globals  
    Private mCallback As Object  
    Private mEvent As String  
    Private ctx As JavaObject        'Activity  
    Private appCtx As JavaObject     'Application context (SDK init)  
    Private sdk As JavaObject  
    Private banner As JavaObject  
    Private bannerSize As JavaObject  
    Private bannerUnitId As String  
    Private interLoader As JavaObject  
    Private inter As JavaObject  
    Private rewLoader As JavaObject  
    Private rew As JavaObject  
    Public InterstitialReady As Boolean  
    Public RewardedReady As Boolean  
End Sub  
  
Public Sub Initialize(Callback As Object, EventName As String, Act As Activity)  
    mCallback = Callback  
    mEvent = EventName  
    Dim a As JavaObject = Act  
    ctx = a.RunMethod("getContext", Null)  
    appCtx = ctx.RunMethod("getApplicationContext", Null)  
End Sub  
  
'—————- SDK —————-  
Public Sub InitSdk  
    sdk.InitializeStatic("com.yandex.mobile.ads.common.YandexAds")  
    ' initialize'  
    sdk.RunMethod("enableLogging", Array(True))          '  
    ' sdk.RunMethod("setUserConsent", Array(True))  
    ' sdk.RunMethod("setAgeRestricted", Array(False))  
    ' sdk.RunMethod("setLocationTracking", Array(False))  
    Dim l As Object = sdk.CreateEvent("com.yandex.mobile.ads.common.InitializationListener", "Init", Null)  
    sdk.RunMethod("initialize", Array(appCtx, l))  
End Sub  
  
Private Sub Init_Event (MethodName As String, Args() As Object) As Object  
    If MethodName = "onInitializationCompleted" Then Raise("SdkReady", "")  
    Return Null  
End Sub  
  
'—————- BANNER —————-  
Public Sub CreateBanner(AdUnitId As String) As View  
    bannerUnitId = AdUnitId  
    Dim lv As LayoutValues = GetDeviceLayoutValues  
    Dim widthDip As Int = Floor(lv.Width / lv.Scale)  
  
    Dim sizeCls As JavaObject  
    sizeCls.InitializeStatic("com.yandex.mobile.ads.banner.BannerAdSize")  
    bannerSize = sizeCls.RunMethod("sticky", Array(ctx, widthDip))   '8.x: stickySize -> sticky  
  
    banner.InitializeNewInstance("com.yandex.mobile.ads.banner.BannerAdView", Array(ctx))  
    banner.RunMethod("setAdSize", Array(bannerSize))  
    Dim l As Object = banner.CreateEvent("com.yandex.mobile.ads.banner.BannerAdEventListener", "Banner", Null)  
    banner.RunMethod("setBannerAdEventListener", Array(l))  
  
    Dim v As View = banner  
    Return v  
End Sub  
  
Public Sub BannerHeightPx As Int  
    Dim h As Int = 0  
    Try  
        h = DipToCurrent(bannerSize.RunMethod("getHeight", Null))  
    Catch  
        h = 0  
    End Try  
    If h <= 0 Then h = 50dip  
    Return h  
End Sub  
  
Public Sub LoadBanner  
    banner.RunMethod("loadAd", Array(BuildRequest(bannerUnitId)))  
End Sub  
  
Private Sub Banner_Event (MethodName As String, Args() As Object) As Object  
    Select MethodName  
        Case "onAdLoaded"  
            Raise("BannerLoaded", "")  
        Case "onAdFailedToLoad"  
            Raise("BannerFailed", ErrText(Args(0)))  
        Case "onAdClicked"  
            Raise("BannerClicked", "")  
        Case "onImpression"  
            Raise("BannerImpression", RawData(Args(0)))  
    End Select  
    Return Null  
End Sub  
  
'—————- INTERSTITIAL —————-  
Public Sub LoadInterstitial(AdUnitId As String)  
    InterstitialReady = False  
    interLoader.InitializeNewInstance("com.yandex.mobile.ads.interstitial.InterstitialAdLoader", Array(appCtx))  
    Dim l As Object = interLoader.CreateEvent("com.yandex.mobile.ads.interstitial.InterstitialAdLoadListener", "InterLoad", Null)  
    interLoader.RunMethod("loadAd", Array(BuildRequest(AdUnitId), l))   '8.x: listener loadAd  
End Sub  
  
Public Sub ShowInterstitial As Boolean  
    If InterstitialReady = False Or inter.IsInitialized = False Then Return False  
    inter.RunMethod("show", Array(ctx))  
    Return True  
End Sub  
  
Private Sub InterLoad_Event (MethodName As String, Args() As Object) As Object  
    Select MethodName  
        Case "onAdLoaded"  
            inter = Args(0)  
            Dim l As Object = inter.CreateEvent("com.yandex.mobile.ads.interstitial.InterstitialAdEventListener", "InterShow", Null)  
            inter.RunMethod("setAdEventListener", Array(l))  
            InterstitialReady = True  
            Raise("InterstitialLoaded", "")  
        Case "onAdFailedToLoad"  
            Raise("InterstitialFailed", ErrText(Args(0)))  
    End Select  
    Return Null  
End Sub  
  
Private Sub InterShow_Event (MethodName As String, Args() As Object) As Object  
    Select MethodName  
        Case "onAdShown"  
            Raise("InterstitialShown", "")  
        Case "onAdFailedToShow"  
            InterstitialReady = False  
            Raise("InterstitialShowFailed", ErrText(Args(0)))  
        Case "onAdDismissed"  
            InterstitialReady = False  
            inter.RunMethod("setAdEventListener", Array(Null))  
            Raise("InterstitialDismissed", "")  
        Case "onAdClicked"  
            Raise("InterstitialClicked", "")  
        Case "onAdImpression"  
            Raise("InterstitialImpression", RawData(Args(0)))  
    End Select  
    Return Null  
End Sub  
  
'—————- REWARDED —————-  
Public Sub LoadRewarded(AdUnitId As String)  
    RewardedReady = False  
    rewLoader.InitializeNewInstance("com.yandex.mobile.ads.rewarded.RewardedAdLoader", Array(appCtx))  
    Dim l As Object = rewLoader.CreateEvent("com.yandex.mobile.ads.rewarded.RewardedAdLoadListener", "RewLoad", Null)  
    rewLoader.RunMethod("loadAd", Array(BuildRequest(AdUnitId), l))  
End Sub  
  
Public Sub ShowRewarded As Boolean  
    If RewardedReady = False Or rew.IsInitialized = False Then Return False  
    rew.RunMethod("show", Array(ctx))  
    Return True  
End Sub  
  
Private Sub RewLoad_Event (MethodName As String, Args() As Object) As Object  
    Select MethodName  
        Case "onAdLoaded"  
            rew = Args(0)  
            Dim l As Object = rew.CreateEvent("com.yandex.mobile.ads.rewarded.RewardedAdEventListener", "RewShow", Null)  
            rew.RunMethod("setAdEventListener", Array(l))  
            RewardedReady = True  
            Raise("RewardedLoaded", "")  
        Case "onAdFailedToLoad"  
            Raise("RewardedFailed", ErrText(Args(0)))  
    End Select  
    Return Null  
End Sub  
  
Private Sub RewShow_Event (MethodName As String, Args() As Object) As Object  
    Select MethodName  
        Case "onAdShown"  
            Raise("RewardedShown", "")  
        Case "onAdFailedToShow"  
            RewardedReady = False  
            Raise("RewardedShowFailed", ErrText(Args(0)))  
        Case "onAdDismissed"  
            RewardedReady = False  
            rew.RunMethod("setAdEventListener", Array(Null))  
            Raise("RewardedDismissed", "")  
        Case "onAdClicked"  
            Raise("RewardedClicked", "")  
        Case "onAdImpression"  
            Raise("RewardedImpression", RawData(Args(0)))  
        Case "onRewarded"  
            Dim r As JavaObject = Args(0)  
            Dim amount As Int = r.RunMethod("getAmount", Null)  
            Dim rtype As String = r.RunMethod("getType", Null)  
            If SubExists(mCallback, mEvent & "_Rewarded") Then  
                CallSub3(mCallback, mEvent & "_Rewarded", rtype, amount)  
            End If  
    End Select  
    Return Null  
End Sub  
  
'—————- helper —————-  
'8.x: AdRequestConfiguration no; AdRequest.Builder(adUnitId)  
Private Sub BuildRequest(AdUnitId As String) As Object  
    Dim b As JavaObject  
    b.InitializeNewInstance("com.yandex.mobile.ads.common.AdRequest$Builder", Array(AdUnitId))  
    Return b.RunMethod("build", Null)  
End Sub  
  
Private Sub ErrText(o As Object) As String  
    Try  
        Dim e As JavaObject = o  
        Dim desc As String = e.RunMethod("getDescription", Null)  
        Dim code As Int = e.RunMethod("getCode", Null)  
        Return code & " | " & desc  
    Catch  
        Return "" & o  
    End Try  
End Sub  
  
Private Sub RawData(o As Object) As String  
    Try  
        Dim d As JavaObject = o  
        Return d.RunMethod("getRawData", Null)  
    Catch  
        Return ""  
    End Try  
End Sub  
  
Private Sub Raise(Name As String, Info As String)  
    If SubExists(mCallback, mEvent & "_" & Name) Then  
        CallSub2(mCallback, mEvent & "_" & Name, Info)  
    End If  
End Sub  
  
Public Sub Destroy  
    If banner.IsInitialized Then banner.RunMethod("destroy", Null)  
    If inter.IsInitialized Then inter.RunMethod("setAdEventListener", Array(Null))  
    If rew.IsInitialized Then rew.RunMethod("setAdEventListener", Array(Null))  
End Sub
```

  
  
  
  
  
> AddApplicationText(  
>  <meta-data  
>  android:name="com.yandex.mobile.ads.AUTOMATIC\_SDK\_INITIALIZATION"  
>  android:value="false" />  
>   
>  <activity  
>  android:name="com.yandex.mobile.ads.common.AdActivity"  
>  android:configChanges="keyboard|keyboardHidden|orientation|screenLayout|uiMode|screenSize|smallestScreenSize|density"  
>  android:theme="@style/MonetizationAdsInternal.AdActivity"  
>  android:exported="false" />  
>   
>  <provider  
>  android:name="com.yandex.mobile.ads.core.initializer.YandexAdsInitializeProvider"  
>  android:authorities="${applicationId}.YandexAdsInitializeProvider"  
>  android:exported="false" />  
>    
>  <service  
>  android:name="io.appmetrica.analytics.internal.AppMetricaService"  
>  android:enabled="true"  
>  android:exported="false" >  
>  <intent-filter>  
>  <category android:name="android.intent.category.DEFAULT" />  
>  <action android:name="io.appmetrica.analytics.IAppMetricaService" />  
>  <data android:scheme="appmetrica" />  
>  </intent-filter>  
>  </service>  
>   
>  <provider  
>  android:name="io.appmetrica.analytics.internal.PreloadInfoContentProvider"  
>  android:authorities="${applicationId}.appmetrica.preloadinfo.retail"  
>  android:enabled="true"  
>  android:exported="true" />  
>   
>  <activity  
>  android:name="com.yandex.mobile.ads.debugpanel.TestAdActivity"  
>  android:theme="@style/DebugPanelTheme"  
>  android:exported="false" />  
>   
>  <activity  
>  android:name="com.yandex.mobile.ads.features.debugpanel.ui.IntegrationInspectorActivity"  
>  android:theme="@style/DebugPanelTheme"  
>  android:exported="false" />  
>   
>  <provider  
>  android:name="com.yandex.mobile.ads.features.debugpanel.data.local.DebugPanelFileProvider"  
>  android:authorities="${applicationId}.monetization.ads.inspector.fileprovider"  
>  android:exported="false"  
>  android:grantUriPermissions="true" >  
>  <meta-data  
>  android:name="android.support.FILE\_PROVIDER\_PATHS"  
>  android:resource="@xml/debug\_panel\_file\_paths" />  
>  </provider>  
> )