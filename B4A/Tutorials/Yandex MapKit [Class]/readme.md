### Yandex MapKit [Class] by Almora
### 12/13/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172813/)

\*\*No additional B4A library required – just JavaObject and the official Yandex MapKit SDK!\*\*  
  
A simple and flexible way to integrate the latest Yandex MapKit Mobile SDK 4.45.0 Lite into your Basic4Android (B4A) projects.  
  
This implementation uses B4A's built-in JavaObject feature. No additional B4A wrapper library is required!  
  
- Initialize Yandex MapKit SDK.  
- Display a Yandex map inside a B4A Panel.  
- Move the camera to any latitude and longitude.  
- Add multiple placemarks (markers) at different coordinates.  
- Customize marker icons and display titles.  
- Manage the map lifecycle with `OnStart` and `OnStop`.  
- Easily extend the class with additional MapKit features.  
   
Before you can use MapKit SDK in your application, you need the \*\*API key\*\*.  
  
1. Go to the [Developer Dashboard](<https://developer.tech.yandex.ru/services/>).  
2. \*\*Log in\*\* to your Yandex account or \*\*create\*\* a new one.  
3. Click \*\*Connect APIs\*\* and choose \*\*MapKit Mobile SDK\*\*.  
4. Enter information about yourself and your project, select a pricing plan, and click \*\*Continue\*\*.  
5. After your API key is successfully created, it will be available in the \*\*API Interfaces\*\* >> \*\*MapKit Mobile SDK\*\* tab.  
   
The class is designed to be extended. Additional MapKit functionality can be implemented without creating a separate B4A wrapper library.  
  
Future additions can include:  
- Polylines and polygons  
- Circle overlays  
- Placemark customization  
- Marker tap events  
- Map tap and long-press events  
- Camera position and movement listeners  
- Object collections and clustering  
  
  
  

```B4X
#Region  Project Attributes  
    #ApplicationLabel: B4A Example  
    #VersionCode: 1  
    #VersionName: v1  
    'SupportedOrientations possible values: unspecified, landscape or portrait.  
    #SupportedOrientations: unspecified  
    #CanInstallToExternalStorage: False  
#End Region  
  
#Region  Activity Attributes  
    #FullScreen: True  
    #IncludeTitle: True  
#End Region  
  
#AdditionalJar: androidx.core:core  
#AdditionalJar: maps.mobile-4.45.0-lite.aar  
  
Sub Process_Globals  
    'These global variables will be declared once when the application starts.  
    'These variables can be accessed from all modules.  
    Private xui As XUI  
End Sub  
  
Sub Globals  
    'These global variables will be redeclared each time the activity is created.  
    Private yandexMap1 As YandexMapKit  
    Private Panel1 As Panel  
End Sub  
  
Sub Activity_Create(FirstTime As Boolean)  
  
    Activity.LoadLayout("Layout")  
  
    yandexMap1.Initialize(Activity, Panel1, "API-KEY")  
   
    yandexMap1.Show  
    yandexMap1.MoveCamera(50.109229, 8.676381, 13)  
   
   
   
End Sub  
  
Sub Activity_Resume  
    yandexMap1.OnStart  
End Sub  
  
Sub Activity_Pause (UserClosed As Boolean)  
    yandexMap1.OnStop  
End Sub  
  
  
Sub Button1_Click  
    yandexMap1.AddPlacemark(50.109229, 8.676381, "B4A")  
   
  
End Sub
```

  
  
  
  
  
> Sub Class\_Globals  
>    
>  Private APIKey As String  
>  Private joFactory As JavaObject  
>  Private joMapKit As JavaObject  
>  Private joMapView As JavaObject  
>  Private joMapWindow As JavaObject  
>  Private joMap As JavaObject  
>  Private MapCreated As Boolean  
>  Private joPanel As JavaObject  
>  Private joContext As JavaObject  
>  Private joMapObjects As JavaObject  
> End Sub  
>   
>   
>   
> Public Sub Initialize(Act As Activity, Panel As Panel, Key As String)  
>   
>  Log("MAPKIT: Initialize")  
>    
>  APIKey = Key  
>   
>  joPanel = Panel  
>   
>  MapCreated = False  
>   
> End Sub  
>   
>   
> Public Sub Show  
>   
>  If MapCreated Then Return  
>   
>    
>  Try  
>    
>  joFactory.InitializeStatic("com.yandex.mapkit.MapKitFactory")  
>  joFactory.RunMethod("setApiKey", Array(APIKey))  
>    
>  Catch  
>  LogCause("API KEY", LastException)  
>  Return  
>  End Try  
>   
>  ' SDK INITIALIZE  
>  Try  
>  joContext.InitializeContext  
>  joFactory.RunMethod("initialize", Array(joContext))  
>    
>  Catch  
>  LogCause("INITIALIZE", LastException)  
>  Return  
>  End Try  
>   
>    
>  ' 3) MAPVIEW  
>  Try  
>  Dim realCtx As Object = joPanel.RunMethod("getContext", Null)  
>  joMapView.InitializeNewInstance("com.yandex.mapkit.mapview.MapView", Array(realCtx))  
>    
>  Catch  
>  LogCause("MAPVIEW", LastException)  
>  Return  
>  End Try  
>   
>  ' LayoutParams  
>  Try  
>  Dim lp As JavaObject  
>  lp.InitializeNewInstance("android.view.ViewGroup$LayoutParams", Array(-1, -1))  
>  joPanel.RunMethod("addView", Array(joMapView, lp))  
>    
>  Catch  
>  LogCause("ADDVIEW", LastException)  
>  Return  
>  End Try  
>   
>  ' MAP  
>  Try  
>  joMapWindow = joMapView.RunMethod("getMapWindow", Null)  
>  joMap = joMapWindow.RunMethod("getMap", Null)  
>    
>  Catch  
>  LogCause("GETMAP", LastException)  
>  Return  
>  End Try  
>    
>  joMapObjects = joMap.RunMethod("getMapObjects", Null)  
>  Log("MAPKIT: MAP OBJECTS READY")  
>   
>  MapCreated = True  
>   
> End Sub  
>   
> '  
> ' Cause  
> Private Sub LogCause(StepName As String, Ex As Exception)  
>  Log("MAPKIT ERROR [" & StepName & "]: " & Ex.Message)  
>  Dim e As JavaObject = Ex  
>  Dim cause As JavaObject  
>  Dim depth As Int = 0  
>  Do While depth < 6  
>  cause = e.RunMethod("getCause", Null)  
>  If cause.IsInitialized = False Then Exit  
>  Log("MAPKIT CAUSE" & (depth + 1) & ": " & cause)  
>  e = cause  
>  depth = depth + 1  
>  Loop  
> End Sub  
>   
>   
> Public Sub OnStart  
>   
>  If MapCreated = False Then Return  
>   
>  Try  
>  joMapKit = joFactory.RunMethod("getInstance", Null)  
>   
>  joMapKit.RunMethod("onStart", Null)  
>   
>  joMapView.RunMethod("onStart", Null)  
>   
>  Log("MAPKIT: ON START")  
>   
>  Catch  
>  Log("MAPKIT START ERROR: " & LastException.Message)  
>  End Try  
>   
> End Sub  
>   
> Public Sub OnStop  
>   
>  If MapCreated = False Then Return  
>   
>  Try  
>  joMapView.RunMethod("onStop", Null)  
>   
>  joMapKit.RunMethod("onStop", Null)  
>   
>  Log("MAPKIT: ON STOP")  
>   
>  Catch  
>  Log("MAPKIT STOP ERROR: " & LastException.Message)  
>  End Try  
>   
> End Sub  
>   
> Public Sub Destroy  
>   
>  If MapCreated = False Then Return  
>   
>  Try  
>  OnStop  
>   
>  joMapView.RunMethod("onDestroy", Null)  
>   
>  joPanel.RunMethod("removeView", Array(joMapView))  
>   
>  Log("MAPKIT: DESTROYED")  
>   
>  Catch  
>  Log("MAPKIT DESTROY ERROR: " & LastException.Message)  
>  End Try  
>   
>  MapCreated = False  
>   
> End Sub  
>   
>   
> Public Sub MoveCamera(Lat As Double, Lon As Double, Zoom As Float)  
>   
>  If MapCreated = False Then Return  
>   
>  Try  
>  Dim Point As JavaObject  
>  Point.InitializeNewInstance( \_  
>  "com.yandex.mapkit.geometry.Point", \_  
>  Array(Lat, Lon))  
>   
>  Dim Azimuth As Float = 0  
>  Dim Tilt As Float = 0  
>   
>  Dim CameraPosition As JavaObject  
>  CameraPosition.InitializeNewInstance( \_  
>  "com.yandex.mapkit.map.CameraPosition", \_  
>  Array(Point, Zoom, Azimuth, Tilt))  
>   
>  joMap.RunMethod("move", Array(CameraPosition))  
>   
>  Log("MAPKIT: CAMERA MOVED")  
>   
>  Catch  
>  Log("MAPKIT CAMERA ERROR: " & LastException.Message)  
>  End Try  
>   
> End Sub  
>   
>   
> Public Sub AddPlacemark(Lat As Double, Lon As Double, Title As String)  
>   
>  If MapCreated = False Then Return  
>   
>  Try  
>  Dim Point As JavaObject  
>  Point.InitializeNewInstance("com.yandex.mapkit.geometry.Point", \_  
>  Array(Lat, Lon))  
>   
>  Dim Ctx As JavaObject  
>  Ctx = joPanel.RunMethod("getContext", Null)  
>   
>  Dim Resources As JavaObject  
>  Resources = Ctx.RunMethod("getResources", Null)  
>   
>  Dim PackageName As String  
>  PackageName = Ctx.RunMethod("getPackageName", Null)  
>   
>  Dim ResourceID As Int  
>  ResourceID = Resources.RunMethod("getIdentifier", \_  
>  Array("icon", "drawable", PackageName))  
>   
>  If ResourceID = 0 Then Return  
>   
>  Dim ImageProvider As JavaObject  
>  ImageProvider.InitializeStatic("com.yandex.runtime.image.ImageProvider")  
>   
>  Dim Provider As Object  
>  Provider = ImageProvider.RunMethod("fromResource", \_  
>  Array(Ctx, ResourceID))  
>   
>  Dim Placemark As JavaObject  
>  Placemark = joMapObjects.RunMethod("addPlacemark", Null)  
>   
>  Placemark.RunMethod("setGeometry", Array(Point))  
>  Placemark.RunMethod("setIcon", Array(Provider))  
>   
>  Dim IconStyle As JavaObject  
>  IconStyle.InitializeNewInstance("com.yandex.mapkit.map.IconStyle", Null)  
>   
>  Dim Scale As Float = 0.5  
>  IconStyle.RunMethod("setScale", Array(Scale))  
>   
>  Placemark.RunMethod("setIconStyle", Array(IconStyle))  
>  Placemark.RunMethod("setText", Array(Title))  
>   
>  Log("MAPKIT: PLACEMARK ADDED: " & Title)  
>   
>  Catch  
>  Log("MAPKIT PLACEMARK ERROR: " & LastException.Message)  
>  End Try  
>   
> End Sub

  
  
> AddPermission(android.permission.INTERNET)  
> AddPermission(android.permission.ACCESS\_NETWORK\_STATE)  
> AddPermission(android.permission.ACCESS\_FINE\_LOCATION)  
> AddPermission(android.permission.ACCESS\_COARSE\_LOCATION)  
> CreateResourceFromFile(Macro, Core.NetworkClearText)  
>   
> AddApplicationText(  
> <meta-data  
>  android:name="com.yandex.mapkit.ApiKey"  
>  android:value="API-KEY" />  
> )