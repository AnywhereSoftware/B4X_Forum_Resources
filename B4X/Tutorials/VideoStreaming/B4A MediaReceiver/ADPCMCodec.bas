B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Code Module - ADPCMCodec.bas
'FILE CONDIVISO: copiare identico sia nel progetto B4A (Encode) che B4J (Decode).
'
'Implementa IMA-ADPCM: comprime PCM a 16 bit in circa 1/4 dello spazio (4:1),
'usando solo aritmetica intera. Nessuna libreria esterna richiesta.
'
'IMPORTANTE: lo stato dell'encoder (predictor/index) viene RESETTATO a zero
'a ogni pacchetto. Questo riduce leggermente il rapporto di compressione,
'ma rende ogni pacchetto UDP indipendente: se un pacchetto si perde in rete
'(cosa normale con UDP) non desincronizza la decodifica dei successivi.

Sub Process_Globals
	Private StepTable() As Int = Array As Int(7,8,9,10,11,12,13,14,16,17,19,21,23,25,28,31,34,37,41,45,50,55,60,66,73,80,88,97,107,118,130,143,157,173,190,209,230,253,279,307,337,371,408,449,494,544,598,658,724,796,876,963,1060,1166,1282,1411,1552,1707,1878,2066,2272,2499,2749,3024,3327,3660,4026,4428,4871,5358,5894,6484,7132,7845,8630,9493,10442,11487,12635,13899,15289,16818,18500,20350,22385,24623,27086,29794,32767)
	Private IndexTable() As Int = Array As Int(-1,-1,-1,-1,2,4,6,8,-1,-1,-1,-1,2,4,6,8)
End Sub

'Comprime un blocco di PCM a 16 bit (little-endian, mono) in ADPCM.
'pcm(): array di byte con campioni a 16 bit (2 byte per campione, come li fornisce
'       AudioStreamer / AudioRecord).
'Ritorna: [0-1] numero di campioni (Int16) + dati ADPCM impacchettati (2 nibble/byte)
Public Sub Encode(pcm() As Byte) As Byte()
	Dim numSamples As Int = pcm.Length / 2
	
	Dim state(2) As Int  'state(0)=predictor, state(1)=index -- sempre 0,0 all'inizio
	state(0) = 0
	state(1) = 0
	
	Dim packedLen As Int = (numSamples + 1) / 2
	Dim out(2 + packedLen) As Byte
	out(0) = Bit.And(numSamples, 0xFF)
	out(1) = Bit.And(Bit.ShiftRight(numSamples, 8), 0xFF)
	
	Dim outPos As Int = 2
	Dim haveLowNibble As Boolean = False
	Dim lowNibble As Int = 0
	
	For i = 0 To numSamples - 1
		Dim lo As Int = Bit.And(pcm(i * 2), 0xFF)
		Dim hi As Int = pcm(i * 2 + 1)
		Dim sample As Int = Bit.Or(lo, Bit.ShiftLeft(hi, 8))
		If sample > 32767 Then sample = sample - 65536   'sign-extend da 16 bit
		
		Dim nibble As Int = EncodeNibble(sample, state)
		If haveLowNibble = False Then
			lowNibble = nibble
			haveLowNibble = True
		Else
			out(outPos) = Bit.Or(lowNibble, Bit.ShiftLeft(nibble, 4))
			outPos = outPos + 1
			haveLowNibble = False
		End If
	Next
	If haveLowNibble Then
		out(outPos) = lowNibble
	End If
	Return out
End Sub

'Decomprime un pacchetto ADPCM (creato da Encode) in PCM 16 bit (little-endian, mono).
Public Sub Decode(data() As Byte) As Byte()
	Dim numSamples As Int = Bit.Or(Bit.And(data(0), 0xFF), Bit.ShiftLeft(Bit.And(data(1), 0xFF), 8))
	Dim state(2) As Int
	state(0) = 0
	state(1) = 0
	
	Dim out(numSamples * 2) As Byte
	Dim inPos As Int = 2
	For i = 0 To numSamples - 1
		Dim b As Int = Bit.And(data(inPos), 0xFF)
		Dim nibble As Int
		If Bit.And(i, 1) = 0 Then
			nibble = Bit.And(b, 0x0F)
		Else
			nibble = Bit.And(Bit.ShiftRight(b, 4), 0x0F)
			inPos = inPos + 1
		End If
		Dim sample As Int = DecodeNibble(nibble, state)
		If sample < 0 Then sample = sample + 65536
		out(i * 2) = Bit.And(sample, 0xFF)
		out(i * 2 + 1) = Bit.And(Bit.ShiftRight(sample, 8), 0xFF)
	Next
	Return out
End Sub

Private Sub EncodeNibble(sample As Int, state() As Int) As Int
	Dim predictor As Int = state(0)
	Dim index As Int = state(1)
	Dim Steppe As Int = StepTable(index)
	
	Dim diff As Int = sample - predictor
	Dim sign As Int = 0
	If diff < 0 Then
		sign = 8
		diff = -diff
	End If
	
	Dim delta As Int = 0
	Dim vpdiff As Int = Bit.ShiftRight(Steppe, 3)
	Dim s As Int = Steppe
	If diff >= s Then
		delta = 4
		diff = diff - s
		vpdiff = vpdiff + s
	End If
	s = Bit.ShiftRight(s, 1)
	If diff >= s Then
		delta = delta + 2
		diff = diff - s
		vpdiff = vpdiff + s
	End If
	s = Bit.ShiftRight(s, 1)
	If diff >= s Then
		delta = delta + 1
		vpdiff = vpdiff + s
	End If
	
	If sign <> 0 Then
		predictor = predictor - vpdiff
	Else
		predictor = predictor + vpdiff
	End If
	If predictor > 32767 Then predictor = 32767
	If predictor < -32768 Then predictor = -32768
	
	Dim nibble As Int = sign + delta
	index = index + IndexTable(nibble)
	If index < 0 Then index = 0
	If index > 88 Then index = 88
	
	state(0) = predictor
	state(1) = index
	Return nibble
End Sub

Private Sub DecodeNibble(nibble As Int, state() As Int) As Int
	Dim predictor As Int = state(0)
	Dim index As Int = state(1)
	Dim Steppe As Int = StepTable(index)
	
	Dim sign As Int = Bit.And(nibble, 8)
	Dim delta As Int = Bit.And(nibble, 7)
	
	Dim vpdiff As Int = Bit.ShiftRight(Steppe, 3)
	If Bit.And(delta, 4) <> 0 Then vpdiff = vpdiff + Steppe
	If Bit.And(delta, 2) <> 0 Then vpdiff = vpdiff + Bit.ShiftRight(Steppe, 1)
	If Bit.And(delta, 1) <> 0 Then vpdiff = vpdiff + Bit.ShiftRight(Steppe, 2)
	
	If sign <> 0 Then
		predictor = predictor - vpdiff
	Else
		predictor = predictor + vpdiff
	End If
	If predictor > 32767 Then predictor = 32767
	If predictor < -32768 Then predictor = -32768
	
	index = index + IndexTable(nibble)
	If index < 0 Then index = 0
	If index > 88 Then index = 88
	
	state(0) = predictor
	state(1) = index
	Return predictor
End Sub
