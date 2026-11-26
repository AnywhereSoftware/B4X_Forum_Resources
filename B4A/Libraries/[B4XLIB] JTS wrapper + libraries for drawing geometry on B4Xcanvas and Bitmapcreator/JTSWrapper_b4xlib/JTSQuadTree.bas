Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=1
@EndOfDesignText@
Sub Class_Globals
	Private mJavaTree As JavaObject
End Sub

'Creates a Quadtree spatial index (org.locationtech.jts.index.quadtree.Quadtree).
'Unlike JTSSTRtree, elements can be inserted and removed at any time, and no
'Build step is needed. The extent of the elements does not have to be known
'in advance.
'Queries return all elements whose envelope MAY overlap the search envelope,
'so they can include false positives. Run an exact test on the results if
'exact results are needed.
Public Sub Initialize
	mJavaTree.InitializeNewInstance("org.locationtech.jts.index.quadtree.Quadtree", Null)
End Sub

'Inserts an element into the index with its bounding envelope.
'env: the bounding box of the element.
'element: any object to store, e.g. a String ID, Integer index, or JTSGeometry.
Public Sub Insert(env As JTSEnvelope, element As Object)
	mJavaTree.RunMethod("insert", Array(env.GetJavaEnv, element))
End Sub

'Returns all elements whose envelope may overlap searchEnv.
'May include false positives - run exact Intersects() on results to confirm.
'searchEnv: the bounding box to search within.
Public Sub Query(searchEnv As JTSEnvelope) As List
	Dim result As List = mJavaTree.RunMethod("query", Array(searchEnv.GetJavaEnv))
	Return result
End Sub

'Returns all elements in the index.
Public Sub QueryAll As List
	Dim result As List = mJavaTree.RunMethod("queryAll", Null)
	Return result
End Sub

'Removes an element from the index. Returns True if found and removed.
'env: the envelope used when inserting.
'element: the object that was inserted.
Public Sub Remove(env As JTSEnvelope, element As Object) As Boolean
	Return mJavaTree.RunMethod("remove", Array(env.GetJavaEnv, element))
End Sub

'Returns the total number of elements stored in the index.
Public Sub GetSize As Int
	Return mJavaTree.RunMethod("size", Null)
End Sub

'Returns True if no elements have been inserted into the index.
Public Sub IsEmpty As Boolean
	Return mJavaTree.RunMethod("isEmpty", Null)
End Sub

'Returns the number of levels in the tree.
Public Sub GetDepth As Int
	Return mJavaTree.RunMethod("depth", Null)
End Sub