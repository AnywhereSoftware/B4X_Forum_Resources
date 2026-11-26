Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=1
@EndOfDesignText@
Sub Class_Globals
    Private mJavaGeom As JavaObject
End Sub

'Wraps an existing JTS Java line string object.
'raw: the Java line string object to wrap.
'For internal use. Call JTSManager methods to obtain instances.
Public Sub Initialize(raw As JavaObject)
    mJavaGeom = raw
End Sub

'Returns the underlying JTS Java geometry object.
Public Sub GetJavaGeom As JavaObject
    Return mJavaGeom
End Sub

'Returns the first point of the line string.
Public Sub GetStartPoint As JTSPoint
    Dim raw As JavaObject
    raw = mJavaGeom.RunMethod("getStartPoint", Null)
    Dim pt As JTSPoint
    pt.Initialize(raw)
    Return pt
End Sub

'Returns the last point of the line string.
Public Sub GetEndPoint As JTSPoint
    Dim raw As JavaObject
    raw = mJavaGeom.RunMethod("getEndPoint", Null)
    Dim pt As JTSPoint
    pt.Initialize(raw)
    Return pt
End Sub

'Returns the vertex at index n (0-based).
'n: zero-based index of the vertex to retrieve.
Public Sub GetPointN(n As Int) As JTSPoint
    Dim raw As JavaObject
    raw = mJavaGeom.RunMethod("getPointN", Array(n))
    Dim pt As JTSPoint
    pt.Initialize(raw)
	Return pt
End Sub


'Returns all vertices as a flat array of world coordinates: x0, y0, x1, y1, ...
'The array length is 2 * number of vertices. For a closed ring the first
'vertex is repeated as the last one, exactly as JTS stores it.
'Much faster than calling GetPointN in a loop, because the vertices are read
'in a single call instead of three reflective calls per vertex.
'Returns: array of Double with alternating x and y values.
Public Sub GetXYArray As Double()
	Dim jo As JavaObject = Me
	Return jo.RunMethod("lineStringToXY", Array(mJavaGeom))
End Sub

'Returns True if the start point and end point are identical (forms a closed ring).
Public Sub IsClosed As Boolean
    Return mJavaGeom.RunMethod("isClosed", Null)
End Sub

'Returns True if the line is both closed and simple (no self-intersections).
Public Sub IsRing As Boolean
    Return mJavaGeom.RunMethod("isRing", Null)
End Sub

'Converts this line string to a JTSGeometry to access all spatial predicates and operations.
Public Sub AsGeometry As JTSGeometry
    Dim g As JTSGeometry
    g.Initialize(mJavaGeom)
	Return g
End Sub


#If JAVA
// Copies the x/y ordinates of a LineString (or LinearRing) into a flat array.
// One reflective call from B4X replaces three calls per vertex.
public double[] lineStringToXY(org.locationtech.jts.geom.LineString ls) {
	org.locationtech.jts.geom.CoordinateSequence seq = ls.getCoordinateSequence();
	int n = seq.size();
	double[] xy = new double[n * 2];
	for (int i = 0; i < n; i++) {
		xy[2 * i] = seq.getX(i);
		xy[2 * i + 1] = seq.getY(i);
	}
	return xy;
}
#End If