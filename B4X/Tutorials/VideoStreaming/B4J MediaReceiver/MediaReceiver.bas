B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=10.7
@EndOfDesignText@
'Class - MediaReceiver.bas (B4J)
'Riceve i pacchetti UDP sulla porta Protocol.UDP_PORT.
' - Audio: decodifica ADPCM e lo passa a PlayDataAudio (invariato).
' - Video FRAME INTERO (PKT_VIDEO_JPEG): riassembla i frammenti JPEG di ogni frame
'   e mostra l'immagine a colori nella ImageView.
' - Video A TESSERE (PKT_VIDEO_TILE): delegato a TileCanvas, che aggiorna solo le
'   parti di immagine ricevute. Il telefono sceglie la modalita' dal Setup: qui
'   non c'e' nulla da configurare.
'
'Richiede nel progetto: Protocol.bas, ADPCMCodec.bas, PlayDataAudio.bas, TileCanvas.bas
'VideoCodec.bas e VideoRenderer.bas NON servono piu'.
'Librerie: jNetwork, jFX, JavaObject, ByteConverter, jCore (Timer)

Sub Class_Globals
	Private udp As UDPSocket
	Private pda As PlayDataAudio
	Private iv As ImageView
	Private bc As ByteConverter
	Private tiles As TileCanvas
	Private tmr As Timer
	
	'--- riassemblaggio del frame JPEG corrente ---
	Private curFrameId As Int = -1
	Private fragCountExp As Int
	Private fragReceived As Int
	Private fragBytes As Int
	Private fragments(256) As Object
	Private fragGot(256) As Boolean
	
	'--- statistiche (vedi Log in ShowFrame) ---
	Private framesShown As Int
	Private framesLost As Int
End Sub

Public Sub Initialize(TargetImageView As ImageView)
	iv = TargetImageView
	
	pda.Initialize
	pda.StartAudioPlayer
	
	tiles.Initialize(iv)
	tmr.Initialize("tmr", 2000)
	tmr.Enabled = True
	
	udp.Initialize("udp", Protocol.UDP_PORT, 8192)
	Log($"In ascolto su UDP ${Protocol.UDP_PORT}"$)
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
			pda.SendDataPlayer(ADPCMCodec.Decode(payload))
			
		Case Protocol.PKT_VIDEO_JPEG
			HandleJpegFragment(data, off, length)
			
		Case Protocol.PKT_VIDEO_TILE
			tiles.OnDatagram(data, off, length)
	End Select
End Sub

Private Sub HandleJpegFragment(data() As Byte, off As Int, length As Int)
	If length <= Protocol.VIDEO_HEADER_SIZE Then Return
	Dim fid As Int = Bit.Or(Bit.And(data(off + 1), 0xFF), Bit.ShiftLeft(Bit.And(data(off + 2), 0xFF), 8))
	Dim idx As Int = Bit.And(data(off + 3), 0xFF)
	Dim cnt As Int = Bit.And(data(off + 4), 0xFF)
	If cnt = 0 Or idx >= cnt Then Return
	
	If fid <> curFrameId Then
		If curFrameId >= 0 Then
			'frammento di un frame piu' vecchio arrivato in ritardo: si ignora
			Dim diff As Int = Bit.And(fid - curFrameId, 0xFFFF)
			If diff >= 32768 Then Return
			'il frame precedente non e' stato completato: perso
			If fragReceived < fragCountExp Then framesLost = framesLost + 1
		End If
		curFrameId = fid
		fragCountExp = cnt
		fragReceived = 0
		fragBytes = 0
		For i = 0 To cnt - 1
			fragGot(i) = False
		Next
	End If
	
	If fragGot(idx) Then Return   'duplicato o frame gia' mostrato
	
	Dim n As Int = length - Protocol.VIDEO_HEADER_SIZE
	Dim chunk(n) As Byte
	bc.ArrayCopy(data, off + Protocol.VIDEO_HEADER_SIZE, chunk, 0, n)
	fragments(idx) = chunk
	fragGot(idx) = True
	fragReceived = fragReceived + 1
	fragBytes = fragBytes + n
	
	If fragReceived = fragCountExp Then ShowFrame
End Sub

Private Sub ShowFrame
	Dim jpeg(fragBytes) As Byte
	Dim p As Int = 0
	For i = 0 To fragCountExp - 1
		Dim b() As Byte = fragments(i)
		bc.ArrayCopy(b, 0, jpeg, p, b.Length)
		p = p + b.Length
	Next
	
	Try
		Dim in As InputStream
		in.InitializeFromBytesArray(jpeg, 0, jpeg.Length)
		Dim img As Image
		img.Initialize2(in)
		in.Close
		iv.SetImage(img)
		framesShown = framesShown + 1
	Catch
		Log("JPEG non valido: " & LastException)
	End Try
	
	If framesShown Mod 150 = 0 And framesShown > 0 Then
		Log($"Frame mostrati: ${framesShown}, persi: ${framesLost}, ultimo: ${jpeg.Length} byte"$)
	End If
End Sub

Sub tmr_Tick
	Dim st As String = tiles.Stats
	If st.Length > 0 Then Log(st)
End Sub

Sub udp_Error
	Log("Errore UDPSocket: " & LastException)
End Sub

Public Sub Close
	tmr.Enabled = False
	udp.Close
	pda.StopAudioPlayer
End Sub