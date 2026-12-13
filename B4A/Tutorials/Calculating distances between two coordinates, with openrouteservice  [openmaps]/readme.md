### Calculating distances between two coordinates, with openrouteservice  [openmaps] by Situ LLC
### 12/10/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172784/)

```B4X
Sub TestHeiGITRoute  
    Dim p1 As List  
    p1.Initialize  
    p1.Add(-84.0907) ' Origin longitude  
    p1.Add(9.9281)   ' Origin latitude  
  
    Dim p2 As List  
    p2.Initialize  
    p2.Add(-84.0850) ' Destination longitude (adjusted to a nearby road)  
    p2.Add(9.9320)   ' Destination latitude  
  
    Dim Coords As List  
    Coords.Initialize  
    Coords.Add(p1)  
    Coords.Add(p2)  
  
    CalculateRouteGeoJSON(Coords, "5b3ce3597851110001cf6248393585d91fd24239b7052539d6d17a93")   ' the secret key  
End Sub  
  
Sub CalculateRouteGeoJSON(Coords As List, ApiKey As String)  
    Dim url As String = "https://api.heigit.org/openrouteservice/v2/directions/driving-car/geojson"  
  
    Dim roo As Map  
    roo.Initialize  
    roo.Put("coordinates", Coords)  
  
    Dim jg As JSONGenerator  
    jg.Initialize(roo)  
    Dim jsonBody As String = jg.ToString  
    Log("Sent JSON: " & jsonBody)  
  
    Dim j As HttpJob  
    j.Initialize("", Me)  
    j.PostString(url, jsonBody)  
  
    ' In OkHttpUtils2, use SetContentType AFTER PostString for JSON  
    j.GetRequest.SetContentType("application/json")  
    j.GetRequest.SetHeader("Authorization", ApiKey)  
    j.GetRequest.SetHeader("Accept", "application/json, application/geo+json")  
  
    Wait For (j) JobDone(j As HttpJob)  
    If j.Success Then  
        ParseRouteGeoJSON(j.GetString)  
    Else  
        Log("Job Error: " & j.ErrorMessage)  
        If j.Response <> Null And j.Response.IsInitialized Then  
            Log("StatusCode: " & j.Response.StatusCode)  
            Log("ErrorResponse: " & j.Response.ErrorResponse)  
        End If  
    End If  
    j.Release  
End Sub  
  
Sub ParseRouteGeoJSON(RawJson As String)  
    Dim parser As JSONParser  
    parser.Initialize(RawJson)  
    Dim root As Map = parser.NextObject  
  
    Dim features As List = root.Get("features")  
    If features.IsInitialized And features.Size > 0 Then  
        Dim feat As Map = features.Get(0)  
  
        ' 1. Summary: distance and duration  
        Dim props As Map = feat.Get("properties")  
        Dim summary As Map = props.Get("summary")  
        Dim distanceKm As Double = summary.Get("distance") / 1000.0  
        Dim durationMin As Double = summary.Get("duration") / 60.0  
        Log($"Distance: ${NumberFormat(distanceKm, 1, 2)} km | Duration: ${NumberFormat(durationMin, 1, 1)} min"$)  
  
        ' 2. Geometry: list of [lon, lat] pairs -> convert to [lat, lon]  
        Dim geom As Map = feat.Get("geometry")  
        Dim rawCoords As List = geom.Get("coordinates")  
        Dim latLonPoints As List  
        latLonPoints.Initialize  
  
        For Each item As Object In rawCoords  
            Dim pair As List = item  
            Dim lon As Double = pair.Get(0)  
            Dim lat As Double = pair.Get(1)  
            latLonPoints.Add(Array As Double(lat, lon))  
        Next  
  
        Log("Total route points: " & latLonPoints.Size)  
    End If  
End Sub
```

  
  
'—————————–Result  
 ' Distance: 6.93 km | Duration: 10.1 min