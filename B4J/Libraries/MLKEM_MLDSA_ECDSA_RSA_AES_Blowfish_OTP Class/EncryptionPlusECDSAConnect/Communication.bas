B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=6.01
@EndOfDesignText@
'Static code module
Sub Process_Globals
	Private fx As JFX
	Public connected As Boolean
	Private client As Socket
	Public server As ServerSocket
	Private astream As AsyncStreams
	Private const PORT As Int = 8080
	Private const ServerIP As String = "192.168.178.222"
	
	
	Public JSONList As List
	Public ConnectTimer As Timer
	
	Public BC As ByteConverter
	Public SU As StringUtils
	
	Public ClientPW As String = "pw"
	
	
End Sub

Public Sub ConnectToServer
	
	ConnectTimer.Initialize("ConnectTimer","10000")
	ConnectTimer.Enabled=False
	Log("Trying to connect to: " & ServerIP)
	CloseExistingConnection
	Dim client As Socket
	client.Initialize("client")
	client.Connect(ServerIP, PORT, 2000)
	Wait For Client_Connected (Successful As Boolean)
	If Successful Then
		Log("Connected...")
		astream.Initialize(client.InputStream, client.OutputStream, "astream")
		UpdateState (True)
	Else
		Log("Failed to connect: " & LastException)
	End If
End Sub

Public Sub Disconnect
	CloseExistingConnection
End Sub

Sub CloseExistingConnection
	If astream.IsInitialized Then astream.Close
	If client.IsInitialized Then client.Close
	UpdateState (False)
End Sub

Sub UpdateState (NewState As Boolean)
	connected = NewState
	If connected Then
		ConnectTimer.Enabled=False
		CallSubDelayed(Main,"Connected")
	Else
		CallSubDelayed(Main,"DisConnected")
		ConnectTimer.Enabled=True
		Log("DISconnected")
	End If
End Sub

Sub ConnectTimer_Tick
	ConnectTimer.Enabled=False
	ConnectToServer
End Sub

Public Sub SendData (data() As Byte)
	If connected Then
		astream.Write(data)
	End If
End Sub

Sub AStream_Error
	UpdateState(False)
End Sub

Sub AStream_Terminated
	UpdateState(False)
End Sub

Sub AStream_NewData (Buffer() As Byte)
	'CallSubDelayed2(Artikel, "NewData", Buffer)
	'Log("Buffer length: " & Buffer.Length)
	CallSubDelayed2(Main,"DataReceived",BC.StringFromBytes(Buffer,"UTF8"))
End Sub

