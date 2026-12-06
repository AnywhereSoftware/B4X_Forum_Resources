B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Code module
'Subs in this code module will be accessible from all modules.
Sub Process_Globals
	'These global variables will be declared once when the application starts.
	'These variables can be accessed from all modules.

End Sub

'Code Module - VideoCodec.bas
'FILE CONDIVISO: copiare identico sia nel progetto B4A (Encode) che B4J (Decode).
'Richiede il modulo Protocol.bas nello stesso progetto.
'
'Codec video "fatto in casa": lavora solo sul canale di luminanza (bianco e nero)
'per restare ampiamente sotto il limite di un singolo datagram UDP.
'Ogni frame viene diviso in una griglia di macroblocchi (Protocol.BLOCK_SIZE x
'Protocol.BLOCK_SIZE pixel) e per ognuno si trasmette solo la luminanza MEDIA
'(0-255). Un KEYFRAME manda tutti i blocchi; un DELTA manda solo quelli che sono
'cambiati abbastanza (Protocol.DELTA_THRESHOLD) rispetto all'ultimo valore inviato.
'
'Se in un DELTA i blocchi cambiati non entrano in un singolo datagram, si inviano
'solo quelli con la variazione maggiore: gli altri verranno recuperati al keyframe
'successivo (ogni Protocol.KEYFRAME_INTERVAL frame) o a un prossimo delta.

'Riduce (nearest-neighbour) un piano di luminanza da srcW x srcH a
'Protocol.VIDEO_WIDTH x Protocol.VIDEO_HEIGHT.
'src() deve contenere ALMENO srcW*srcH byte (es. il piano Y di un frame NV21).
''Public Sub DownsampleY(src() As Byte, srcW As Int, srcH As Int) As Byte()
''	Dim dst(Protocol.VIDEO_WIDTH * Protocol.VIDEO_HEIGHT) As Byte
''	For y = 0 To Protocol.VIDEO_HEIGHT - 1
''		Dim sy As Int = y * srcH / Protocol.VIDEO_HEIGHT
''		For x = 0 To Protocol.VIDEO_WIDTH - 1
''			Dim sx As Int = x * srcW / Protocol.VIDEO_WIDTH
''			dst(y * Protocol.VIDEO_WIDTH + x) = src(sy * srcW + sx)
''		Next
''	Next
''	Return dst
''End Sub
''
'''Calcola la media di luminanza di ogni macroblocco.
'''y() deve essere gia' Protocol.VIDEO_WIDTH x Protocol.VIDEO_HEIGHT (usare DownsampleY prima).
''Private Sub ComputeBlockAverages(y() As Byte, avgs() As Byte)
''	For by = 0 To Protocol.BLOCKS_Y - 1
''		For bx = 0 To Protocol.BLOCKS_X - 1
''			Dim sum As Long = 0
''			For yy = 0 To Protocol.BLOCK_SIZE - 1
''				Dim rowStart As Int = (by * Protocol.BLOCK_SIZE + yy) * Protocol.VIDEO_WIDTH + bx * Protocol.BLOCK_SIZE
''				For xx = 0 To Protocol.BLOCK_SIZE - 1
''					sum = sum + Bit.And(y(rowStart + xx), 0xFF)
''				Next
''			Next
''			avgs(by * Protocol.BLOCKS_X + bx) = sum / (Protocol.BLOCK_SIZE * Protocol.BLOCK_SIZE)
''		Next
''	Next
''End Sub
''
'''Costruisce il payload di un KEYFRAME: la media di TUTTI i blocchi (Protocol.NUM_BLOCKS byte).
'''prevAvg() (stato dell'encoder, usato dai delta successivi) viene aggiornato.
''Public Sub EncodeKeyframe(y() As Byte, prevAvg() As Byte) As Byte()
''	Dim payload(Protocol.NUM_BLOCKS) As Byte
''	ComputeBlockAverages(y, payload)
''	Dim bc As ByteConverter
''	bc.ArrayCopy(payload, 0, prevAvg, 0, Protocol.NUM_BLOCKS)
''	Return payload
''End Sub
''
'''Il payload di un keyframe E' gia' l'array delle medie: lo si copia come "canvas" iniziale.
''Public Sub DecodeKeyframe(payload() As Byte) As Byte()
''	Dim canvas(Protocol.NUM_BLOCKS) As Byte
''	Dim bc As ByteConverter
''	bc.ArrayCopy(payload, 0, canvas, 0, Protocol.NUM_BLOCKS)
''	Return canvas
''End Sub
''
'''Costruisce il payload di un DELTA: [count:2 byte][ (idx:2 byte, valore:1 byte) x count ]
''Public Sub EncodeDelta(y() As Byte, prevAvg() As Byte) As Byte()
''	Dim newAvgs(Protocol.NUM_BLOCKS) As Byte
''	ComputeBlockAverages(y, newAvgs)
''	
''	Dim changedIdx As List
''	Dim changedDiff As List
''	changedIdx.Initialize
''	changedDiff.Initialize
''	
''	For i = 0 To Protocol.NUM_BLOCKS - 1
''		Dim newVal As Int = Bit.And(newAvgs(i), 0xFF)
''		Dim oldVal As Int = Bit.And(prevAvg(i), 0xFF)
''		Dim diff As Int = Abs(newVal - oldVal)
''		If diff >= Protocol.DELTA_THRESHOLD Then
''			changedIdx.Add(i)
''			changedDiff.Add(diff)
''		End If
''	Next
''	
''	Dim maxBlocks As Int = (Protocol.MAX_UDP_PAYLOAD - 2) / 3
''	Dim count As Int = changedIdx.Size
''	If count > maxBlocks Then
''		'teniamo solo i blocchi con variazione maggiore (selezione parziale)
''		For k = 0 To maxBlocks - 1
''			Dim best As Int = k
''			For j = k + 1 To changedIdx.Size - 1
''				If changedDiff.Get(j) > changedDiff.Get(best) Then best = j
''			Next
''			If best <> k Then
''				Dim tmpI As Int = changedIdx.Get(k) : changedIdx.Set(k, changedIdx.Get(best)) : changedIdx.Set(best, tmpI)
''				Dim tmpD As Int = changedDiff.Get(k) : changedDiff.Set(k, changedDiff.Get(best)) : changedDiff.Set(best, tmpD)
''			End If
''		Next
''		count = maxBlocks
''	End If
''	
''	Dim payload(2 + count * 3) As Byte
''	payload(0) = Bit.And(count, 0xFF)
''	payload(1) = Bit.And(Bit.ShiftRight(count, 8), 0xFF)
''	Dim p As Int = 2
''	For k = 0 To count - 1
''		Dim idx As Int = changedIdx.Get(k)
''		Dim val As Int = Bit.And(newAvgs(idx), 0xFF)
''		payload(p) = Bit.And(idx, 0xFF)
''		payload(p + 1) = Bit.And(Bit.ShiftRight(idx, 8), 0xFF)
''		payload(p + 2) = val
''		p = p + 3
''		prevAvg(idx) = val  'l'encoder ricorda solo i blocchi che e' riuscito a inviare
''	Next
''	Return payload
''End Sub
''
'''Applica un pacchetto DELTA al canvas ricostruito lato ricevitore (lo modifica in place).
''Public Sub DecodeDelta(payload() As Byte, canvas() As Byte)
''	Dim count As Int = Bit.Or(Bit.And(payload(0), 0xFF), Bit.ShiftLeft(Bit.And(payload(1), 0xFF), 8))
''	Dim p As Int = 2
''	For k = 0 To count - 1
''		Dim idx As Int = Bit.Or(Bit.And(payload(p), 0xFF), Bit.ShiftLeft(Bit.And(payload(p + 1), 0xFF), 8))
''		Dim val As Byte = payload(p + 2)
''		canvas(idx) = val
''		p = p + 3
''	Next
''End Sub
