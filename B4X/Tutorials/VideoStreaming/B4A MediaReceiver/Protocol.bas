B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'Code Module - Protocol.bas
'FILE CONDIVISO: copiare identico sia nel progetto B4A che nel progetto B4J.
'Contiene tutte le costanti del protocollo di streaming UDP.
'
'Formato dei datagram UDP:
'
'  AUDIO (PKT_AUDIO)
'   byte 0      : PKT_AUDIO
'   byte 1..N   : payload ADPCM (vedi ADPCMCodec.bas)
'
'  VIDEO (PKT_VIDEO_JPEG) - un frame JPEG a colori spezzato in frammenti
'   byte 0      : PKT_VIDEO_JPEG
'   byte 1-2    : frameId (UInt16 little-endian, si incrementa a ogni frame)
'   byte 3      : indice del frammento (0..fragCount-1)
'   byte 4      : numero totale di frammenti del frame (1..255)
'   byte 5..N   : porzione del JPEG (max VIDEO_FRAG_SIZE byte)
'
'  VIDEO A TESSERE (PKT_VIDEO_TILE) - solo le parti dell'immagine che cambiano
'   Ogni tessera e' un piccolo JPEG indipendente, eventualmente spezzato in frammenti.
'   byte 0      : PKT_VIDEO_TILE
'   byte 1-2    : frameId   (UInt16 little-endian)
'   byte 3-4    : indice della tessera (riga * colonne + colonna)
'   byte 5      : indice del frammento
'   byte 6      : numero totale di frammenti della tessera
'   byte 7-8    : larghezza immagine intera (px)
'   byte 9-10   : altezza immagine intera (px)
'   byte 11-12  : larghezza tessera (px)
'   byte 13-14  : altezza tessera (px)
'   byte 15..N  : porzione del JPEG della tessera (max VIDEO_FRAG_SIZE byte)
'   Il ricevitore si adatta da solo ai valori nell'intestazione: il Setup sta solo sul telefono.
'
'Il ricevitore riassembla il frame quando ha tutti i frammenti; se ne manca
'anche uno solo, il frame viene scartato (il successivo e' comunque completo,
'perche' ogni JPEG e' indipendente: non esistono delta da "riparare").

Sub Process_Globals
	'Porta UDP di invio/ricezione
	Public Const UDP_PORT As Int = 51100
	
	'Destinazione dell'invio (usata solo da B4A).
	'CONSIGLIATO: mettere l'IP del PC ricevitore (es. "192.168.1.50").
	'In broadcast il Wi-Fi trasmette alla velocita' minima e senza ritrasmissioni:
	'con il video a colori si perdono molti frammenti.
	Public Const TARGET_IP As String = "255.255.255.255"
	
	'Tipi di pacchetto (primo byte di ogni datagram).
	'2 e 3 (vecchio codec a blocchi) non vengono riutilizzati di proposito.
	Public Const PKT_AUDIO As Byte = 1
	Public Const PKT_VIDEO_JPEG As Byte = 4
	Public Const PKT_VIDEO_TILE As Byte = 5
	
	'--- Parametri Audio ---
	Public Const AUDIO_SAMPLE_RATE As Int = 22050
	Public Const AUDIO_CHANNELS As Int = 1        'mono: deve combaciare con PlayDataAudio (B4J)
	Public Const AUDIO_BITS As Int = 16
	
	'--- Parametri Video ---
	'Valori di DEFAULT: sul telefono vengono sostituiti da quelli scelti nel Setup (AppSetup.bas).
	'Risoluzione di preview richiesta alla fotocamera (si sceglie la piu' vicina supportata).
	Public Const VIDEO_WIDTH As Int = 320
	Public Const VIDEO_HEIGHT As Int = 240
	Public Const JPEG_QUALITY As Int = 60          '1-100: piu' alto = piu' nitido e piu' pesante
	Public Const VIDEO_MAX_FPS As Int = 15         'limite di frame inviati al secondo
	Public Const VIDEO_FRAG_SIZE As Int = 1400     'byte di JPEG per datagram (resta sotto l'MTU)
	Public Const VIDEO_HEADER_SIZE As Int = 5
	Public Const TILE_HEADER_SIZE As Int = 15
End Sub