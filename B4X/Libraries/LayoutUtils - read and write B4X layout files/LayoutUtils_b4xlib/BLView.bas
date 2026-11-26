B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=10.7
@EndOfDesignText@
Sub Class_Globals
	Public DesignerType As String
	Public DisplayType As String
	Public JavaType As String
	Public Name As String
	Public Parent As BLView
	Public EventName As String
	Public Visible As Boolean
	Public Children As List
	Public VariantValues As List
	Public ExtraProperties As Map
	Public Layout As BLLayout
	Private byteconv As ByteConverter
End Sub

Public Sub Initialize (vLayout As BLLayout)
	Layout = vLayout
End Sub

'Returns a string reprenstation of the view.
Public Sub Describe(sb As StringBuilder = Null, indendation As String = "", IgnoreDefaults As Boolean = False) As String
	If NotInitialized(sb) Then
		Dim sb As StringBuilder
		sb.Initialize
	End If
	Dim TypeProp As String = GetExtra("customType", "")
	If TypeProp = "" Then TypeProp = JavaType
	sb.Append(indendation).Append(Name).Append(" (").Append(TypeProp & ")").Append(CRLF)
	indendation = indendation & TAB
	sb.Append(indendation).Append("EventName: ").Append(EventName).Append(CRLF)
	For i = 0 To Layout.Header.Variants.Size - 1
		sb.Append(indendation).Append("Variant ").Append(i).Append(": ")
		DescribeVariantValues(sb, VariantValues.Get(i))
		sb.Append(CRLF)
	Next
	DescribePropsMap(sb, ExtraProperties, indendation, IgnoreDefaults)
	If Initialized(Children) Then
		sb.Append(indendation).Append("*** Children ***").Append(CRLF)
		For Each c As BLView In Children
			c.Describe(sb, indendation, IgnoreDefaults)
		Next
	End If
	Return sb.ToString
End Sub

'Adds a child view. Only the main view and pane(l)s support child views.
Public Sub AddView (View As BLView) As BLView
	If Initialized(View.Parent) Then ThrowException("Parent already set. Make sure to call Duplicate.")
	View.Layout = Layout
	If Layout.ViewsMap.ContainsKey(View.Name) Then ThrowException("Name already exist: " & View.Name)
	Layout.ViewsMap.Put(View.Name, View)
	View.Parent = Me
	If NotInitialized(Children) Then Children.Initialize
	Children.Add(View)
	Return View
End Sub

'Creates a new view based on the current view. Note that children views are not duplicated. EventName is set to the new name.
'NewName - pass "" to keep the original name.
Public Sub Duplicate(NewName As String = "") As BLView
	Dim nv As BLView
	nv.Initialize(Layout)
	nv.DesignerType = DesignerType
	nv.DisplayType = DisplayType
	nv.JavaType = JavaType
	If NewName = "" Then NewName = Name
	nv.Name = NewName
	nv.EventName = NewName
	nv.Visible = Visible
	nv.VariantValues = Layout.DuplicateObject(VariantValues)
	nv.ExtraProperties = Layout.DuplicateObject(ExtraProperties)
	If Initialized(Children) Then nv.Children.Initialize
	Return nv
End Sub

Private Sub GetPropsMap(Key As String) As Object()
	Dim m As Map = ExtraProperties
	Do While Key.IndexOf(".") > -1
		Dim p As String = Key.SubString2(0, Key.IndexOf("."))
		Key = Key.SubString(p.Length + 1)
		m = m.Get(p).As(BLProperty).Value
	Loop
	Return Array(m, Key)
End Sub

'Sets a property value. Use periods to separate nested keys. The property type is derived from the value if PropType is -1.
Public Sub SetExtra(Key As String, Value As Object, PropType As Int = -1, ThrowErrorIfMissing As Boolean = False)
	Dim m() As Object = GetPropsMap(Key)
	Dim props As Map = m(0)
	Dim p As BLProperty = props.Get(m(1))
	if ThrowErrorIfMissing and p = Null Then ThrowException("Invalid property: " & Key)
	If PropType = -1 And p <> Null Then PropType = p.PropType
	If PropType = Layout.PROP_COLOR Then
		If Value Is Int Then
			Value = "0x" & ColorToHex(Value)
		Else If Value Is String And Value.As(String).StartsWith("#") Then
			Dim h As String = Value.As(String).SubString(1)
			If h.Length = 8 Then
				Value = "0x" & h
			Else If h.Length = 6 Then
				Value = "0xFF" & h
			End If
		End If
	End If
	m(0).As(Map).Put(m(1), Layout.CreateProperty(Value, PropType))
End Sub

'Gets a property value. Use periods to separate nested keys.
Public Sub GetExtra(Key As String, DefaultValue As Object = Null) As Object
	Dim m() As Object = GetPropsMap(Key)
	Dim prop As BLProperty = m(0).As(Map).Get(m(1))
	If prop = Null Then Return DefaultValue
	Dim res As Object = IIf(prop.Value = Null, DefaultValue, prop.Value)
	If prop.PropType = Layout.PROP_COLOR And res Is String Then
		Return HexToColor(res.As(String).SubString(2))
	End If
	Return res
End Sub

Private Sub ColorToHex(clr As Int) As String
	Return byteconv.HexFromBytes(byteconv.IntsToBytes(Array As Int(clr)))
End Sub

Private Sub HexToColor(Hex As String) As Int
	Dim ints() As Int = byteconv.IntsFromBytes(byteconv.HexToBytes(Hex))
	Return ints(0)
End Sub

Private Sub DescribePropsMap(sb As StringBuilder, m As Map, indendation As String, IgnoreDefaults As Boolean)
	For Each key As String In m.Keys
		If IgnoreDefaults And Layout.IgnoreKeysDuringDescribe.Contains(key) Then Continue
		Dim prop As BLProperty = m.Get(key)
		If prop.PropType = Layout.PROP_NULL Then Continue
		Dim value As Object = prop.Value
		If value = Null Then Continue
		If prop.PropType = Layout.PROP_MAP Then
			sb.Append(indendation).Append(key).Append(": ")
			sb.Append(CRLF)
			DescribePropsMap(sb, value, indendation & TAB, IgnoreDefaults)
		Else
			If IgnoreDefaults Then
				Dim d As Object = Layout.DefaultValuesIgnored.Get(key)
				If d <> Null And d = value Then Continue
			End If
			sb.Append(indendation).Append(key).Append(": ")
			If key = "fontAwesome" Or key = "materialIcons" Then
				Dim b() As Byte = value.As(String).GetBytes
				If b.Length > 0 Then value = "0x" & byteconv.HexFromBytes(b) & " (UTF-8)"
			End If
			sb.Append(value).Append(CRLF)
		End If
	Next
End Sub

Private Sub DescribeVariantValues(sb As StringBuilder, vv As BLVariantValues)
	sb.Append("HAnchor: ")
	Select vv.HAnchor
		Case Layout.ANCHOR_LEFT
			sb.Append("LEFT - left=").Append(vv.X1).Append(", width=").Append(vv.X2)
		Case Layout.ANCHOR_RIGHT
			sb.Append("RIGHT - right=").Append(vv.X1).Append(", width=").Append(vv.X2)
		Case Layout.ANCHOR_BOTH
			sb.Append("BOTH - left=").Append(vv.X1).Append(", right=").Append(vv.X2)
	End Select
	sb.Append(" | VAnchor: ")
	Select vv.VAnchor
		Case Layout.ANCHOR_TOP
			sb.Append("TOP - top=").Append(vv.Y1).Append(", height=").Append(vv.Y2)
		Case Layout.ANCHOR_BOTTOM
			sb.Append("BOTTOM - bottom=").Append(vv.Y1).Append(", height=").Append(vv.Y2)
		Case Layout.ANCHOR_BOTH
			sb.Append("BOTH - top=").Append(vv.Y1).Append(", bottom=").Append(vv.Y2)
	End Select
End Sub

'Sets the left offset and width, with the horizontal anchor set to LEFT.
Public Sub SetHLeft(Left As Int, Width As Int, VariantIndex As Int = 0)
	Dim vv As BLVariantValues = VariantValues.Get(VariantIndex)
	vv.X1 = Left
	vv.X2 = Width
	vv.HAnchor = Layout.ANCHOR_LEFT
End Sub

'Sets the left and right offsets from the parent's edges, with the horizontal anchor set to BOTH.
Public Sub SetHBoth(Left As Int, Right As Int, VariantIndex As Int = 0)
	Dim vv As BLVariantValues = VariantValues.Get(VariantIndex)
	vv.X1 = Left
	vv.X2 = Right
	vv.HAnchor = Layout.ANCHOR_BOTH
End Sub

'Sets the right offset from the parent's right edge and the width, with the horizontal anchor set to RIGHT.
Public Sub SetHRight(Right As Int, Width As Int, VariantIndex As Int = 0)
	Dim vv As BLVariantValues = VariantValues.Get(VariantIndex)
	vv.X1 = Right
	vv.X2 = Width
	vv.HAnchor = Layout.ANCHOR_RIGHT
End Sub

'Sets the top offset and height, with the vertical anchor set to TOP.
Public Sub SetVTop(Top As Int, Height As Int, VariantIndex As Int = 0)
	Dim vv As BLVariantValues = VariantValues.Get(VariantIndex)
	vv.Y1 = Top
	vv.Y2 = Height
	vv.VAnchor = Layout.ANCHOR_TOP
End Sub

'Sets the top and bottom offsets from the parent's edges, with the vertical anchor set to BOTH.
Public Sub SetVBoth(Top As Int, Bottom As Int, VariantIndex As Int = 0)
	Dim vv As BLVariantValues = VariantValues.Get(VariantIndex)
	vv.Y1 = Top
	vv.Y2 = Bottom
	vv.VAnchor = Layout.ANCHOR_BOTH
End Sub

'Sets the bottom offset from the parent's bottom edge and the height, with the vertical anchor set to BOTTOM.
Public Sub SetVBottom(Bottom As Int, Height As Int, VariantIndex As Int = 0)
	Dim vv As BLVariantValues = VariantValues.Get(VariantIndex)
	vv.Y1 = Bottom
	vv.Y2 = Height
	vv.VAnchor = Layout.ANCHOR_BOTTOM
End Sub

Public Sub GetVariantValues(Index As Int = 0) As BLVariantValues
	Return VariantValues.Get(Index)
 End Sub


