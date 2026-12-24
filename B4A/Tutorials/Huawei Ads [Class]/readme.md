### Huawei Ads [Class] by Almora
### 12/19/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172853/)

Simple and easy-to-use solution for integrating the latest **Huawei Ads Kit (Petal Ads) SDK** (13.4.91.300 / prime 3.4.91.300) into B4A projects.  
It supports all three major ad formats:  

- **Banner Ads**
- **Interstitial Ads**
- **Rewarded Ads**

**No additional B4A wrapper library is required!**  
The implementation uses B4A's built-in JavaObject feature instead of a custom library.  
[HEADING=2]Why JavaObject?[/HEADING]  
One of the biggest advantages of this approach is SDK compatibility and easier updates. When Huawei releases a new SDK version, you don't have to wait for a custom B4A library to be updated. You can simply update the required AAR files and make the necessary changes directly in your project.  
This makes it much easier for everyone to keep their apps up to date with the latest Huawei Ads SDK.  
  
**Tested on an actual Huawei device and it works.**  
  

- ads-lite = **Huawei devices only** (phones with HMS Core).
- prime-ads = **All Android devices** (Samsung, Xiaomi, etc. — including those without HMS Core).

  
  
  

```B4X
'===== HUAWEI ADS SDK =====  
'#AdditionalJar: ads-lite-13.4.91.300.aar  
'#AdditionalJar: ads-core-prime-3.4.91.300.aar  
'#AdditionalJar: network-grs-7.0.7.300.aar  
'#AdditionalJar: ads-base-13.4.91.300.aar  
'#AdditionalJar: ads-native-13.4.91.300.aar  
'#AdditionalJar: ads-banner-13.4.91.300.aar  
'#AdditionalJar: ads-interstitial-13.4.91.300.aar  
'#AdditionalJar: ads-reward-13.4.91.300.aar  
  
   
'  
'===== HUAWEI ADS PRIME =====  
#AdditionalJar: ads-prime-3.4.91.300.aar  
#AdditionalJar: ads-lite-prime-13.4.91.300.aar  
#AdditionalJar: ads-core-prime-3.4.91.300.aar  
#AdditionalJar: network-grs-7.0.7.300.aar  
#AdditionalJar: ads-base-13.4.91.300.aar  
#AdditionalJar: ads-native-13.4.91.300.aar  
#AdditionalJar: ads-banner-13.4.91.300.aar  
#AdditionalJar: ads-interstitial-13.4.91.300.aar  
#AdditionalJar: ads-reward-13.4.91.300.aar  
  
   
   
  
Sub Process_Globals  
End Sub  
  
   
  
Sub Globals  
    Private ads As HuaweiAds  
    Private pnlBanner As Panel  
    Private Button1 As Button  
    Private Button2 As Button  
End Sub  
  
Sub Activity_Create(FirstTime As Boolean)  
    Activity.LoadLayout("Layout")  
  
    pnlBanner.Initialize("")  
    pnlBanner.Color = Colors.Red   'test  
    Activity.AddView(pnlBanner, 0, Activity.Height - 60dip, 100%x, 60dip)  
  
    ads.Initialize(Me, "ads", Activity)  
    Sleep(500)  
    ads.LoadBanner(pnlBanner, ads.TEST_BANNER)  
    ads.LoadInterstitial(ads.TEST_INTERSTITIAL)  
    ads.LoadRewarded(ads.TEST_REWARDED)  
End Sub  
  
   
Sub Button1_Click  
    ads.ShowInterstitial  
End Sub  
  
Sub Button2_Click  
    ads.ShowRewarded  
End Sub  
'======== == BANNER ===========  
Sub ads_BannerLoaded(Code As Int)  
    Log("BANNER ok")  
End Sub  
  
Sub ads_BannerFailed(Code As Int)  
    Log("BANNER error: " & Code)  
   
End Sub  
  
'============= === INTERSTITIAL ====  
Sub ads_InterstitialLoaded(Code As Int)  
    Log("Interstitial ok")  
   
End Sub  
  
Sub ads_InterstitialFailed(Code As Int)  
    Log("Interstitial error: " & Code)  
   
End Sub  
  
Sub ads_InterstitialNotReady(Code As Int)  
    ToastMessageShow("Interstitial is not ready yet", False)  
End Sub  
  
Sub ads_InterstitialClosed(Code As Int)  
    ads.LoadInterstitial(ads.TEST_INTERSTITIAL)   'load the next one  
End Sub  
  
'===== ======= REWARDED =========  
Sub ads_RewardedLoaded(Code As Int)  
    Log("Rewarded ready")  
End Sub  
  
Sub ads_RewardedFailed(Code As Int)  
    Log("Rewarded error code: " & Code)  
End Sub  
  
Sub ads_RewardedNotReady(Code As Int)  
    ToastMessageShow("Rewarded is not ready yet", False)  
End Sub  
  
Sub ads_Rewarded(Amount As Int)  
    Log("REWARD GRANTED: " & Amount)  
    ToastMessageShow("You earned a reward: " & Amount, False)  
End Sub  
  
Sub ads_RewardedClosed(Code As Int)  
    ads.LoadRewarded(ads.TEST_REWARDED)   'load the next one  
End Sub
```

  
  
  
  
> 'Class Module: HuaweiAds  
> Sub Class\_Globals  
>  Private mCallback As Object  
>  Private mEvent As String  
>  Private jo As JavaObject  
>   
>  Public Const TEST\_BANNER As String = "testw6vs28auh3"  
>  Public Const TEST\_INTERSTITIAL As String = "testb4znbuh3n2"  
>  Public Const TEST\_REWARDED As String = "testx9dtjwj8hp"  
> End Sub  
>    
>   
> Public Sub Initialize(Callback As Object, EventName As String, TargetActivity As Activity)  
>  mCallback = Callback  
>  mEvent = EventName  
>  jo = Me  
>   
>  jo.RunMethod("hwSetActivity", Array(TargetActivity))  
>  jo.RunMethod("hwInit", Null)  
> End Sub  
>   
>   
>   
> Public Sub LoadBanner(Parent As Panel, AdId As String)  
>  jo.RunMethod("hwLoadBanner", Array(Parent, AdId))  
> End Sub  
>   
> Public Sub LoadInterstitial(AdId As String)  
>  jo.RunMethod("hwLoadInterstitial", Array(AdId))  
> End Sub  
>   
> Public Sub ShowInterstitial  
>  jo.RunMethod("hwShowInterstitial", Null)  
> End Sub  
>   
> Public Sub LoadRewarded(AdId As String)  
>  jo.RunMethod("hwLoadRewarded", Array(AdId))  
> End Sub  
>   
> Public Sub ShowRewarded  
>  jo.RunMethod("hwShowRewarded", Null)  
> End Sub  
>   
> Private Sub HW\_Event(Name As String, Code As Int)  
>  Log("HuaweiAds: " & Name & " / " & Code)  
>  If SubExists(mCallback, mEvent & "\_" & Name) Then  
>  CallSub2(mCallback, mEvent & "\_" & Name, Code)  
>  End If  
> End Sub  
>   
> #If JAVA  
> import android.app.Activity;  
> import android.view.ViewGroup;  
> import com.huawei.hms.ads.\*;  
> import com.huawei.hms.ads.banner.\*;  
> import com.huawei.hms.ads.reward.\*;  
>   
> private Activity actv;  
> private InterstitialAd interAd;  
> private RewardAd rewardAd;  
> private BannerView bannerView;  
>   
> private void ev(String name, int code) {  
>  ba.raiseEvent(this, "hw\_event", name, code);  
> }  
>   
> private void err(String where, Throwable t) {  
>  anywheresoftware.b4a.BA.Log("HuaweiAds " + where + " HATA: " + android.util.Log.getStackTraceString(t));  
>  ev(where + "Error", 0);  
> }  
>   
> public void hwSetActivity(Object a) {  
>  if (a instanceof Activity) {  
>  actv = (Activity) a;  
>  } else if (a instanceof android.view.View) {  
>  android.content.Context ctx = ((android.view.View) a).getContext();  
>  if (ctx instanceof Activity) {  
>  actv = (Activity) ctx;  
>  }  
>  }  
> }  
>   
>   
> private Activity act() {  
>  return actv;  
> }  
>   
>   
> private AdParam createAdParam() {  
>  AdParam.Builder builder = new AdParam.Builder();  
>   
>  builder.setAdContentClassification("A");  
>   
>  int unspecified = -1;  
>  builder.setTagForUnderAgeOfPromise(unspecified);  
>  builder.setTagForChildProtection(unspecified);  
>   
>  return builder.build();  
> }  
>   
> //========================  
> // INIT  
> //========================  
> public void hwInit() {  
>  try {  
>  HwAds.init(act());  
>  } catch (Throwable t) {  
>  err("Init", t);  
>  }  
> }  
>   
> //========================  
> // BANNER  
> //========================  
> public void hwLoadBanner(ViewGroup parent, String id) {  
>  try {  
>  bannerView = new BannerView(act());  
>  bannerView.setAdId(id);  
>  bannerView.setBannerAdSize(BannerAdSize.BANNER\_SIZE\_360\_57);  
>  bannerView.setAdListener(new AdListener() {  
>  @Override public void onAdLoaded() { ev("BannerLoaded", 0); }  
>  @Override public void onAdFailed(int code) { ev("BannerFailed", code); }  
>  @Override public void onAdClicked() { ev("BannerClicked", 0); }  
>  });  
>  parent.removeAllViews();  
>  parent.addView(bannerView, new ViewGroup.LayoutParams(  
>  ViewGroup.LayoutParams.WRAP\_CONTENT,  
>  ViewGroup.LayoutParams.WRAP\_CONTENT));  
>  bannerView.loadAd(createAdParam());  
>  } catch (Throwable t) {  
>  err("Banner", t);  
>  }  
> }  
>   
> //========================  
> // INTERSTITIAL  
> //========================  
> public void hwLoadInterstitial(String id) {  
>  try {  
>  interAd = new InterstitialAd(act());  
>  interAd.setAdId(id);  
>  interAd.setAdListener(new AdListener() {  
>  @Override public void onAdLoaded() { ev("InterstitialLoaded", 0); }  
>  @Override public void onAdFailed(int code) { ev("InterstitialFailed", code); }  
>  @Override public void onAdClosed() { ev("InterstitialClosed", 0); }  
>  });  
>  interAd.loadAd(createAdParam());  
>  } catch (Throwable t) {  
>  err("Interstitial", t);  
>  }  
> }  
>   
> public void hwShowInterstitial() {  
>  try {  
>  if (interAd != null && interAd.isLoaded()) {  
>  interAd.show(act());  
>  } else {  
>  ev("InterstitialNotReady", 0);  
>  }  
>  } catch (Throwable t) {  
>  err("InterstitialShow", t);  
>  }  
> }  
>   
> //========================  
> // REWARDED  
> //========================  
> public void hwLoadRewarded(String id) {  
>  try {  
>  rewardAd = new RewardAd(act(), id);  
>  rewardAd.loadAd(createAdParam(), new RewardAdLoadListener() {  
>  @Override public void onRewardAdFailedToLoad(int code) { ev("RewardedFailed", code); }  
>  @Override public void onRewardedLoaded() { ev("RewardedLoaded", 0); }  
>  });  
>  } catch (Throwable t) {  
>  err("Rewarded", t);  
>  }  
> }  
>   
> public void hwShowRewarded() {  
>  try {  
>  if (rewardAd != null && rewardAd.isLoaded()) {  
>  rewardAd.show(act(), new RewardAdStatusListener() {  
>  @Override public void onRewarded(Reward r) { ev("Rewarded", r.getAmount()); }  
>  @Override public void onRewardAdClosed() { ev("RewardedClosed", 0); }  
>  @Override public void onRewardAdFailedToShow(int code) { ev("RewardedShowFailed", code); }  
>  });  
>  } else {  
>  ev("RewardedNotReady", 0);  
>  }  
>  } catch (Throwable t) {  
>  err("RewardedShow", t);  
>  }  
> }  
> #End If