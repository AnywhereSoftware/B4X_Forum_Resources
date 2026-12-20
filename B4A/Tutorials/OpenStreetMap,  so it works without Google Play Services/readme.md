### OpenStreetMap,  so it works without Google Play Services. by Situ LLC
### 12/18/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172845/)

**Rute · GPS Routing Module**  
  
An application developed in B4A to display a map, save destinations, and calculate driving routes from the user’s current location. Version 2.0 uses OSMDroid with OpenStreetMap, so it works without Google Play Services.  
  
Users add destinations with a long press; these are stored locally in JSON format and restored when the app is reopened. When a destination is selected, the module obtains the user’s location via GPS, calculates the route with OpenRouteService, and displays the estimated distance and travel time to arrival.  
  

- OpenStreetMap map centered on Costa Rica at startup (zoom 7).
- Long-press to add destinations, without requiring Google Play Services.
- Destinations saved on the phone: pins are restored after closing and reopening the app.
- Destination counter in the header.
- Spanish-language buttons: Iniciar ruta (Start route), Finalizar ruta (Finish route), and Borrar lugares (Clear places).
- Route drawn in blue/cyan with OSMDroid.
- Working OpenRouteService routing and GPS.

```B4X
#  
#Region Project Attributes  
    #ApplicationLabel: Ruta Cercana · GNSS  
    #VersionCode: 6  
    #VersionName: 1.5  
    #SupportedOrientations: portrait  
    #CanInstallToExternalStorage: False  
    #EdgeToEdgeOldDevices: True  
    #R8Optimizer: false  
#End Region  
  
#Region Activity Attributes  
    #FullScreen: False  
    #IncludeTitle: False  
#End Region  
  
#AdditionalJar: interpolator-1.0.0.aar  
#AdditionalJar: tracing-1.1.0.aar  
  
Sub Process_Globals  
    ' GPSGNSS usa GNSS en Android moderno y GPS como respaldo.  
    Private GNSS1 As GPSGNSS  
    Private Const DEG_TO_RAD As Double = 0.0174532925199433  
    Private Const PI As Double = 3.141592653589793  
    Private Const EULER As Double = 2.718281828459045  
    Private Const EARTH_RADIUS_M As Double = 6371000.0  
    Private Const OPENROUTESERVICE_URL As String = "https://api.heigit.org/openrouteservice/v2/directions/driving-car/geojson"  
    Private Const OPENROUTESERVICE_API_KEY As String = "5b3ce3597851110001cf6248393585d91fd24239b7052539d6d17a93"  
End Sub  
  
Sub Globals  
    Private ime As IME  
    Private xui As XUI  
    Private Root As B4XView  
    Private rp As RuntimePermissions  
    Private osmMap As MapView  
    Private mapEvents As MapEventsOverlay  
    Private currentMarker As Marker  
    Private line As Polyline  
    Private pointMarkers As List  
    Private puntos As List  
    Private mapReady As Boolean  
    Private tracking As Boolean  
    Private hasFix As Boolean  
    Private lastLat As Double  
    Private lastLon As Double  
    Private lastPrecision As Double  
    Private lastPrecisionValid As Boolean  
    Private nearestDistance As Double  
    Private nearestIndex As Int  
    Private satCount As Int  
    Private tmrRefresh As Timer  
    Private pendingFix As Boolean  
    Private pendingLat As Double  
    Private pendingLon As Double  
    Private pendingAccuracy As Double  
    Private pendingAccuracyValid As Boolean  
    Private pendingProvider As String  
    Private routeBusy As Boolean  
    Private routeShown As Boolean  
    Private destinationIndex As Int = -1  
    Private hasOrigin As Boolean  
    Private originLat As Double  
    Private originLon As Double  
    Private originMarker As Marker  
    Private trackLine As Polyline  
    Private trackPoints As ListOfGeoPoints  
    Private trackLastLat As Double  
    Private trackLastLon As Double  
    Private hasTrackLast As Boolean  
    Private routeGeom As ListOfGeoPoints  
    Private routeCum As List  
    Private routeGeomLength As Double  
    Private routeProgressMeters As Double  
    Private routeRetryAfter As Long  
    Private routeDistanceMeters As Double  
    Private routeDurationSeconds As Double  
    Private topCard As Panel  
    Private lblTitle As Label  
    Private lblSubtitle As Label  
    Private lblCount As Label  
    Private lblSats As Label  
    Private bottomCard As Panel  
    Private lblKicker As Label  
    Private lblNearest As Label  
    Private lblDistance As Label  
    Private lblRoute As Label  
    Private lblMeta As Label  
    Private lblAttribution As Label  
    Private btnLocate As Button  
    Private cbDestino As B4XComboBox  
    Private destCard As Panel  
    Private lblDestino As Label  
    Private iconPinRojo As Bitmap  
    Private iconPinSeleccionado As Bitmap  
    Private iconUbicacion As Bitmap  
    Private iconOrigen As Bitmap  
    Private actualizandoCombo As Boolean  
    Private hasManualDest As Boolean  
    Private manualDestIndex As Int  
    Private Const DEFAULT_GEOFENCE_RADIUS As Double = 150.0  
    Private geofenceRadius As Double = DEFAULT_GEOFENCE_RADIUS  
    Private geofenceInside As Boolean  
    Private geofenceInitialized As Boolean  
    Private geofenceEvents As List  
    Private geofenceLastText As String  
    Private lblGeofence As Label  
    Private btnRadio As Button  
End Sub  
  
Sub Activity_Create(FirstTime As Boolean)  
    If FirstTime Then  
        GNSS1.Initialize("GNSS")  
        tmrRefresh.Initialize("tmrRefresh", 1000)  
    End If  
    ime.Initialize("ime")  
    Root = xui.CreatePanel("")  
    Dim Content As Rect = ime.GetContentRect  
    Activity.AddView(Root, Content.Left, Content.Top, Content.Width, Content.Height)  
    ime.UpdatePercentageReference(Root.Width, Root.Height)  
    Activity.Color = Colors.RGB(242, 246, 252)  
    puntos.Initialize  
    pointMarkers.Initialize  
    geofenceEvents.Initialize  
    CargarEventosGeocerca  
    CreateMapView  
    CreateUi  
    CargarPuntos  
    tmrRefresh.Enabled = True  
    CallSubDelayed(Me, "SolicitarUbicacion")  
End Sub  
  
Private Sub CreateMapView  
    ' Mapa libre OpenStreetMap: no depende de Google Play Services.  
    osmMap.Initialize(Me, "OsmMap")  
    Dim tiles As XYTileSource  
    tiles.Initialize2("OpenStreetMap", 0, 19, 256, ".png", Array As String("https://tile.openstreetmap.org/"), "© OpenStreetMap contributors")  
    osmMap.TileSource = tiles  
    osmMap.UseDataConnection = True  
    osmMap.MultiTouchControls = True  
    osmMap.MaxZoomLevel = 19  
    osmMap.MinZoomLevel = 3  
    Root.AddView(osmMap.RootView, 0, 0, Root.Width, Root.Height)  
    osmMap.SetLayout(0, 0, Root.Width, Root.Height)  
    mapEvents.Initialize(osmMap)  
    osmMap.Overlays.Add(mapEvents)  
    CrearIconos  
  
    currentMarker.Initialize(osmMap)  
    currentMarker.SetIcon2(iconUbicacion)  
    currentMarker.SetAnchor(0.5, 0.5)  
    currentMarker.SetTitle("Mi ubicación")  
    currentMarker.SetSnippet("Posición actual GNSS/GPS")  
    currentMarker.SetVisible(False)  
    osmMap.Overlays.Add(currentMarker)  
  
    originMarker.Initialize(osmMap)  
    originMarker.SetIcon2(iconOrigen)  
    originMarker.SetAnchor(0.5, 0.5)  
    originMarker.SetTitle("Origen")  
    originMarker.SetSnippet("Punto de partida del avance")  
    originMarker.SetVisible(False)  
    osmMap.Overlays.Add(originMarker)  
End Sub  
  
Private Sub CrearIconos  
    ' Iconos compactos estilo Google Maps: pines pequeños y puntos de ubicación.  
    iconPinRojo = CrearPin(Colors.RGB(234, 67, 53), 18dip, 26dip)  
    iconPinSeleccionado = CrearPin(Colors.RGB(8, 145, 178), 18dip, 26dip)  
    iconUbicacion = CrearPunto(Colors.RGB(26, 115, 232), 18dip)  
    iconOrigen = CrearPunto(Colors.RGB(52, 168, 83), 16dip)  
End Sub  
  
Private Sub CrearPin(Fill As Int, W As Int, H As Int) As Bitmap  
    Dim b As Bitmap  
    b.InitializeMutable(W, H)  
    Dim cv As Canvas  
    cv.Initialize2(b)  
    Dim cx As Double = W / 2.0  
    Dim radio As Double = W / 2.0 - 2.0  
    Dim cy As Double = radio + 1.5  
    Dim tipY As Double = H - 1.0  
    Dim i As Int  
    For i = 0 To 20  
        Dim yy As Double = cy + (tipY - cy) * i / 20.0  
        Dim rr As Double = (radio + 1.0) * (tipY - yy) / (tipY - cy)  
        cv.DrawCircle(cx, yy, rr, Colors.RGB(154, 38, 34), True, 0)  
    Next  
    For i = 0 To 20  
        Dim yy2 As Double = cy + (tipY - cy) * i / 20.0  
        Dim rr2 As Double = radio * (tipY - yy2) / (tipY - cy)  
        cv.DrawCircle(cx, yy2, rr2, Fill, True, 0)  
    Next  
    cv.DrawCircle(cx, cy, radio * 0.40, Colors.White, True, 0)  
    Return b  
End Sub  
  
Private Sub CrearPunto(Fill As Int, Size As Int) As Bitmap  
    Dim b As Bitmap  
    b.InitializeMutable(Size, Size)  
    Dim cv As Canvas  
    cv.Initialize2(b)  
    Dim c As Double = Size / 2.0  
    cv.DrawCircle(c, c, c - 0.5, Colors.RGB(55, 70, 85), True, 0)  
    cv.DrawCircle(c, c, c - 1.6, Colors.White, True, 0)  
    cv.DrawCircle(c, c, c - 3.0, Fill, True, 0)  
    Return b  
End Sub  
  
Private Sub CreateUi  
    ' Cabecera flotante  
    topCard.Initialize("")  
    Dim topView As B4XView = topCard  
    topView.SetColorAndBorder(Colors.RGB(7, 24, 39), 1dip, Colors.RGB(35, 85, 112), 18dip)  
    Root.AddView(topCard, 10dip, 10dip, Root.Width - 20dip, 80dip)  
  
    lblTitle.Initialize("")  
    lblTitle.Text = "Ruta Cercana"  
    lblTitle.TextSize = 21  
    lblTitle.TextColor = Colors.White  
    lblTitle.Typeface = Typeface.DEFAULT_BOLD  
    lblTitle.Gravity = Gravity.CENTER_VERTICAL  
    topCard.AddView(lblTitle, 18dip, 8dip, 300dip, 35dip)  
  
    lblSubtitle.Initialize("")  
    lblSubtitle.Text = "GNSS + GPS · Actualización cada 1 s"  
    lblSubtitle.TextSize = 11  
    lblSubtitle.TextColor = Colors.RGB(141, 211, 226)  
    lblSubtitle.Gravity = Gravity.CENTER_VERTICAL  
    topCard.AddView(lblSubtitle, 19dip, 43dip, topCard.Width - 150dip, 25dip)  
  
    lblCount.Initialize("")  
    lblCount.Text = "0 puntos"  
    lblCount.TextSize = 11  
    lblCount.TextColor = Colors.RGB(184, 242, 74)  
    lblCount.Gravity = Gravity.CENTER  
    lblCount.Typeface = Typeface.DEFAULT_BOLD  
    topCard.AddView(lblCount, topCard.Width - 124dip, 11dip, 108dip, 25dip)  
  
    lblSats.Initialize("")  
    lblSats.Text = "Satélites: –"  
    lblSats.TextSize = 9  
    lblSats.TextColor = Colors.RGB(158, 186, 207)  
    lblSats.Gravity = Gravity.CENTER  
    topCard.AddView(lblSats, topCard.Width - 140dip, 40dip, 124dip, 22dip)  
  
    ' Selector de destino: inicia con el más cercano y permite cambiarlo.  
    destCard.Initialize("")  
    Dim destView As B4XView = destCard  
    destView.SetColorAndBorder(Colors.White, 1dip, Colors.RGB(225, 232, 242), 16dip)  
    Root.AddView(destCard, 10dip, 100dip, Root.Width - 20dip, 54dip)  
  
    lblDestino.Initialize("")  
    lblDestino.Text = "DESTINO"  
    lblDestino.TextSize = 10  
    lblDestino.TextColor = Colors.RGB(8, 145, 178)  
    lblDestino.Typeface = Typeface.DEFAULT_BOLD  
    lblDestino.Gravity = Gravity.CENTER_VERTICAL  
    destCard.AddView(lblDestino, 16dip, 8dip, 78dip, 38dip)  
  
    Dim comboBase As B4XView = xui.CreatePanel("")  
    destCard.AddView(comboBase, 96dip, 6dip, destCard.Width - 110dip, 42dip)  
    Dim comboFont As Label  
    comboFont.Initialize("")  
    comboFont.TextSize = 14  
    cbDestino.Initialize(Me, "cbDestino")  
    cbDestino.DesignerCreateView(comboBase, comboFont, Null)  
    cbDestino.cmbBox.TextSize = 14  
    cbDestino.cmbBox.TextColor = Colors.RGB(15, 41, 64)  
    cbDestino.cmbBox.DropdownBackgroundColor = Colors.White  
    cbDestino.cmbBox.DropdownTextColor = Colors.RGB(15, 41, 64)  
  
    ' Tarjeta inferior con el resultado  
    bottomCard.Initialize("")  
    Dim bottomView As B4XView = bottomCard  
    bottomView.SetColorAndBorder(Colors.White, 1dip, Colors.RGB(225, 232, 242), 18dip)  
    Root.AddView(bottomCard, 10dip, Root.Height - 261dip, Root.Width - 20dip, 246dip)  
  
    lblKicker.Initialize("")  
    lblKicker.Text = "PUNTO MÁS CERCANO"  
    lblKicker.TextSize = 10  
    lblKicker.TextColor = Colors.RGB(8, 145, 178)  
    lblKicker.Typeface = Typeface.DEFAULT_BOLD  
    bottomCard.AddView(lblKicker, 18dip, 12dip, bottomCard.Width - 180dip, 22dip)  
  
    lblNearest.Initialize("")  
    lblNearest.Text = "Buscando ubicación…"  
    lblNearest.TextSize = 20  
    lblNearest.TextColor = Colors.RGB(15, 41, 64)  
    lblNearest.Typeface = Typeface.DEFAULT_BOLD  
    lblNearest.Gravity = Gravity.CENTER_VERTICAL  
    bottomCard.AddView(lblNearest, 18dip, 31dip, bottomCard.Width - 178dip, 36dip)  
  
    lblDistance.Initialize("")  
    lblDistance.Text = "–"  
    lblDistance.TextSize = 23  
    lblDistance.TextColor = Colors.RGB(8, 145, 178)  
    lblDistance.Typeface = Typeface.DEFAULT_BOLD  
    lblDistance.Gravity = Gravity.CENTER_VERTICAL  
    bottomCard.AddView(lblDistance, 18dip, 65dip, bottomCard.Width - 178dip, 38dip)  
  
    lblRoute.Initialize("")  
    lblRoute.Text = "Ruta por carretera: pendiente de ubicación."  
    lblRoute.TextSize = 12  
    lblRoute.TextColor = Colors.RGB(8, 120, 145)  
    lblRoute.Typeface = Typeface.DEFAULT_BOLD  
    lblRoute.Gravity = Gravity.CENTER_VERTICAL  
    bottomCard.AddView(lblRoute, 18dip, 103dip, bottomCard.Width - 178dip, 26dip)  
  
    lblMeta.Initialize("")  
    lblMeta.Text = "Mantén la ubicación activada y espera la señal GNSS/GPS."  
    lblMeta.TextSize = 11  
    lblMeta.TextColor = Colors.RGB(70, 90, 110)  
    lblMeta.Gravity = Gravity.CENTER_VERTICAL  
    bottomCard.AddView(lblMeta, 18dip, 129dip, bottomCard.Width - 178dip, 25dip)  
  
    btnLocate.Initialize("btnLocate")  
    btnLocate.Text = "Ubicar"  
    btnLocate.TextSize = 13  
    btnLocate.TextColor = Colors.White  
    btnLocate.Typeface = Typeface.DEFAULT_BOLD  
    btnLocate.Color = Colors.RGB(8, 145, 178)  
    bottomCard.AddView(btnLocate, bottomCard.Width - 146dip, 58dip, 128dip, 46dip)  
  
    btnRadio.Initialize("btnRadio")  
    btnRadio.Text = "Radio 150 m"  
    btnRadio.TextSize = 10.5  
    btnRadio.TextColor = Colors.RGB(15, 41, 64)  
    btnRadio.Typeface = Typeface.DEFAULT_BOLD  
    btnRadio.Color = Colors.RGB(229, 236, 246)  
    bottomCard.AddView(btnRadio, bottomCard.Width - 146dip, 111dip, 128dip, 36dip)  
  
    lblGeofence.Initialize("lblGeofence")  
    lblGeofence.Text = "Geocerca 150 m: esperando ubicación…"  
    lblGeofence.TextSize = 10.5  
    lblGeofence.TextColor = Colors.RGB(70, 90, 110)  
    lblGeofence.Typeface = Typeface.DEFAULT_BOLD  
    lblGeofence.Gravity = Gravity.CENTER_VERTICAL  
    bottomCard.AddView(lblGeofence, 18dip, 154dip, bottomCard.Width - 36dip, 30dip)  
  
    lblAttribution.Initialize("")  
    lblAttribution.Text = "Tiempo ORS: estimación de manejo continuo sin tráfico, fronteras ni descansos." & CRLF & "Mapa: © OpenStreetMap · Cálculo local Haversine"  
    lblAttribution.TextSize = 9  
    lblAttribution.TextColor = Colors.RGB(120, 135, 150)  
    lblAttribution.Gravity = Gravity.CENTER_VERTICAL  
    bottomCard.AddView(lblAttribution, 18dip, 190dip, bottomCard.Width - 36dip, 43dip)  
End Sub  
  
Private Sub CargarPuntos  
    Try  
        Dim parser As JSONParser  
        parser.Initialize(File.ReadString(File.DirAssets, "posiciones.json"))  
        Dim lista As List = parser.NextArray  
        puntos.Initialize  
        For Each item As Map In lista  
            Dim lat As Double = item.Get("lat")  
            Dim lon As Double = item.Get("lon")  
            Dim nombre As String = item.Get("nombre")  
            Dim p As Map  
            p.Initialize  
            p.Put("nombre", nombre)  
            p.Put("lat", lat)  
            p.Put("lon", lon)  
            puntos.Add(p)  
        Next  
        Dim nombres As List  
        nombres.Initialize  
        For Each p As Map In puntos  
            nombres.Add(p.Get("nombre"))  
        Next  
        actualizandoCombo = True  
        cbDestino.SetItems(nombres)  
        actualizandoCombo = False  
        lblCount.Text = puntos.Size & " puntos"  
        Log("Ruta Cercana: " & puntos.Size & " posiciones cargadas.")  
    Catch  
        puntos.Initialize  
        lblCount.Text = "0 puntos"  
        lblNearest.Text = "No se pudo leer la lista"  
        lblMeta.Text = "Revisa Files/posiciones.json."  
        Log("Error cargando posiciones.json: " & LastException)  
    End Try  
End Sub  
  
Private Sub CrearMarcadores  
    For Each p As Map In puntos  
        Dim m As Marker  
        m.Initialize(osmMap)  
        m.SetIcon2(iconPinRojo)  
        m.SetAnchor(0.5, 1.0)  
        m.SetPosition2(p.Get("lat"), p.Get("lon"))  
        m.SetTitle(p.Get("nombre"))  
        m.SetSnippet("Punto de la lista")  
        osmMap.Overlays.Add(m)  
        pointMarkers.Add(m)  
    Next  
    End Sub  
  
Private Sub ResaltarDestino(Index As Int)  
    If pointMarkers.IsInitialized = False Then Return  
    For i = 0 To pointMarkers.Size - 1  
        Dim m As Marker = pointMarkers.Get(i)  
        If i = Index Then  
            m.SetIcon2(iconPinSeleccionado)  
        Else  
            m.SetIcon2(iconPinRojo)  
        End If  
        m.SetAnchor(0.5, 1.0)  
    Next  
End Sub  
  
Private Sub SeleccionarCombo(Index As Int)  
    If puntos.IsInitialized = False Or Index < 0 Or Index >= puntos.Size Then Return  
    actualizandoCombo = True  
    cbDestino.SelectedIndex = Index  
    actualizandoCombo = False  
End Sub  
  
Private Sub OsmMap_MapViewReady  
    mapReady = True  
    CrearMarcadores  
    osmMap.Zoom = 7  
    osmMap.MapController.SetCenter(9.7489, -83.7534)  
    Log("Ruta Cercana: mapa listo.")  
End Sub  
  
Private Sub DistanciaHaversine(Lat1 As Double, Lon1 As Double, Lat2 As Double, Lon2 As Double) As Double  
    Dim phi1 As Double = Lat1 * DEG_TO_RAD  
    Dim phi2 As Double = Lat2 * DEG_TO_RAD  
    Dim dphi As Double = (Lat2 - Lat1) * DEG_TO_RAD  
    Dim dlambda As Double = (Lon2 - Lon1) * DEG_TO_RAD  
    Dim s1 As Double = Sin(dphi / 2)  
    Dim s2 As Double = Sin(dlambda / 2)  
    Dim a As Double = s1 * s1 + Cos(phi1) * Cos(phi2) * s2 * s2  
    If a > 1 Then a = 1  
    Dim c As Double = 2 * ATan2(Sqrt(a), Sqrt(1 - a))  
    Return EARTH_RADIUS_M * c  
End Sub  
  
Private Sub BuscarMasCercano(Lat As Double, Lon As Double) As Int  
    Dim best As Int = 0  
    Dim bestDist As Double = -1  
    For i = 0 To puntos.Size - 1  
        Dim p As Map = puntos.Get(i)  
        Dim d As Double = DistanciaHaversine(Lat, Lon, p.Get("lat"), p.Get("lon"))  
        If bestDist < 0 Or d < bestDist Then  
            bestDist = d  
            best = i  
        End If  
    Next  
    nearestIndex = best  
    nearestDistance = bestDist  
    Return best  
End Sub  
  
Private Sub ProcessarUbicacion(Lat As Double, Lon As Double, Precision As Double, TienePrecision As Boolean, Proveedor As String)  
    lastLat = Lat  
    lastLon = Lon  
    lastPrecision = Precision  
    lastPrecisionValid = TienePrecision  
    hasFix = True  
    currentMarker.SetPosition2(Lat, Lon)  
    currentMarker.SetVisible(True)  
    If puntos.Size = 0 Then  
        lblMeta.Text = "No hay posiciones en la lista."  
        Return  
    End If  
    If hasOrigin = False Then  
        ' Si el usuario escogió uno en el desplegable, respetarlo; si no, buscar el más cercano.  
        If hasManualDest Then  
            nearestIndex = manualDestIndex  
            Dim seleccionado As Map = puntos.Get(nearestIndex)  
            nearestDistance = DistanciaHaversine(Lat, Lon, seleccionado.Get("lat"), seleccionado.Get("lon"))  
        Else  
            BuscarMasCercano(Lat, Lon)  
            lblKicker.Text = "PUNTO MÁS CERCANO"  
        End If  
        Dim p As Map = puntos.Get(nearestIndex)  
        lblNearest.Text = p.Get("nombre")  
        lblDistance.Text = FormatoDistancia(nearestDistance)  
        SeleccionarCombo(nearestIndex)  
        IniciarTrayecto(Lat, Lon)  
    Else  
        AgregarPuntoRecorrido(Lat, Lon)  
        If routeShown Then  
            ActualizarAvance(Lat, Lon)  
        Else If routeBusy = False And DateTime.Now >= routeRetryAfter Then  
            lblRoute.Text = "Reintentando ruta por carretera…"  
            routeBusy = True  
            Dim p2 As Map = puntos.Get(destinationIndex)  
            SolicitarRuta(originLat, originLon, p2.Get("lat"), p2.Get("lon"))  
        End If  
    End If  
    EvaluarGeocerca(Lat, Lon, Precision, TienePrecision)  
    Log("Ruta Cercana [" & Proveedor & "]: " & NumberFormat2(Lat, 1, 5, 5, False) & "," & NumberFormat2(Lon, 1, 5, 5, False) & " · precisión ±" & Round(Precision) & " m")  
End Sub  
  
Private Sub IniciarTrayecto(Lat As Double, Lon As Double)  
    originLat = Lat  
    originLon = Lon  
    hasOrigin = True  
    destinationIndex = nearestIndex  
    geofenceInitialized = False  
    geofenceInside = False  
    geofenceLastText = ""  
    lblGeofence.Text = "Geocerca " & FormatoRadio(geofenceRadius) & ": evaluando…"  
    lblGeofence.TextColor = Colors.RGB(70, 90, 110)  
    ResaltarDestino(destinationIndex)  
    routeShown = False  
    routeProgressMeters = 0  
    routeGeomLength = 0  
    routeDistanceMeters = 0  
    routeDurationSeconds = 0  
    routeRetryAfter = 0  
    routeGeom = Null  
    routeCum = Null  
    originMarker.SetPosition2(Lat, Lon)  
    originMarker.SetVisible(True)  
  
    ' Huella del avance desde el origen (naranja) y marcador de partida.  
    trackPoints.Initialize  
    Dim originPoint As GeoPoint  
    originPoint.Initialize(Lat, Lon)  
    trackPoints.Add(originPoint)  
    If trackLine.IsInitialized = False Then  
        trackLine.Initialize(osmMap)  
        trackLine.OutlinePaint.SetColor(Colors.RGB(234, 88, 12))  
        trackLine.OutlinePaint.SetStrokeWidth(7dip)  
        osmMap.Overlays.Add(trackLine)  
    Else  
        trackLine.SetVisible(True)  
    End If  
    trackLine.SetPoints(trackPoints)  
    trackLastLat = Lat  
    trackLastLon = Lon  
    hasTrackLast = True  
    If line.IsInitialized Then line.SetVisible(False)  
    lblRoute.Text = "Calculando ruta desde el origen…"  
    lblMeta.Text = "Avance: 0% · 0 m recorridos · origen fijado"  
    Dim destino As Map = puntos.Get(destinationIndex)  
    routeBusy = True  
    Log("Ruta Cercana: nuevo trayecto desde origen -> " & destino.Get("nombre"))  
    SolicitarRuta(originLat, originLon, destino.Get("lat"), destino.Get("lon"))  
End Sub  
  
Private Sub AgregarPuntoRecorrido(Lat As Double, Lon As Double)  
    If hasTrackLast = False Or trackPoints.IsInitialized = False Then Return  
    Dim moved As Double = DistanciaHaversine(trackLastLat, trackLastLon, Lat, Lon)  
    If moved < 10 Then Return  
    Dim gp As GeoPoint  
    gp.Initialize(Lat, Lon)  
    trackPoints.Add(gp)  
    trackLastLat = Lat  
    trackLastLon = Lon  
    trackLine.SetPoints(trackPoints)  
    trackLine.SetVisible(True)  
End Sub  
  
Private Sub ActualizarAvance(Lat As Double, Lon As Double)  
    If routeShown = False Or routeGeom.IsInitialized = False Or routeCum.IsInitialized = False Then Return  
    If routeGeom.Size < 2 Or routeGeomLength <= 0 Then Return  
    Dim latScale As Double = 111320.0  
    Dim lonScale As Double = 111320.0 * Cos(Lat * DEG_TO_RAD)  
    Dim bestD2 As Double = 1.0E+30  
    Dim bestAlong As Double = 0  
    Dim n As Int = routeGeom.Size  
    For i = 0 To n - 2  
        Dim a As GeoPoint = routeGeom.GetAt(i)  
        Dim b As GeoPoint = routeGeom.GetAt(i + 1)  
        Dim ax As Double = (a.GetLongitude() - Lon) * lonScale  
        Dim ay As Double = (a.GetLatitude() - Lat) * latScale  
        Dim bx As Double = (b.GetLongitude() - Lon) * lonScale  
        Dim by As Double = (b.GetLatitude() - Lat) * latScale  
        Dim dx As Double = bx - ax  
        Dim dy As Double = by - ay  
        Dim seg2 As Double = dx * dx + dy * dy  
        Dim t As Double = 0  
        If seg2 > 0 Then  
            t = -(ax * dx + ay * dy) / seg2  
            If t < 0 Then t = 0  
            If t > 1 Then t = 1  
        End If  
        Dim px As Double = ax + t * dx  
        Dim py As Double = ay + t * dy  
        Dim d2 As Double = px * px + py * py  
        If d2 < bestD2 Then  
            bestD2 = d2  
            Dim cumA As Double = routeCum.Get(i)  
            Dim cumB As Double = routeCum.Get(i + 1)  
            bestAlong = cumA + t * (cumB - cumA)  
        End If  
    Next  
    Dim fraccion As Double = Max(0, Min(1, bestAlong / routeGeomLength))  
    ' La polilínea se simplificó; se escala al total oficial de ORS para mostrar distancias coherentes.  
    routeProgressMeters = routeDistanceMeters * fraccion  
    Dim pct As Int = Min(100, Max(0, Round(fraccion * 100)))  
    Dim restante As Double = Max(0, routeDistanceMeters - routeProgressMeters)  
    Dim restanteSeg As Double = 0  
    If routeDistanceMeters > 0 Then restanteSeg = routeDurationSeconds * restante / routeDistanceMeters  
    Dim desvio As Double = Sqrt(bestD2)  
    If pct >= 100 Or restante <= 20 Then  
        lblRoute.Text = "Destino alcanzado · ruta completada"  
    Else  
        lblRoute.Text = "Restan: " & FormatoDistancia(restante) & " · ≈ " & FormatoDuracion(restanteSeg)  
    End If  
    Dim detalle As String = "Avance: " & pct & "% · " & FormatoDistancia(routeProgressMeters) & " recorridos"  
    If desvio > 100 Then detalle = detalle & " · desvío " & FormatoDistancia(desvio)  
    lblMeta.Text = detalle  
End Sub  
  
Private Sub SolicitarRuta(StartLat As Double, StartLon As Double, EndLat As Double, EndLon As Double)  
    Dim originCoordinates As List  
    originCoordinates.Initialize  
    originCoordinates.Add(StartLon)  
    originCoordinates.Add(StartLat)  
    Dim destinationCoordinates As List  
    destinationCoordinates.Initialize  
    destinationCoordinates.Add(EndLon)  
    destinationCoordinates.Add(EndLat)  
    Dim coordinates As List  
    coordinates.Initialize  
    coordinates.Add(originCoordinates)  
    coordinates.Add(destinationCoordinates)  
    Dim requestData As Map  
    requestData.Initialize  
    requestData.Put("coordinates", coordinates)  
    Dim generator As JSONGenerator  
    generator.Initialize(requestData)  
  
    Dim job As HttpJob  
    job.Initialize("RouteRequest", Me)  
    job.PostString(OPENROUTESERVICE_URL, generator.ToString)  
    job.GetRequest.SetContentType("application/json; charset=utf-8")  
    job.GetRequest.SetHeader("Accept", "application/geo+json")  
    job.GetRequest.SetHeader("Authorization", OPENROUTESERVICE_API_KEY)  
    Wait For (job) JobDone(job As HttpJob)  
    Dim routeOk As Boolean = False  
    If job.Success Then  
        routeOk = ProcessarRespuestaRuta(job.GetString)  
    Else  
        Log("Ruta Cercana: falló solicitud ORS: " & job.ErrorMessage)  
    End If  
    job.Release  
    routeBusy = False  
    If routeOk Then  
        routeRetryAfter = 0  
        ActualizarAvance(lastLat, lastLon)  
    Else  
        lblRoute.Text = "Ruta por carretera no disponible."  
        routeShown = False  
        routeRetryAfter = DateTime.Now + 10000  
    End If  
End Sub  
  
Private Sub ProcessarRespuestaRuta(Texto As String) As Boolean  
    Try  
        Dim parser As JSONParser  
        parser.Initialize(Texto)  
        Dim response As Map = parser.NextObject  
        Dim features As List = response.Get("features")  
        If features.IsInitialized = False Or features.Size = 0 Then Return False  
        Dim feature As Map = features.Get(0)  
        Dim geometry As Map = feature.Get("geometry")  
        Dim coords As List = geometry.Get("coordinates")  
        Dim puntosRuta As ListOfGeoPoints  
        puntosRuta.Initialize  
        Dim paso As Int = Max(1, coords.Size / 5000)  
        For idx = 0 To coords.Size - 1  
            If (idx Mod paso) = 0 Or idx = coords.Size - 1 Then  
                Dim c As List = coords.Get(idx)  
                If c.Size < 2 Then Continue  
                Dim gp As GeoPoint  
                gp.Initialize(c.Get(1), c.Get(0))  
                puntosRuta.Add(gp)  
            End If  
        Next  
        If puntosRuta.Size < 2 Then Return False  
        If line.IsInitialized = False Then  
            line.Initialize(osmMap)  
            line.OutlinePaint.SetColor(Colors.RGB(0, 145, 205))  
            line.OutlinePaint.SetStrokeWidth(6dip)  
            osmMap.Overlays.Add(line)  
        End If  
        line.SetPoints(puntosRuta)  
        line.SetVisible(True)  
        routeShown = True  
        routeGeom = puntosRuta  
        routeCum.Initialize  
        routeCum.Add(0.0)  
        routeGeomLength = 0  
        For gi = 1 To puntosRuta.Size - 1  
            Dim a As GeoPoint = puntosRuta.GetAt(gi - 1)  
            Dim b As GeoPoint = puntosRuta.GetAt(gi)  
            routeGeomLength = routeGeomLength + DistanciaHaversine(a.GetLatitude(), a.GetLongitude(), b.GetLatitude(), b.GetLongitude())  
            routeCum.Add(routeGeomLength)  
        Next  
        ' La huella naranja del avance debe dibujarse encima de la ruta cian.  
        If trackLine.IsInitialized Then  
            osmMap.Overlays.Remove(trackLine)  
            osmMap.Overlays.Add(trackLine)  
        End If  
        osmMap.Overlays.Remove(originMarker)  
        osmMap.Overlays.Add(originMarker)  
        osmMap.Overlays.Remove(currentMarker)  
        osmMap.Overlays.Add(currentMarker)  
        Dim props As Map = feature.Get("properties")  
        Dim summary As Map = props.Get("summary")  
        routeDistanceMeters = summary.Get("distance")  
        routeDurationSeconds = summary.Get("duration")  
        lblRoute.Text = "Ruta por carretera: " & FormatoDistancia(routeDistanceMeters) & " · ≈ " & FormatoDuracion(routeDurationSeconds)  
        ' Encuadrar toda la ruta entre la cabecera y la tarjeta inferior.  
        Dim bbox As BoundingBox  
        bbox.Initialize3(puntosRuta)  
        EncuadrarRuta(bbox)  
        Log("Ruta Cercana: ORS " & FormatoDistancia(routeDistanceMeters) & " / " & FormatoDuracion(routeDurationSeconds) & " / " & puntosRuta.Size & " puntos / geometría " & FormatoDistancia(routeGeomLength))  
        Return True  
    Catch  
        Log("Ruta Cercana: error leyendo ORS: " & LastException)  
        Return False  
    End Try  
End Sub  
  
Private Sub EncuadrarRuta(Bbox As BoundingBox)  
    Dim latN As Double = Bbox.GetLatNorth  
    Dim latS As Double = Bbox.GetLatSouth  
    Dim lonW As Double = Bbox.GetLonWest  
    Dim lonE As Double = Bbox.GetLonEast  
    Dim yN As Double = MercatorY(latN)  
    Dim yS As Double = MercatorY(latS)  
    Dim dy As Double = yS - yN  
    Dim dLon As Double = lonE - lonW  
    If dy <= 0 Or dLon <= 0 Then Return  
  
    ' Área visible del mapa: debajo de la cabecera y encima de la tarjeta.  
    Dim safeLeft As Double = 20dip  
    Dim safeRight As Double = Root.Width - 20dip  
    Dim safeTop As Double = 182dip  
    Dim safeBottom As Double = Root.Height - 269dip  
    Dim availW As Double = safeRight - safeLeft  
    Dim availH As Double = safeBottom - safeTop  
    If availW <= 0 Or availH <= 0 Then Return  
  
    ' Tamaño de mundo OSMDroid: 256 * 2^zoom píxeles.  
    Dim worldByHeight As Double = availH / dy  
    Dim worldByWidth As Double = availW * 360.0 / dLon  
    Dim worldPx As Double = Min(worldByHeight, worldByWidth)  
    Dim zoom As Double = Floor(Logarithm(worldPx / 256.0, 2.0) * 4.0) / 4.0  
    If zoom < 3 Then zoom = 3  
    If zoom > 19 Then zoom = 19  
    worldPx = 256.0 * Power(2.0, zoom)  
  
    ' Centrar la caja en el área visible, no en el centro físico de la pantalla.  
    Dim desiredX As Double = (safeLeft + safeRight) / 2.0  
    Dim desiredY As Double = (safeTop + safeBottom) / 2.0  
    Dim xCenter As Double = (lonW + lonE) / 2.0 + (Root.Width / 2.0 - desiredX) / worldPx * 360.0  
    Dim yCenter As Double = (yN + yS) / 2.0 + (Root.Height / 2.0 - desiredY) / worldPx  
    Dim centerLat As Double = LatDesdeMercatorY(yCenter)  
    osmMap.Zoom = zoom  
    osmMap.MapController.SetCenter(centerLat, xCenter)  
End Sub  
  
Private Sub MercatorY(Lat As Double) As Double  
    Dim rad As Double = Lat * DEG_TO_RAD  
    Dim merc As Double = Logarithm(Tan(PI / 4.0 + rad / 2.0), EULER)  
    Return (1.0 - merc / PI) / 2.0  
End Sub  
  
Private Sub LatDesdeMercatorY(Y As Double) As Double  
    Dim k As Double = PI * (1.0 - 2.0 * Y)  
    Dim sinhK As Double = (Power(EULER, k) - Power(EULER, -k)) / 2.0  
    Return ATan2(sinhK, 1.0) / DEG_TO_RAD  
End Sub  
  
Private Sub FormatoDuracion(Segundos As Double) As String  
    Dim totalMin As Int = Max(1, Round(Segundos / 60))  
    If totalMin < 60 Then Return totalMin & " min"  
    Dim horas As Int = Floor(totalMin / 60)  
    Dim minutos As Int = totalMin Mod 60  
    If minutos = 0 Then Return horas & " h"  
    Return horas & " h " & minutos & " min"  
End Sub  
  
Private Sub CentrarEn(Lat1 As Double, Lon1 As Double, Lat2 As Double, Lon2 As Double)  
    If nearestDistance > 100000 Then  
        ' Si el punto más cercano está lejos, mostrar directamente ese punto en el mapa.  
        osmMap.Zoom = 14  
        osmMap.MapController.SetCenter(Lat2, Lon2)  
        Return  
    End If  
    Dim span As Double = Max(Abs(Lat1 - Lat2), Abs(Lon1 - Lon2))  
    Dim zoom As Double = 15  
    If span > 4 Then  
        zoom = 6.5  
    Else If span > 2 Then  
        zoom = 7.5  
    Else If span > 1 Then  
        zoom = 8.5  
    Else If span > 0.5 Then  
        zoom = 9.5  
    Else If span > 0.25 Then  
        zoom = 10.5  
    Else If span > 0.12 Then  
        zoom = 11.5  
    Else If span > 0.06 Then  
        zoom = 12.5  
    Else If span > 0.03 Then  
        zoom = 13.5  
    Else If span > 0.015 Then  
        zoom = 14.5  
    End If  
    osmMap.Zoom = zoom  
    osmMap.MapController.SetCenter((Lat1 + Lat2) / 2, (Lon1 + Lon2) / 2)  
End Sub  
  
Private Sub FormatoDistancia(Metros As Double) As String  
    If Metros >= 1000 Then Return NumberFormat2(Metros / 1000, 1, 2, 2, False) & " km"  
    Return NumberFormat2(Metros, 1, 0, 0, False) & " m"  
End Sub  
  
Private Sub GNSS_LocationChanged(Location1 As ALocation)  
    ' La lectura GNSS/GPS solo se almacena; el timer decide cuándo refrescar y dibujar.  
    pendingLat = Location1.Latitude  
    pendingLon = Location1.Longitude  
    pendingAccuracy = Location1.Accuracy  
    pendingAccuracyValid = Location1.HasAccuracy  
    pendingProvider = Location1.Provider  
    pendingFix = True  
End Sub  
  
Private Sub tmrRefresh_Tick  
    If mapReady = False Then Return  
    If pendingFix Then  
        pendingFix = False  
        ProcessarUbicacion(pendingLat, pendingLon, pendingAccuracy, pendingAccuracyValid, pendingProvider)  
    End If  
    ' Redibujo periódico del mapa y de las polilíneas de ruta/avance.  
    osmMap.Invalidate  
End Sub  
  
Private Sub GNSS_GpsStatus(Satellites As List)  
    satCount = Satellites.Size  
    lblSats.Text = "Satélites: " & satCount  
End Sub  
  
Private Sub GNSS_UserEnabled(Enabled As Boolean)  
    If Enabled = False Then  
        tracking = False  
        lblMeta.Text = "Ubicación desactivada. Actívala y pulsa Ubicar."  
    End If  
End Sub  
  
Private Sub PedirPermiso As ResumableSub  
    If rp.Check(rp.PERMISSION_ACCESS_FINE_LOCATION) Then Return True  
    rp.CheckAndRequest(rp.PERMISSION_ACCESS_FINE_LOCATION)  
    Wait For Activity_PermissionResult(Permission As String, Result As Boolean)  
    If Permission <> rp.PERMISSION_ACCESS_FINE_LOCATION Or Result = False Then Return False  
    Return rp.Check(rp.PERMISSION_ACCESS_FINE_LOCATION)  
End Sub  
  
Private Sub IniciarEscucha  
    If tracking Then  
        Try  
            GNSS1.Stop  
        Catch  
        End Try  
    End If  
    tracking = True  
    hasFix = False  
    pendingFix = False  
    btnLocate.Text = "Reiniciar"  
    If routeShown = False Then lblMeta.Text = "Buscando señal GNSS/GPS…"  
    GNSS1.Start(1000, 2)  
End Sub  
  
Private Sub SolicitarUbicacion  
    If rp.Check(rp.PERMISSION_ACCESS_FINE_LOCATION) = False Then  
        Wait For (PedirPermiso) Complete (Concedido As Boolean)  
        If Concedido = False Then  
            lblMeta.Text = "Se necesita permiso de ubicación precisa."  
            Return  
        End If  
    End If  
    If GNSS1.IsInitialized = False Then Return  
    If GNSS1.IsLocationEnabledInSettings = False Then  
        lblMeta.Text = "Activa la ubicación del dispositivo y pulsa Ubicar."  
        Try  
            StartActivity(GNSS1.LocationSettingsIntent)  
        Catch  
            Log("No se pudo abrir ajustes de ubicación: " & LastException)  
        End Try  
        Return  
    End If  
    IniciarEscucha  
End Sub  
  
Private Sub FormatoRadio(Radio As Double) As String  
    Return Round(Radio) & " m"  
End Sub  
  
Private Sub ActualizarTextoGeocerca(Distancia As Double)  
    Dim estado As String  
    Dim color As Int  
    If geofenceInside Then  
        estado = "DENTRO"  
        color = Colors.RGB(22, 163, 74)  
    Else  
        estado = "FUERA"  
        color = Colors.RGB(180, 83, 9)  
    End If  
    Dim texto As String = "Geocerca " & FormatoRadio(geofenceRadius) & ": " & estado & " · " & FormatoDistancia(Distancia)  
    If geofenceLastText <> "" Then texto = texto & " · último: " & geofenceLastText  
    texto = texto & " · historial"  
    lblGeofence.Text = texto  
    lblGeofence.TextColor = color  
End Sub  
  
Private Sub EvaluarGeocerca(Lat As Double, Lon As Double, Precision As Double, TienePrecision As Boolean)  
    If hasOrigin = False Or puntos.IsInitialized = False Or destinationIndex < 0 Or destinationIndex >= puntos.Size Then Return  
    Dim destino As Map = puntos.Get(destinationIndex)  
    Dim d As Double = DistanciaHaversine(Lat, Lon, destino.Get("lat"), destino.Get("lon"))  
    If TienePrecision And Precision > 180 Then  
        lblGeofence.Text = "Geocerca " & FormatoRadio(geofenceRadius) & ": señal imprecisa ±" & Round(Precision) & " m · esperando"  
        lblGeofence.TextColor = Colors.RGB(120, 135, 150)  
        Return  
    End If  
    Dim margen As Double = Max(20, Precision * 1.5)  
    If geofenceInitialized = False Then  
        geofenceInitialized = True  
        geofenceInside = (d <= geofenceRadius)  
        If geofenceInside Then  
            RegistrarEventoGeocerca("Dentro al iniciar", destino.Get("nombre"), d, geofenceRadius)  
        End If  
    Else If geofenceInside = False And d <= geofenceRadius Then  
        geofenceInside = True  
        RegistrarEventoGeocerca("Entró", destino.Get("nombre"), d, geofenceRadius)  
    Else If geofenceInside And d > geofenceRadius + margen Then  
        geofenceInside = False  
        RegistrarEventoGeocerca("Salió", destino.Get("nombre"), d, geofenceRadius)  
    End If  
    ActualizarTextoGeocerca(d)  
End Sub  
  
Private Sub RegistrarEventoGeocerca(Tipo As String, Destino As String, Distancia As Double, Radio As Double)  
    Dim ev As Map  
    ev.Initialize  
    ev.Put("ts", DateTime.Now)  
    ev.Put("tipo", Tipo)  
    ev.Put("destino", Destino)  
    ev.Put("distancia", Distancia)  
    ev.Put("radio", Radio)  
    geofenceEvents.Add(ev)  
    Do While geofenceEvents.Size > 250  
        geofenceEvents.RemoveAt(0)  
    Loop  
    geofenceLastText = Tipo & " " & HoraDeEvento(DateTime.Now)  
    GuardarEventosGeocerca  
    If Tipo = "Dentro al iniciar" Then  
        ToastMessageShow("Dentro de la geocerca al iniciar: " & Destino, True)  
    Else  
        ToastMessageShow(Tipo & " de la geocerca: " & Destino, True)  
    End If  
    Log("Ruta Cercana GEOCERCA: " & Tipo & " · " & Destino & " · distancia " & FormatoDistancia(Distancia) & " · radio " & FormatoRadio(Radio))  
End Sub  
  
Private Sub GuardarEventosGeocerca  
    Try  
        Dim gen As JSONGenerator  
        gen.Initialize2(geofenceEvents)  
        File.WriteString(File.DirInternal, "ruta_cercana_geocercas.json", gen.ToPrettyString(2))  
    Catch  
        Log("Ruta Cercana: no se pudo guardar historial de geocerca: " & LastException)  
    End Try  
End Sub  
  
Private Sub CargarEventosGeocerca  
    If File.Exists(File.DirInternal, "ruta_cercana_geocercas.json") = False Then Return  
    Try  
        Dim parser As JSONParser  
        parser.Initialize(File.ReadString(File.DirInternal, "ruta_cercana_geocercas.json"))  
        Dim lista As List = parser.NextArray  
        geofenceEvents.Initialize  
        For Each ev As Map In lista  
            geofenceEvents.Add(ev)  
        Next  
        Log("Ruta Cercana GEOCERCA: " & geofenceEvents.Size & " eventos recuperados.")  
    Catch  
        geofenceEvents.Initialize  
        Log("Ruta Cercana: no se pudo cargar historial de geocerca: " & LastException)  
    End Try  
End Sub  
  
Private Sub btnRadio_Click  
    Dim radios() As Double = Array As Double(50, 100, 150, 250, 500, 1000)  
    Dim actual As Int = 0  
    For i = 0 To radios.Length - 1  
        If radios(i) = geofenceRadius Then actual = i  
    Next  
    actual = (actual + 1) Mod radios.Length  
    geofenceRadius = radios(actual)  
    btnRadio.Text = "Radio " & FormatoRadio(geofenceRadius)  
    geofenceInitialized = False  
    geofenceInside = False  
    geofenceLastText = ""  
    lblGeofence.Text = "Geocerca " & FormatoRadio(geofenceRadius) & ": evaluando nuevo radio…"  
    lblGeofence.TextColor = Colors.RGB(70, 90, 110)  
    Log("Ruta Cercana GEOCERCA: radio cambiado a " & FormatoRadio(geofenceRadius))  
    If hasFix And hasOrigin Then  
        EvaluarGeocerca(lastLat, lastLon, lastPrecision, lastPrecisionValid)  
    End If  
End Sub  
  
Private Sub DosDigitos(N As Int) As String  
    If N < 10 Then Return "0" & N  
    Return N  
End Sub  
  
Private Sub HoraDeEvento(Marca As Long) As String  
    Return DosDigitos(DateTime.GetHour(Marca)) & ":" & DosDigitos(DateTime.GetMinute(Marca)) & ":" & DosDigitos(DateTime.GetSecond(Marca))  
End Sub  
  
Private Sub FechaHoraDeEvento(Marca As Long) As String  
    Return DosDigitos(DateTime.GetDayOfMonth(Marca)) & "/" & DosDigitos(DateTime.GetMonth(Marca)) & " " & HoraDeEvento(Marca)  
End Sub  
  
Private Sub lblGeofence_Click  
    If geofenceEvents.IsInitialized = False Or geofenceEvents.Size = 0 Then  
        ToastMessageShow("Aún no hay eventos de geocerca.", True)  
        Return  
    End If  
    Dim texto As String = "Radio actual: " & FormatoRadio(geofenceRadius) & CRLF & CRLF  
    Dim mostrados As Int = 0  
    For i = geofenceEvents.Size - 1 To 0 Step -1  
        Dim ev As Map = geofenceEvents.Get(i)  
        Dim ts As Long = ev.Get("ts")  
        Dim linea As String = FechaHoraDeEvento(ts) & " · " & ev.Get("tipo") & CRLF  
        linea = linea & "    " & ev.Get("destino") & " · " & FormatoDistancia(ev.Get("distancia")) & " del centro · radio " & FormatoRadio(ev.Get("radio")) & CRLF  
        texto = texto & linea  
        mostrados = mostrados + 1  
        If mostrados >= 20 Then Exit  
    Next  
    Msgbox(texto, "Historial de geocerca")  
End Sub  
  
Private Sub cbDestino_SelectedIndexChanged(Index As Int)  
    If actualizandoCombo Then Return  
    If puntos.IsInitialized = False Or Index < 0 Or Index >= puntos.Size Then Return  
    If routeBusy Then  
        lblMeta.Text = "Calculando ruta… espera para cambiar el destino."  
        SeleccionarCombo(destinationIndex)  
        Return  
    End If  
    If hasOrigin And Index = destinationIndex Then Return  
  
    ' El usuario cambió el destino desde el desplegable: nuevo trayecto desde la ubicación actual.  
    hasManualDest = True  
    manualDestIndex = Index  
    Dim elegido As Map = puntos.Get(Index)  
    lblKicker.Text = "DESTINO SELECCIONADO"  
    lblNearest.Text = elegido.Get("nombre")  
    If hasFix = False Then  
        lblDistance.Text = "–"  
        lblRoute.Text = "Ruta por carretera: esperando ubicación…"  
        lblMeta.Text = "Destino elegido. Esperando señal GNSS/GPS…"  
        Return  
    End If  
    nearestIndex = Index  
    nearestDistance = DistanciaHaversine(lastLat, lastLon, elegido.Get("lat"), elegido.Get("lon"))  
    lblDistance.Text = FormatoDistancia(nearestDistance)  
    IniciarTrayecto(lastLat, lastLon)  
End Sub  
  
Private Sub ReiniciarTrayecto  
    hasOrigin = False  
    destinationIndex = -1  
    hasManualDest = False  
    manualDestIndex = -1  
    lblKicker.Text = "PUNTO MÁS CERCANO"  
    routeShown = False  
    routeProgressMeters = 0  
    routeGeomLength = 0  
    routeRetryAfter = 0  
    routeGeom = Null  
    routeCum = Null  
    hasFix = False  
    pendingFix = False  
    geofenceInitialized = False  
    geofenceInside = False  
    geofenceLastText = ""  
    If trackLine.IsInitialized Then trackLine.SetVisible(False)  
    If line.IsInitialized Then line.SetVisible(False)  
    originMarker.SetVisible(False)  
    currentMarker.SetVisible(False)  
    ResaltarDestino(-1)  
    lblNearest.Text = "Buscando ubicación…"  
    lblDistance.Text = "–"  
    lblRoute.Text = "Ruta por carretera: pendiente de ubicación."  
    lblMeta.Text = "Mantén la ubicación activada y espera la señal GNSS/GPS."  
    lblGeofence.Text = "Geocerca " & FormatoRadio(geofenceRadius) & ": esperando ubicación…"  
    lblGeofence.TextColor = Colors.RGB(70, 90, 110)  
End Sub  
  
Private Sub btnLocate_Click  
    If routeBusy Then  
        lblMeta.Text = "Calculando ruta por carretera… espera un momento."  
        Return  
    End If  
    ReiniciarTrayecto  
    tmrRefresh.Enabled = True  
    SolicitarUbicacion  
End Sub  
  
Sub Activity_Resume  
    tmrRefresh.Enabled = True  
    If mapReady And rp.Check(rp.PERMISSION_ACCESS_FINE_LOCATION) And GNSS1.IsInitialized And GNSS1.IsLocationEnabledInSettings Then  
        IniciarEscucha  
    End If  
End Sub  
  
Sub Activity_Pause (UserClosed As Boolean)  
    tmrRefresh.Enabled = False  
    If tracking And GNSS1.IsInitialized Then  
        GNSS1.Stop  
    End If  
    tracking = False  
End Sub
```

  
  
  
![](https://www.b4x.com/android/forum/attachments/175571)