### Huawei MapKit [Class] by Almora
### 12/20/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172858/)

**No additional B4A library required, just JavaObject and the official Huawei Map Kit SDK!**  
  
A simple and flexible way to integrate the Huawei Map Kit (HMS) SDK into your Basic4Android projects. This implementation uses B4A's built-in JavaObject feature, so no wrapper library is needed.  
  
[HEADING=2]Features[/HEADING]  

- Initialize Huawei Map Kit with your API key.
- Display a Huawei map inside a B4A Panel.
- Move or animate the camera to any latitude and longitude.
- Add markers with titles.
- Map click, long click and camera idle events.
- Manage the map lifecycle (OnStart, OnResume, OnPause, OnStop, OnDestroy).
- Easily extend the class with more Map Kit features (polylines, circles, map types).

[HEADING=2]Requirements[/HEADING]  
  
Map Kit only renders on devices that have **HMS Core** installed (Huawei devices). On Google-only devices or emulators the map stays empty.  
Three values must match in AppGallery Connect (AGC):  

1. **Package name** of your B4A project
2. **SHA-256 certificate fingerprint** of the keystore that signs the app
3. **API key** of the AGC project

[HEADING=3]Getting the API key and App ID[/HEADING]  

1. Go to [AppGallery Connect](https://developer.huawei.com/consumer/en/service/josp/agc/index.html) and sign in with your Huawei developer account.
2. Create a project and add an Android app with the **same package name** as your B4A project.
3. Open **Project settings → Manage APIs** and enable **Map Kit**.
4. Open **Project settings → General information**:

- **API key** is shown in the project section. Use the decoded text as shown (not the URL-encoded form from agconnect-services.json).
- **App ID** is shown under *App information*.

5. Add the **SHA-256 fingerprint** (*Add certificate fingerprint*). Add one for your debug keystore and one for your release keystore. If you use Google Play App Signing, also add the Play signing certificate fingerprint.

  
**Tested on an actual Huawei device and it works.**  

```B4X
Sub Globals  
   
     
    Private pnlMap As Panel  
    Private hm As HuaweiMap  
End Sub  
  
Sub Activity_Create(FirstTime As Boolean)  
    'Do not forget to load the layout file created with the visual designer. For example:  
    Activity.LoadLayout("main")  
     
     
    hm.Initialize(Me, "hm", "key")  
    hm.Show(pnlMap)  
    hm.MoveCamera(47.498492, 19.047659, 5)  
   
End Sub  
  
   
   
Sub hm_Ready  
    hm.AddMarker(47.498492, 19.047659, "Budapest")  
End Sub  
  
Sub hm_Click(Lat As Double, Lon As Double)  
    Log(Lat & "," & Lon)  
End Sub  
  
Sub Activity_Resume  
    hm.OnStart : hm.OnResume  
End Sub  
Sub Activity_Pause(UserClosed As Boolean)  
    hm.OnPause : hm.OnStop  
    If UserClosed Then hm.OnDestroy  
End Sub
```

  
  
  
  
> #AdditionalJar: maps-6.11.2.301.aar  
> #AdditionalJar: base-6.11.0.302.aar  
> #AdditionalJar: dynamic-api-1.0.25.300.aar  
> #AdditionalJar: rxjava-3.1.1  
> #AdditionalJar: rxandroid-3.0.2.aar  
> #AdditionalJar: reactive-streams-1.0.3  
> #AdditionalJar: agconnect-core-1.9.6.301.aar  
>   
> #AdditionalJar: availableupdate-6.11.0.302.aar  
> #AdditionalJar: baselegacyapi-6.11.0.302.aar  
> #AdditionalJar: stats-6.11.0.302.aar  
> #AdditionalJar: ui-6.11.0.302.aar  
> #AdditionalJar: device-6.11.0.302.aar  
> #AdditionalJar: log-6.11.0.302.aar  
> #AdditionalJar: tasks-1.5.2.206  
> #AdditionalJar:hatool-6.12.0.301.aar  
>   
> #AdditionalJar: network-common-8.0.1.316.aar  
> #AdditionalJar: network-grs-7.0.7.300.aar

  
  
  
> '  
> Sub Class\_Globals  
>  Private mCallback As Object  
>  Private mEvent As String  
>  Private ctx As JavaObject  
>  Private mapView As JavaObject  
>  Private hMap As JavaObject  
>  Private pnl As Panel  
>  Private ready As Boolean  
>  Private hasPending As Boolean  
>  Private pLat, pLon As Double  
>  Private pZoom As Float  
>  Private cbReady, cbClick, cbLong, cbIdle As Object  
> End Sub  
>   
> 'Callback = Activity/class, EventName   
> Public Sub Initialize(Callback As Object, EventName As String, ApiKey As String)  
>  mCallback = Callback  
>  mEvent = EventName  
>  ctx.InitializeContext  
>  Dim mi As JavaObject  
>  mi.InitializeStatic("com.huawei.hms.maps.MapsInitializer")  
>  mi.RunMethod("setApiKey", Array(ApiKey))  
>  Dim r As Object = mi.RunMethod("initialize", Array(ctx))  
>  Log("HuaweiMap: MapsInitializer.initialize ok = " & r)  
> End Sub  
>   
> Public Sub Show(Parent As Panel)  
>  pnl = Parent  
>  mapView.InitializeNewInstance("com.huawei.hms.maps.MapView", Array(ctx))  
>  Dim v As View = mapView  
>  pnl.AddView(v, 0, 0, pnl.Width, pnl.Height)  
>  mapView.RunMethod("onCreate", Array(Null))  
>  cbReady = mapView.CreateEvent("com.huawei.hms.maps.OnMapReadyCallback", "MapReady", Null)  
>  mapView.RunMethod("getMapAsync", Array(cbReady))  
>  '  
> End Sub  
>   
> Private Sub MapReady\_Event (MethodName As String, Args() As Object) As Object  
>  hMap = Args(0)  
>  ready = True  
>  Dim ui As JavaObject = hMap.RunMethod("getUiSettings", Null)  
>  ui.RunMethod("setZoomControlsEnabled", Array(True))  
>  ui.RunMethod("setCompassEnabled", Array(True))  
>   
>  cbClick = hMap.CreateEvent("com.huawei.hms.maps.HuaweiMap.OnMapClickListener", "MapClick", Null)  
>  hMap.RunMethod("setOnMapClickListener", Array(cbClick))  
>  cbLong = hMap.CreateEvent("com.huawei.hms.maps.HuaweiMap.OnMapLongClickListener", "MapLong", Null)  
>  hMap.RunMethod("setOnMapLongClickListener", Array(cbLong))  
>  cbIdle = hMap.CreateEvent("com.huawei.hms.maps.HuaweiMap.OnCameraIdleListener", "CamIdle", Null)  
>  hMap.RunMethod("setOnCameraIdleListener", Array(cbIdle))  
>   
>  If hasPending Then MoveCamera(pLat, pLon, pZoom)  
>  If SubExists(mCallback, mEvent & "\_Ready") Then CallSub(mCallback, mEvent & "\_Ready")  
>  Return Null  
> End Sub  
>   
> Private Sub MapClick\_Event (MethodName As String, Args() As Object) As Object  
>  Dim ll As JavaObject = Args(0)  
>  Dim lat As Double = ll.GetField("latitude")  
>  Dim lon As Double = ll.GetField("longitude")  
>  If SubExists(mCallback, mEvent & "\_Click") Then CallSub3(mCallback, mEvent & "\_Click", lat, lon)  
>  Return Null  
> End Sub  
>   
> Private Sub MapLong\_Event (MethodName As String, Args() As Object) As Object  
>  Dim ll As JavaObject = Args(0)  
>  Dim lat As Double = ll.GetField("latitude")  
>  Dim lon As Double = ll.GetField("longitude")  
>  If SubExists(mCallback, mEvent & "\_LongClick") Then CallSub3(mCallback, mEvent & "\_LongClick", lat, lon)  
>  Return Null  
> End Sub  
>   
> Private Sub CamIdle\_Event (MethodName As String, Args() As Object) As Object  
>  Dim cp As JavaObject = hMap.RunMethod("getCameraPosition", Null)  
>  Dim t As JavaObject = cp.GetField("target")  
>  Dim lat As Double = t.GetField("latitude")  
>  Dim lon As Double = t.GetField("longitude")  
>  Dim z As Float = cp.GetField("zoom")  
>  If SubExists(mCallback, mEvent & "\_CameraIdle") Then CallSub3(mCallback, mEvent & "\_CameraIdle", lat, lon)  
>  Return Null  
> End Sub  
>   
> Private Sub NewLatLng(Lat As Double, Lon As Double) As JavaObject  
>  Dim ll As JavaObject  
>  ll.InitializeNewInstance("com.huawei.hms.maps.model.LatLng", Array(Lat, Lon))  
>  Return ll  
> End Sub  
>   
> Private Sub CamUpdate(Lat As Double, Lon As Double, Zoom As Float) As Object  
>  Dim f As JavaObject  
>  f.InitializeStatic("com.huawei.hms.maps.CameraUpdateFactory")  
>  Dim z As Float = Zoom  
>  Return f.RunMethod("newLatLngZoom", Array(NewLatLng(Lat, Lon), z))  
> End Sub  
>   
> Public Sub MoveCamera(Lat As Double, Lon As Double, Zoom As Float)  
>  If ready = False Then  
>  pLat = Lat : pLon = Lon : pZoom = Zoom : hasPending = True  
>  Return  
>  End If  
>  hMap.RunMethod("moveCamera", Array(CamUpdate(Lat, Lon, Zoom)))  
> End Sub  
>   
> Public Sub AnimateCamera(Lat As Double, Lon As Double, Zoom As Float)  
>  If ready = False Then Return  
>  hMap.RunMethod("animateCamera", Array(CamUpdate(Lat, Lon, Zoom)))  
> End Sub  
>   
> Public Sub AddMarker(Lat As Double, Lon As Double, Title As String) As JavaObject  
>  If ready = False Then Return Null  
>  Dim mo As JavaObject  
>  mo.InitializeNewInstance("com.huawei.hms.maps.model.MarkerOptions", Null)  
>  mo.RunMethod("position", Array(NewLatLng(Lat, Lon)))  
>  mo.RunMethod("title", Array(Title))  
>  Return hMap.RunMethod("addMarker", Array(mo))  
> End Sub  
>   
> Public Sub Clear  
>  If ready Then hMap.RunMethod("clear", Null)  
> End Sub  
>   
> Public Sub SetMapType(MapType As Int) '1=nor, 2=sat? (  
>  If ready Then hMap.RunMethod("setMapType", Array(MapType))  
> End Sub  
>   
> '  
> Public Sub OnStart  
>  If mapView.IsInitialized Then mapView.RunMethod("onStart", Null)  
> End Sub  
> Public Sub OnResume  
>  If mapView.IsInitialized Then mapView.RunMethod("onResume", Null)  
> End Sub  
> Public Sub OnPause  
>  If mapView.IsInitialized Then mapView.RunMethod("onPause", Null)  
> End Sub  
> Public Sub OnStop  
>  If mapView.IsInitialized Then mapView.RunMethod("onStop", Null)  
> End Sub  
> Public Sub OnDestroy  
>  If mapView.IsInitialized Then mapView.RunMethod("onDestroy", Null)  
> End Sub  
> Public Sub OnLowMemory  
>  If mapView.IsInitialized Then mapView.RunMethod("onLowMemory", Null)  
> End Sub

  
  
> AddApplicationText(  
> <meta-data android:name="com.huawei.hms.client.appid" android:value="appid=youxxxx"/>  
>   
> <activity  
>  android:name="com.huawei.hms.activity.BridgeActivity"  
>  android:configChanges="orientation|locale|layoutDirection|fontScale|screenSize|smallestScreenSize|screenLayout|uiMode"  
>  android:excludeFromRecents="true"  
>  android:exported="false"  
>  android:hardwareAccelerated="true"  
>  android:screenOrientation="behind"  
>  android:theme="@android:style/Theme.Translucent.NoTitleBar" >  
>  <meta-data  
>  android:name="hwc-theme"  
>  android:value="androidhwext:style/Theme.Emui.Translucent" />  
> </activity>  
>   
> <activity  
>  android:name="com.huawei.hms.activity.EnableServiceActivity"  
>  android:configChanges="orientation|keyboardHidden|screenSize|smallestScreenSize|screenLayout"  
>  android:exported="false" />  
> )