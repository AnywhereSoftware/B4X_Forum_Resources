B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Class - MediaReceiver.bas (B4A, progetto RICEVITORE)
'Riceve i pacchetti UDP sulla porta Protocol.UDP_PORT (broadcast o diretti):
' - Audio (PKT_AUDIO): decodifica ADPCM e lo riproduce con PlayDataAudio.
' - Video (PKT_VIDEO_JPEG / PKT_VIDEO_TILE): delegato a VideoRx, che li mostra nella ImageView.
'Il trasmettitore decide modalita' e qualita' dal suo Setup: qui non c'e' nulla da configurare.
'
'Richiede nel progetto: Protocol.bas, ADPCMCodec.bas, PlayDataAudio.bas, VideoRx.bas
'Librerie: Network (contiene UDPSocket), JavaObject, ByteConverter
'Permessi (Manifest): INTERNET. Il microfono NON serve: qui l'audio si riproduce soltanto.

Sub Class_Globals
	Private udp As UDPSocket
	Private player As PlayDataAudio
	Private video As VideoRx
	Private bc As ByteConverter
	Private tmr As Timer
	Private running As Boolean = False
End Sub

Public Sub Initialize(TargetImageView As ImageView)
	player.Initialize
	player.StartAudioPlayer
	
	video.Initialize(TargetImageView)
	
	tmr.Initialize("tmr", 2000)
	tmr.Enabled = True
	
	udp.Initialize("udp", Protocol.UDP_PORT, 8192)
	running = True
	Log($"In ascolto su UDP ${Protocol.UDP_PORT}"$)
End Sub

'Per quando l'Activity viene ricreata (es. rotazione): ricollega solo la nuova ImageView.
Public Sub SetImageView(TargetImageView As ImageView)
	video.Initialize(TargetImageView)
End Sub

Public Sub IsRunning As Boolean
	Return running
End Sub

Sub udp_PacketArrived(Packet As UDPPacket)
	'ATTENZIONE: Packet.Data e' l'intero buffer (8192 byte);
	'i dati validi sono da Packet.Offset per Packet.Length byte.
	Dim data() As Byte = Packet.Data
	Dim off As Int = Packet.Offset
	Dim length As Int = Packet.Length
	If length < 1 Then Return
	
	Select data(off)
		Case Protocol.PKT_AUDIO
			If length < 3 Then Return
			Dim payload(length - 1) As Byte
			bc.ArrayCopy(data, off + 1, payload, 0, length - 1)
			player.SendDataPlayer(ADPCMCodec.Decode(payload))
			
		Case Protocol.PKT_VIDEO_JPEG, Protocol.PKT_VIDEO_TILE
			video.OnDatagram(data, off, length)
	End Select
End Sub

Sub tmr_Tick
	Dim st As String = video.Stats
	If st.Length > 0 Then Log(st)
End Sub

Sub udp_Error
	Log("Errore UDPSocket: " & LastException)
End Sub

Public Sub Close
	running = False
	tmr.Enabled = False
	udp.Close
	player.StopAudioPlayer
End Sub