B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=10.7
@EndOfDesignText@


Sub Class_Globals
	
	Dim ECDSAKeyPair As JavaObject
	Private ECDSAPrivateKey As JavaObject
	Private ECDSAPublicKey As JavaObject
	Private RemoteECDSAPublicKey As JavaObject
	
	Private RSAPrivateKey As JavaObject
	Private RSAPublicKey As JavaObject
	Private RemoteRSAPublicKey As JavaObject
	
	Private MLDSAPrivateKey As JavaObject
	Private MLDSAPublicKey As JavaObject
	Private RemoteMLDSAPublicKey As JavaObject
	
	Private MLKEMPrivateKey As JavaObject
	Private MLKEMPublicKey As JavaObject
	Private RemoteMLKEPublicKey As JavaObject
	
	
	
	
End Sub

Public Sub Initialize
	EnsureBC
	
End Sub

'--------------------------------------------------
' Bouncy Castle Provider registrieren
'--------------------------------------------------
Private Sub EnsureBC
	' Bouncy Castle Provider registrieren
	Dim BC As JavaObject
	BC.InitializeNewInstance( _
            "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

	Dim Security As JavaObject
	Security.InitializeStatic("java.security.Security")

	Dim ProviderArgs(1) As Object
	ProviderArgs(0) = BC
	Security.RunMethod("addProvider", ProviderArgs)

End Sub

'gets the supported curves of BouncyCastle as a list
Public Sub GetSupportedCurves As List
	Dim Curves As List
	Curves.Initialize

	Dim BC As JavaObject
	BC.InitializeStatic("org.bouncycastle.asn1.x9.ECNamedCurveTable")

	Dim Names As JavaObject = BC.RunMethod("getNames", Null)

	Do While Names.RunMethod("hasMoreElements", Null)
		Dim CurveName As String = Names.RunMethod("nextElement", Null)
		Curves.Add(CurveName)
	Loop

	Return Curves
End Sub

Public Sub Base64Encode(InputBytes() As Byte) As String
	Dim su As StringUtils
	Return su.EncodeBase64(InputBytes)
End Sub

Public Sub Base64Decode(Base64String As String) As Byte()
	Dim su As StringUtils
	Return su.DecodeBase64(Base64String)
End Sub

'ECDSA DER (RFC 3279): ASN.1-coded signature
Public Sub ECDSASign(Message() As Byte, SignatureType As String) As String
		
	Dim BC As ByteConverter
		
	' 4. Signieren
	Dim SigClass As JavaObject
	SigClass.InitializeStatic("java.security.Signature")

	Dim Signer As JavaObject
	Signer = SigClass.RunMethod("getInstance", _
	       Array(SignatureType, "BC"))
	'       Array("SHA256withECDSA", "BC"))
	Signer.RunMethod("initSign", Array(ECDSAPrivateKey))
	Signer.RunMethod("update", Array(Message))

	Dim SignatureBytes() As Byte
	SignatureBytes = Signer.RunMethod("sign", Null)

	Dim SignatureHex As String
	SignatureHex = BC.HexFromBytes(SignatureBytes)

	Return SignatureHex
End Sub

'ECDSA Verify
Public Sub ECDSAVerify(message() As Byte, signatureHex As String, SignatureType As String,UseOwnPublicKey As Boolean) As Boolean
	
	
	Dim SigClass As JavaObject
	SigClass.InitializeStatic("java.security.Signature")
	
	Dim bc As ByteConverter
	
	Dim ReceivedSignature() As Byte
	ReceivedSignature = bc.HexToBytes(signatureHex)

	' 7. Signatur verifizieren
	Dim Verifier As JavaObject
	Verifier = SigClass.RunMethod("getInstance", _
        Array(SignatureType, "BC"))

	If UseOwnPublicKey Then 
	   Verifier.RunMethod("initVerify", Array(ECDSAPublicKey))
	Else
	   Verifier.RunMethod("initVerify", Array(RemoteECDSAPublicKey))
	End If
	
	Verifier.RunMethod("update", Array(message))

	Dim Valid As Boolean
	Valid = Verifier.RunMethod("verify", Array(ReceivedSignature))
	
	Return Valid
End Sub


Sub GetECDSASignatures As List
	Dim BC As JavaObject
	BC.InitializeNewInstance("org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

	Dim Security As JavaObject
	Security.InitializeStatic("java.security.Security")
	Security.RunMethod("addProvider", Array(BC))

	Dim Provider As JavaObject
	Provider = Security.RunMethod("getProvider", Array("BC"))

	Dim Services As JavaObject
	Services = Provider.RunMethod("getServices", Null)

	Dim Result As List
	Result.Initialize

	Dim Iterator As JavaObject
	Iterator = Services.RunMethod("iterator", Null)

	Do While Iterator.RunMethod("hasNext", Null)
		Dim Service As JavaObject
		Service = Iterator.RunMethod("next", Null)

		If Service.RunMethod("getType", Null) = "Signature" Then
			Dim Algorithm As String = Service.RunMethod("getAlgorithm", Null)

			If Algorithm.ToUpperCase.Contains("ECDSA") Then
				Result.Add(Algorithm)
			End If
		End If
	Loop

	Return Result
End Sub


'creates a shared secret with your own private key and the remote public key
Sub ECDSA_SharedSecret As String
	Try
		' Bouncy Castle Provider registrieren
		Dim BC As JavaObject
		BC.InitializeNewInstance( _
            "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

		Dim Security As JavaObject
		Security.InitializeStatic("java.security.Security")

		Dim ProviderArgs(1) As Object
		ProviderArgs(0) = BC
		Security.RunMethod("addProvider", ProviderArgs)

		Dim Secret() As Byte = CreateECDHSharedSecret(ECDSAPrivateKey, RemoteECDSAPublicKey)

		Dim ByteConv As ByteConverter
		Return ByteConv.HexFromBytes(Secret)

	Catch
		Log(LastException)
		Return Null
	End Try
End Sub

'Generate ECDSA keypair with the given curve
Public Sub GenerateECDSAKeyPair (Curve As String)

    Dim Generator As JavaObject
    Generator.InitializeStatic("java.security.KeyPairGenerator")

    Dim Args(2) As Object
    Args(0) = "EC"
    Args(1) = "BC"

    Dim KPG As JavaObject
    KPG = Generator.RunMethod("getInstance", Args)

    Dim ECSpec As JavaObject
    ECSpec.InitializeNewInstance( _
        "java.security.spec.ECGenParameterSpec", _
        Array As Object(Curve))

    Dim InitArgs(1) As Object
    InitArgs(0) = ECSpec

    KPG.RunMethod("initialize", InitArgs)

	ECDSAKeyPair=KPG.RunMethod("generateKeyPair", Null)
	ECDSAPublicKey = ECDSAKeyPair.RunMethod("getPublic", Null)
	ECDSAPrivateKey = ECDSAKeyPair.RunMethod("getPrivate", Null)
		
End Sub

'encrypts the private key with the given password
Public Sub GetECDSAEncryptedPrivateKey(Password As String) As String
	Return EncryptECDSAPrivateKey(ECDSAPrivateKey, Password)
End Sub

'decrypts the private key and loads it
Public Sub ImportECDSAEncryptedPrivateKeyPEM(PrivateKeyAsPem As String, Password As String)
	 ECDSAPrivateKey=DecryptECDSAPrivateKeyFromPEM(PrivateKeyAsPem,Password)
End Sub


Private Sub EncryptECDSAPrivateKey(PrivateKey As JavaObject, Password As String) As String

	Dim Builder As JavaObject
	Builder.InitializeNewInstance( _
        "org.bouncycastle.pkcs.PKCS8EncryptedPrivateKeyInfoBuilder", _
        Array As Object(PrivateKey.RunMethod("getEncoded", Null)))

	' AES-256-CBC
	Dim AES As JavaObject
	AES.InitializeStatic("org.bouncycastle.asn1.nist.NISTObjectIdentifiers")

	Dim AES256 As Object = AES.GetField("id_aes256_CBC")

	Dim EncryptorBuilder As JavaObject
	EncryptorBuilder.InitializeNewInstance( _
        "org.bouncycastle.pkcs.jcajce.JcePKCSPBEOutputEncryptorBuilder", _
        Array As Object(AES256))

	EncryptorBuilder.RunMethod("setProvider", Array As Object("BC"))
	EncryptorBuilder.RunMethod("setIterationCount", Array As Object(200000))

	Dim JString As JavaObject
	JString.InitializeNewInstance("java.lang.String", Array As Object(Password))

	Dim CharArray As Object
	CharArray = JString.RunMethod("toCharArray", Null)

	Dim Encryptor As JavaObject
	Encryptor = EncryptorBuilder.RunMethod("build", _
        Array As Object(CharArray))

	Dim EncryptedInfo As JavaObject
	EncryptedInfo = Builder.RunMethod("build", Array As Object(Encryptor))
	
	'Return EncryptedKeyToPEM(EncryptedInfo.RunMethod("getEncoded", Null))
	Dim EncPK() As Byte=EncryptedInfo.RunMethod("getEncoded", Null)
	
	
	Dim EncryptedInfo As JavaObject
	EncryptedInfo.InitializeNewInstance( _
        "org.bouncycastle.pkcs.PKCS8EncryptedPrivateKeyInfo", _
        Array As Object(EncPK))

	Dim StringWriter As JavaObject
	StringWriter.InitializeNewInstance("java.io.StringWriter", Null)

	Dim PemWriter As JavaObject
	PemWriter.InitializeNewInstance( _
        "org.bouncycastle.openssl.jcajce.JcaPEMWriter", _
        Array As Object(StringWriter))

	PemWriter.RunMethod("writeObject", Array As Object(EncryptedInfo))
	PemWriter.RunMethod("flush", Null)
	PemWriter.RunMethod("close", Null)

	Return StringWriter.RunMethod("toString", Null)


End Sub

'decrypts the encrypted private key with the given password
Public Sub DecryptECDSAPrivateKeyFromPEM(PEM As String, Password As String) As JavaObject

	' PEM einlesen
	Dim Reader As JavaObject
	Reader.InitializeNewInstance("java.io.StringReader", Array As Object(PEM))

	Dim PemReader As JavaObject
	PemReader.InitializeNewInstance( _
        "org.bouncycastle.openssl.PEMParser", Array As Object(Reader))

	Dim EncryptedInfo As JavaObject
	EncryptedInfo = PemReader.RunMethod("readObject", Null)

	PemReader.RunMethod("close", Null)

	' Passwort in char[] umwandeln
	Dim JPassword As JavaObject
	JPassword.InitializeNewInstance("java.lang.String", Array As Object(Password))

	Dim PasswordChars As Object
	PasswordChars = JPassword.RunMethod("toCharArray", Null)

	' Decryptor erstellen
	Dim DecryptorBuilder As JavaObject
	DecryptorBuilder.InitializeNewInstance( _
        "org.bouncycastle.pkcs.jcajce.JcePKCSPBEInputDecryptorProviderBuilder", Null)

	DecryptorBuilder.RunMethod("setProvider", Array As Object("BC"))

	Dim Decryptor As Object
	Decryptor = DecryptorBuilder.RunMethod("build", Array As Object(PasswordChars))

	' PKCS#8 entschlüsseln
	Dim PrivateKeyInfo As JavaObject
	PrivateKeyInfo = EncryptedInfo.RunMethod("decryptPrivateKeyInfo", _
        Array As Object(Decryptor))

	' Java PrivateKey erzeugen
	Dim KeyFactory As JavaObject
	KeyFactory.InitializeStatic("java.security.KeyFactory")

	Dim KF As JavaObject
	KF = KeyFactory.RunMethod("getInstance", Array As Object("EC", "BC"))

	Dim PKCS8Spec As JavaObject
	PKCS8Spec.InitializeNewInstance( _
        "java.security.spec.PKCS8EncodedKeySpec", _
        Array As Object(PrivateKeyInfo.RunMethod("getEncoded", Null)))

	Dim PrivateKey As JavaObject
	PrivateKey = KF.RunMethod("generatePrivate", Array As Object(PKCS8Spec))

	Return PrivateKey

End Sub

Public Sub EncryptedKeyToPEM(EncryptedKey() As Byte) As String

	Dim EncryptedInfo As JavaObject
	EncryptedInfo.InitializeNewInstance( _
        "org.bouncycastle.pkcs.PKCS8EncryptedPrivateKeyInfo", _
        Array As Object(EncryptedKey))

	Dim StringWriter As JavaObject
	StringWriter.InitializeNewInstance("java.io.StringWriter", Null)

	Dim PemWriter As JavaObject
	PemWriter.InitializeNewInstance( _
        "org.bouncycastle.openssl.jcajce.JcaPEMWriter", _
        Array As Object(StringWriter))

	PemWriter.RunMethod("writeObject", Array As Object(EncryptedInfo))
	PemWriter.RunMethod("flush", Null)
	PemWriter.RunMethod("close", Null)

	Return StringWriter.RunMethod("toString", Null)

End Sub

Private Sub PEMToEncryptedKey(PEM As String) As Byte()

	Dim Reader As JavaObject
	Reader.InitializeNewInstance( _
        "java.io.StringReader", Array As Object(PEM))

	Dim PemReader As JavaObject
	PemReader.InitializeNewInstance( _
        "org.bouncycastle.openssl.PEMParser", _
        Array As Object(Reader))

	Dim EncryptedInfo As JavaObject
	EncryptedInfo = PemReader.RunMethod("readObject", Null)

	Dim Encoded() As Byte
	Encoded = EncryptedInfo.RunMethod("getEncoded", Null)

	PemReader.RunMethod("close", Null)

	Return Encoded

End Sub

' Berechnet das gemeinsame ECDH Secret
Private Sub CreateECDHSharedSecret(PrivateKey As JavaObject, _
                       PublicKey As JavaObject) As Byte()

    Dim KAClass As JavaObject
    KAClass.InitializeStatic("javax.crypto.KeyAgreement")

    Dim Args(2) As Object
    Args(0) = "ECDH"
    Args(1) = "BC"

    Dim KA As JavaObject
    KA = KAClass.RunMethod("getInstance", Args)

    Dim InitArgs(1) As Object
    InitArgs(0) = PrivateKey

    KA.RunMethod("init", InitArgs)

    Dim PhaseArgs(2) As Object
    PhaseArgs(0) = PublicKey
    PhaseArgs(1) = True

    KA.RunMethod("doPhase", PhaseArgs)

    Return KA.RunMethod("generateSecret", Null)

End Sub


Public Sub GetPublicECDSAKeyAsPEMString As String
	' X.509 SubjectPublicKeyInfo DER
	'ECDSAPublicKey = ECDSAKeyPair.RunMethod("getPublic", Null)
	Dim Encoded() As Byte = ECDSAPublicKey.RunMethod("getEncoded", Null)

	' Base64 erzeugen
	Dim Base64 As JavaObject
	Base64.InitializeStatic("java.util.Base64")

	Dim Encoder As JavaObject
	Encoder = Base64.RunMethod("getEncoder", Null)

	Dim B64 As String = Encoder.RunMethod("encodeToString", _
        Array As Object(Encoded))

	' PEM mit 64 Zeichen pro Zeile aufbauen
	Dim PEM As StringBuilder
	PEM.Initialize

	PEM.Append("-----BEGIN PUBLIC KEY-----").Append(CRLF)

	For i = 0 To B64.Length - 1 Step 64
		Dim Ende As Int = Min(i + 64, B64.Length)
		PEM.Append(B64.SubString2(i, Ende)).Append(CRLF)
	Next

	PEM.Append("-----END PUBLIC KEY-----").Append(CRLF)

	Return PEM.ToString
	
End Sub

Public Sub GetPrivateECDSAKeyAsPEMString As String
	Try
		'ECDSAPrivateKey = ECDSAKeyPair.RunMethod("getPrivate", Null)
		Dim KeyBytes() As Byte = ECDSAPrivateKey.RunMethod("getEncoded", Null)

		Dim Base64 As JavaObject
		Base64.InitializeStatic("java.util.Base64")

		Dim Encoder As JavaObject
		Encoder = Base64.RunMethod("getEncoder", Null)

		Dim Encoded As String
		Encoded = Encoder.RunMethod("encodeToString", Array(KeyBytes))

		Dim PEM As String = "-----BEGIN PRIVATE KEY-----" & CRLF

		For i = 0 To Encoded.Length - 1 Step 64
			PEM = PEM & Encoded.SubString2(i, Min(i + 64, Encoded.Length)) & CRLF
		Next

		PEM = PEM & "-----END PRIVATE KEY-----" & CRLF

		Return PEM

	Catch
		Log("ExportPrivateKeyPEM: " & LastException)
		Return ""
	End Try
End Sub


'
Public Sub HashData(data() As Byte, HashAlgo As String) As Byte()

	Try
		' String in Bytes umwandeln
		
		' MessageDigest mit Bouncy Castle
		Dim MD As JavaObject
		MD.InitializeStatic("java.security.MessageDigest")

		Dim Digest As JavaObject
		Digest = MD.RunMethod("getInstance", _
            Array(HashAlgo, "BC"))

		' Hash erzeugen
		Dim Hash() As Byte
		Hash = Digest.RunMethod("digest", Array(data))

		Return Hash

	Catch
		Log(LastException)
		Return Null
	End Try

End Sub


'Import ECDSA keys

'Private Sub InitializeECDSA
'    Dim ProviderClass As JavaObject
'    ProviderClass.InitializeNewInstance( _
'        "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)
'
'    BCProvider = ProviderClass
'
'    Dim Security As JavaObject
'    Security.InitializeStatic("java.security.Security")
'    Security.RunMethod("addProvider", Array(BCProvider))
'End Sub

' Imports a private key in PEM format
Public Sub ImportECDSAPrivateKey(PEM As String) As JavaObject
    Try
        Dim StringReader As JavaObject
        StringReader.InitializeNewInstance( _
            "java.io.StringReader", Array(PEM))

        Dim Parser As JavaObject
        Parser.InitializeNewInstance( _
            "org.bouncycastle.openssl.PEMParser", Array(StringReader))

        Dim KeyObject As Object = Parser.RunMethod("readObject", Null)
        Parser.RunMethod("close", Null)

        Dim Converter As JavaObject
        Converter.InitializeNewInstance( _
            "org.bouncycastle.openssl.jcajce.JcaPEMKeyConverter", Null)

        Converter.RunMethod("setProvider", Array("BC"))

        Dim KeyPair As JavaObject
        Dim ObjectClass As String = KeyObject

        If ObjectClass.Contains("PEMKeyPair") Then
            KeyPair = Converter.RunMethod("getKeyPair", Array(KeyObject))
            ECDSAPrivateKey = KeyPair.GetField("getPrivate")
        Else
            ECDSAPrivateKey = Converter.RunMethod("getPrivateKey", Array(KeyObject))
        End If

        Return ECDSAPrivateKey
    Catch
        Log(LastException)
		Return Null
    End Try
End Sub

' imports a public key in PEM format
Public Sub ImportECDSAPublicKey(PEM As String) As Boolean
    Try
        Dim StringReader As JavaObject
        StringReader.InitializeNewInstance( _
            "java.io.StringReader", Array(PEM))

        Dim Parser As JavaObject
        Parser.InitializeNewInstance( _
            "org.bouncycastle.openssl.PEMParser", Array(StringReader))

        Dim KeyObject As Object = Parser.RunMethod("readObject", Null)
        Parser.RunMethod("close", Null)

        Dim Converter As JavaObject
        Converter.InitializeNewInstance( _
            "org.bouncycastle.openssl.jcajce.JcaPEMKeyConverter", Null)

        Converter.RunMethod("setProvider", Array("BC"))

        ECDSAPublicKey = Converter.RunMethod("getPublicKey", Array(KeyObject))

        Return True
    Catch
        Log(LastException)
		Return False
	End Try
End Sub

' imports the remote/foreign public key in PEM format
Public Sub ImportRemoteECDSAPublicKey(PEM As String)
    Try
        Dim StringReader As JavaObject
        StringReader.InitializeNewInstance( _
            "java.io.StringReader", Array(PEM))

        Dim Parser As JavaObject
        Parser.InitializeNewInstance( _
            "org.bouncycastle.openssl.PEMParser", Array(StringReader))

        Dim KeyObject As Object = Parser.RunMethod("readObject", Null)
        Parser.RunMethod("close", Null)

        Dim Converter As JavaObject
        Converter.InitializeNewInstance( _
            "org.bouncycastle.openssl.jcajce.JcaPEMKeyConverter", Null)

        Converter.RunMethod("setProvider", Array("BC"))

        RemoteECDSAPublicKey = Converter.RunMethod("getPublicKey", Array(KeyObject))
    Catch
		Log(LastException)
	End Try
End Sub

'generates a 6 digit OTP. Secret must be Base32 encoded
Public Sub GenerateTOTP(SecretBytes() As Byte) As String
	Dim JavaxMac As JavaObject
	JavaxMac.InitializeStatic("javax.crypto.Mac")

	Dim Mac As JavaObject
	Mac = JavaxMac.RunMethod("getInstance", Array("HmacSHA1"))

	Dim KeySpec As JavaObject
	KeySpec.InitializeNewInstance("javax.crypto.spec.SecretKeySpec", _
        Array(SecretBytes, "HmacSHA1"))

	Mac.RunMethod("init", Array(KeySpec))

	' Aktueller Unix-Zeitstempel
	Dim UnixTime As Long = DateTime.Now / 1000

	' Zeitfenster: 30 Sekunden
	Dim Counter As Long = Floor(UnixTime / 30)

	' Counter als 8 Byte Big Endian
	Dim Data(8) As Byte
	For i = 7 To 0 Step -1
		Data(i) = Bit.And(Counter, 255)
		Counter = Bit.UnsignedShiftRight(Counter, 8)
	Next

	Dim Hash() As Byte = Mac.RunMethod("doFinal", Array(Data))

	' Dynamic Truncation
	Dim Offset As Int = Bit.And(Hash(19), 15)

	Dim Binary As Long = _
        Bit.And(Hash(Offset), 127) * 16777216 + _
        Bit.And(Hash(Offset + 1), 255) * 65536 + _
        Bit.And(Hash(Offset + 2), 255) * 256 + _
        Bit.And(Hash(Offset + 3), 255)

	Dim OTP As Long = Binary Mod 1000000

	Return NumberFormat2(OTP, 6, 0,0,False)
End Sub

'Base32 encode
Public Sub Base32Encode(Data() As Byte) As String
	Dim Alphabet As String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"

	Dim Result As StringBuilder
	Result.Initialize

	Dim Buffer As Long = 0
	Dim BitsLeft As Int = 0

	For Each B As Byte In Data
		Buffer = Bit.Or(Bit.ShiftLeft(Buffer, 8), Bit.And(B, 255))
		BitsLeft = BitsLeft + 8

		Do While BitsLeft >= 5
			BitsLeft = BitsLeft - 5

			Dim Index As Int = Bit.And( _
                Bit.UnsignedShiftRight(Buffer, BitsLeft), 31)

			Result.Append(Alphabet.CharAt(Index))
		Loop
	Next

	If BitsLeft > 0 Then
		Dim Index As Int = Bit.And( _
            Bit.ShiftLeft(Buffer, 5 - BitsLeft), 31)

		Result.Append(Alphabet.CharAt(Index))
	End If

	Return Result.ToString
End Sub

Sub Base32Decode(Encoded As String) As Byte()
	Private Alphabet As String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"
	Private Cleaned As String = Encoded.ToUpperCase.Replace("=", "").Replace(" ", "").Replace(CRLF, "")

	Private Result As List
	Result.Initialize

	Private Buffer As Int = 0
	Private BitsLeft As Int = 0

	For i = 0 To Cleaned.Length - 1
		Private c As String = Cleaned.CharAt(i)
		Private Value As Int = Alphabet.IndexOf(c)

		If Value = -1 Then
			Log("Ungültiges Base32-Zeichen: " & c)
			Return Array As Byte()
		End If

		Buffer = Bit.Or(Bit.ShiftLeft(Buffer, 5), Value)
		BitsLeft = BitsLeft + 5

		If BitsLeft >= 8 Then
			BitsLeft = BitsLeft - 8
			Private b As Int = Bit.And(Bit.ShiftRight(Buffer, BitsLeft), 255)
			Result.Add(b)
			Buffer = Bit.And(Buffer, Bit.ShiftLeft(1, BitsLeft) - 1)
		End If
	Next

	Private Output(Result.Size) As Byte

	For i = 0 To Result.Size - 1
		Output(i) = Result.Get(i)
	Next

	Return Output
End Sub

'Generates the data used in a QRCode for an authenticator app (SHA1, 6 digits, 30 seconds) based on the Unix timestamp
'The secret must be Base32 encoded!
Public Sub GenerateOAUTHQRCodeDataForOTP (AppName As String,Username As String,SecretBase32 As String, Issuer As String) As String
	Dim QRCodeData As String=$"otpauth://totp/${AppName}:${Username}?secret=${SecretBase32}&issuer=${Issuer}&algorithm=SHA1&digits=6&period=30"$
	'otpauth://totp/MeineApp:user@example.com?secret=MFRGGZDFMZTWQ2LK&issuer=MeineApp&algorithm=SHA1&digits=6&period=30
	Return QRCodeData
End Sub

Sub ReadCertificateFromPEM(PEMString As String) As Map

	Dim Result As Map
	Result.Initialize

	Try
		' PEM-String in einen Reader umwandeln
		Dim StringReader As JavaObject
		StringReader.InitializeNewInstance( _
            "java.io.StringReader", Array(PEMString))

		' PEMParser erzeugen
		Dim Parser As JavaObject
		Parser.InitializeNewInstance( _
            "org.bouncycastle.openssl.PEMParser", _
            Array(StringReader))

		' Zertifikat einlesen
		Dim Cert As JavaObject
		Cert = Parser.RunMethod("readObject", Null)

		Parser.RunMethod("close", Null)

		If Cert.IsInitialized = False Then
			Result.Put("Error", "Kein gültiges PEM-Zertifikat gefunden")
			Return Result
		End If

		' Zertifikatsinformationen
		Dim Subject As JavaObject
		Subject = Cert.RunMethod("getSubject", Null)
		Result.Put("Subject", Subject.RunMethod("toString", Null))

		Dim Issuer As JavaObject
		Issuer = Cert.RunMethod("getIssuer", Null)
		Result.Put("Issuer", Issuer.RunMethod("toString", Null))

		Dim SerialNumber As JavaObject
		SerialNumber = Cert.RunMethod("getSerialNumber", Null)
		Result.Put("SerialNumber", SerialNumber.RunMethod("toString", Null))

		Result.Put("Version", Cert.RunMethod("getVersionNumber", Null))

		Dim NotBefore As JavaObject
		NotBefore = Cert.RunMethod("getNotBefore", Null)
		Result.Put("NotBefore", NotBefore.RunMethod("toString", Null))

		Dim NotAfter As JavaObject
		NotAfter = Cert.RunMethod("getNotAfter", Null)
		Result.Put("NotAfter", NotAfter.RunMethod("toString", Null))

		Dim SignatureAlgorithm As JavaObject
		SignatureAlgorithm = Cert.RunMethod("getSignatureAlgorithm", Null)
		Result.Put("SignatureAlgorithm", SignatureAlgorithm.RunMethod("toString", Null))

		' Aktuelle Gültigkeit prüfen
		Dim CurrentDate As JavaObject
		CurrentDate.InitializeNewInstance("java.util.Date", Null)

		Dim IsValid As Boolean
		IsValid = Cert.RunMethod("isValidOn", Array(CurrentDate))

		Result.Put("IsValid", IsValid)

		Result.Put("Error", "")
		
		'########
		' BouncyCastle Provider registrieren
		Dim Security As JavaObject
		Security.InitializeStatic("java.security.Security")

		Dim BC As JavaObject
		BC.InitializeNewInstance( _
    "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

		Security.RunMethod("addProvider", Array(BC))

		' X509Certificate erzeugen
		Dim Converter As JavaObject
		Converter.InitializeNewInstance( _
    "org.bouncycastle.cert.jcajce.JcaX509CertificateConverter", Null)

		Converter = Converter.RunMethod("setProvider", Array("BC"))

		Dim JavaCert As JavaObject
		JavaCert = Converter.RunMethod("getCertificate", Array(Cert))

		' SHA-256 Fingerprint
		Dim MD As JavaObject
		MD.InitializeStatic("java.security.MessageDigest")

		Dim Digest As JavaObject
		Digest = MD.RunMethod("getInstance", Array("SHA-256"))

		Dim Encoded() As Byte
		Encoded = JavaCert.RunMethod("getEncoded", Null)

		Dim Hash() As Byte
		Hash = Digest.RunMethod("digest", Array(Encoded))

		Dim Hex As JavaObject
		Hex.InitializeStatic("org.bouncycastle.util.encoders.Hex")

		Dim Fingerprint As String
		Fingerprint = Hex.RunMethod("toHexString", Array(Hash))

		Result.Put("SHA256", Fingerprint.ToUpperCase)

		' Public Key
		Dim PublicKey As JavaObject
		PublicKey = JavaCert.RunMethod("getPublicKey", Null)

		Dim Algorithm As String
		Algorithm = PublicKey.RunMethod("getAlgorithm", Null)

		Result.Put("PublicKeyAlgorithm", Algorithm)

		' Schlüssellänge
		Dim KeyLength As Int = 0

		Select Algorithm.ToUpperCase

			Case "RSA"
				Dim Modulus As JavaObject
				Modulus = PublicKey.RunMethod("getModulus", Null)
				KeyLength = Modulus.RunMethod("bitLength", Null)

			Case "EC"
				Dim Params As JavaObject
				Params = PublicKey.RunMethod("getParams", Null)

				Dim Curve As JavaObject
				Curve = Params.RunMethod("getCurve", Null)

				Dim Field As JavaObject
				Field = Curve.RunMethod("getField", Null)

				KeyLength = Field.RunMethod("getFieldSize", Null)

			Case "DSA"
				Dim Params As JavaObject
				Params = PublicKey.RunMethod("getParams", Null)

				Dim P As JavaObject
				P = Params.RunMethod("getP", Null)

				KeyLength = P.RunMethod("bitLength", Null)

		End Select

		Result.Put("KeyLength", KeyLength)
		
		'########

	Catch
		Result.Put("Error", LastException.Message)
	End Try

	Return Result

End Sub


Sub ExtractPublicKeyfromCertificatePEM(CertificatePEM As String) As String

    Try
        ' PEM-String einlesen
        Dim Reader As JavaObject
        Reader.InitializeNewInstance( _
            "java.io.StringReader", Array(CertificatePEM))

        Dim PemReader As JavaObject
        PemReader.InitializeNewInstance( _
            "org.bouncycastle.util.io.pem.PemReader", Array(Reader))

        Dim PemObject As JavaObject
        PemObject = PemReader.RunMethod("readPemObject", Null)

        PemReader.RunMethod("close", Null)

        If PemObject.IsInitialized = False Then Return ""

        ' DER-Daten des Zertifikats
        Dim CertBytes() As Byte
        CertBytes = PemObject.RunMethod("getContent", Null)

        ' BouncyCastle X509CertificateHolder
        Dim CertHolder As JavaObject
        CertHolder.InitializeNewInstance( _
            "org.bouncycastle.cert.X509CertificateHolder", _
            Array(CertBytes))

        ' SubjectPublicKeyInfo extrahieren
        Dim SPKI As JavaObject
        SPKI = CertHolder.RunMethod("getSubjectPublicKeyInfo", Null)

        ' DER-kodieren
        Dim PublicKeyBytes() As Byte
        PublicKeyBytes = SPKI.RunMethod("getEncoded", Null)

        ' Public Key als PEM schreiben
        Dim StringWriter As JavaObject
        StringWriter.InitializeNewInstance( _
            "java.io.StringWriter", Null)

        Dim PemWriter As JavaObject
        PemWriter.InitializeNewInstance( _
            "org.bouncycastle.util.io.pem.PemWriter", _
            Array(StringWriter))

        Dim PemKey As JavaObject
        PemKey.InitializeNewInstance( _
            "org.bouncycastle.util.io.pem.PemObject", _
            Array("PUBLIC KEY", PublicKeyBytes))

        PemWriter.RunMethod("writeObject", Array(PemKey))
        PemWriter.RunMethod("close", Null)

        Return StringWriter.RunMethod("toString", Null)

    Catch
        Log("BouncyCastle-Fehler: " & LastException.Message)
		Return ""
	End Try

End Sub

Sub GenerateRSAKeyPair (Bits As Int)

	Dim Security As JavaObject
	Security.InitializeStatic("java.security.Security")

	Dim BC As JavaObject
	BC.InitializeNewInstance( _
        "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

	Security.RunMethod("addProvider", Array(BC))

	Dim KPG As JavaObject
	KPG.InitializeStatic("java.security.KeyPairGenerator")

	Dim Generator As JavaObject
	Generator = KPG.RunMethod("getInstance", Array("RSA", "BC"))

	Generator.RunMethod("initialize", Array(Bits))

	Dim KeyPair As JavaObject
	KeyPair = Generator.RunMethod("generateKeyPair", Null)

	
	RSAPrivateKey = KeyPair.RunMethod("getPrivate", Null)

	RSAPublicKey = KeyPair.RunMethod("getPublic", Null)


End Sub

Sub ExportRSAPrivateKeyPEM As String

	Dim SU As StringUtils

	Dim KeyBytes() As Byte
	KeyBytes = RSAPrivateKey.RunMethod("getEncoded", Null)


	Return "-----BEGIN PRIVATE KEY-----" & Chr(10) & _
        FormatRSAPEM(SU.EncodeBase64(KeyBytes)) & Chr(10) & _
        "-----END PRIVATE KEY-----"

End Sub

Sub ExportRSAPublicKeyPEM As String

	Dim SU As StringUtils	

	Dim KeyBytes() As Byte
	KeyBytes = RSAPublicKey.RunMethod("getEncoded", Null)

	Return "-----BEGIN PUBLIC KEY-----" & Chr(10) & _
        FormatRSAPEM(SU.EncodeBase64(KeyBytes)) & Chr(10) & _
        "-----END PUBLIC KEY-----"

End Sub

Sub FormatRSAPEM(Data As String) As String

	Dim Result As StringBuilder
	Result.Initialize

	For i = 0 To Data.Length - 1 Step 64
		Result.Append(Data.SubString2(i, Min(i + 64, Data.Length)))
		Result.Append(CRLF)
	Next

	Return Result.ToString.Trim

End Sub

Sub ImportPrivateRSAKeyPEM(PEM As String)

	PEM = PEM.Replace("-----BEGIN PRIVATE KEY-----", "")
	PEM = PEM.Replace("-----END PRIVATE KEY-----", "")
	PEM = PEM.Replace(CRLF, "")
	PEM = PEM.Replace(Chr(10), "")
	PEM = PEM.Replace(Chr(13), "")
	PEM = PEM.Trim

	Dim Base64 As JavaObject
	Base64.InitializeStatic("java.util.Base64")

	Dim Decoder As JavaObject
	Decoder = Base64.RunMethod("getDecoder", Null)

	Dim KeyBytes() As Byte
	KeyBytes = Decoder.RunMethod("decode", Array(PEM))

	Dim KeySpec As JavaObject
	KeySpec.InitializeNewInstance( _
        "java.security.spec.PKCS8EncodedKeySpec", _
        Array(KeyBytes))

	Dim Factory As JavaObject
	Factory.InitializeStatic("java.security.KeyFactory")

	Dim RSA As JavaObject
	RSA = Factory.RunMethod("getInstance", Array("RSA", "BC"))

	RSAPrivateKey= RSA.RunMethod("generatePrivate", Array(KeySpec))

End Sub

Sub ImportPublicRSAKeyPEM(PEM As String)

	PEM = PEM.Replace("-----BEGIN PUBLIC KEY-----", "")
	PEM = PEM.Replace("-----END PUBLIC KEY-----", "")
	PEM = PEM.Replace(CRLF, "")
	PEM = PEM.Replace(Chr(10), "")
	PEM = PEM.Replace(Chr(13), "")
	PEM = PEM.Trim

	Dim Base64 As JavaObject
	Base64.InitializeStatic("java.util.Base64")

	Dim Decoder As JavaObject
	Decoder = Base64.RunMethod("getDecoder", Null)

	Dim KeyBytes() As Byte
	KeyBytes = Decoder.RunMethod("decode", Array(PEM))

	Dim KeySpec As JavaObject
	KeySpec.InitializeNewInstance( _
        "java.security.spec.X509EncodedKeySpec", _
        Array(KeyBytes))

	Dim Factory As JavaObject
	Factory.InitializeStatic("java.security.KeyFactory")

	Dim RSA As JavaObject
	RSA = Factory.RunMethod("getInstance", Array("RSA", "BC"))

	RSAPublicKey= RSA.RunMethod("generatePublic", Array(KeySpec))

End Sub

Public Sub ImportRemotePublicRSAKeyPEM(PEM As String)

	PEM = PEM.Replace("-----BEGIN PUBLIC KEY-----", "")
	PEM = PEM.Replace("-----END PUBLIC KEY-----", "")
	PEM = PEM.Replace(CRLF, "")
	PEM = PEM.Replace(Chr(10), "")
	PEM = PEM.Replace(Chr(13), "")
	PEM = PEM.Trim

	Dim Base64 As JavaObject
	Base64.InitializeStatic("java.util.Base64")

	Dim Decoder As JavaObject
	Decoder = Base64.RunMethod("getDecoder", Null)

	Dim KeyBytes() As Byte
	KeyBytes = Decoder.RunMethod("decode", Array(PEM))

	Dim KeySpec As JavaObject
	KeySpec.InitializeNewInstance( _
        "java.security.spec.X509EncodedKeySpec", _
        Array(KeyBytes))

	Dim Factory As JavaObject
	Factory.InitializeStatic("java.security.KeyFactory")

	Dim RSA As JavaObject
	RSA = Factory.RunMethod("getInstance", Array("RSA", "BC"))

	RemoteRSAPublicKey= RSA.RunMethod("generatePublic", Array(KeySpec))

End Sub

Sub RSASign(Data() As Byte) As String

	Dim SignatureClass As JavaObject
	SignatureClass.InitializeStatic("java.security.Signature")

	Dim Signer As JavaObject
	Signer = SignatureClass.RunMethod("getInstance", _
        Array("SHA256withRSA", "BC"))

	Signer.RunMethod("initSign", Array(RSAPrivateKey))
	Signer.RunMethod("update", Array(Data))

	Dim SignatureBytes() As Byte
	SignatureBytes = Signer.RunMethod("sign", Null)

	' Base64 kodieren
	Dim Base64 As JavaObject
	Base64.InitializeStatic("java.util.Base64")

	Dim Encoder As JavaObject
	Encoder = Base64.RunMethod("getEncoder", Null)

	Return Encoder.RunMethod("encodeToString", _
        Array(SignatureBytes))

End Sub

Sub RSAVerify(Data() As Byte, _
              SignatureText As String,UseOwnPublicKey As Boolean) As Boolean

	Try
		' Base64 dekodieren
		Dim Base64 As JavaObject
		Base64.InitializeStatic("java.util.Base64")

		Dim Decoder As JavaObject
		Decoder = Base64.RunMethod("getDecoder", Null)

		Dim SignatureBytes() As Byte
		SignatureBytes = Decoder.RunMethod("decode", _
            Array(SignatureText))

		' Signatur prüfen
		Dim SignatureClass As JavaObject
		SignatureClass.InitializeStatic("java.security.Signature")

		Dim Verifier As JavaObject
		Verifier = SignatureClass.RunMethod("getInstance", _
            Array("SHA256withRSA", "BC"))

		If UseOwnPublicKey Then 
			Verifier.RunMethod("initVerify", Array(RSAPublicKey))
		Else 
			Verifier.RunMethod("initVerify", Array(RemoteRSAPublicKey))
		End If
		
		Verifier.RunMethod("update", Array(Data))

		Return Verifier.RunMethod("verify", _
            Array(SignatureBytes))

	Catch
		Log("RSA Verify Fehler: " & LastException.Message)
		Return False
	End Try

End Sub



Sub RSAEncrypt(Data() As Byte) As String

	Dim CipherClass As JavaObject
	CipherClass.InitializeStatic("javax.crypto.Cipher")

	Dim Cipher As JavaObject
	Cipher = CipherClass.RunMethod("getInstance", _
        Array("RSA/ECB/OAEPWithSHA-256AndMGF1Padding", "BC"))

	Dim Params As JavaObject
	Params = CreateOAEPParameters

	' ENCRYPT_MODE = 1
	Cipher.RunMethod("init", Array(1, RSAPublicKey, Params))

	Dim Encrypted() As Byte
	Encrypted = Cipher.RunMethod("doFinal", Array(Data))

	' Base64 kodieren
	Dim Base64 As JavaObject
	Base64.InitializeStatic("java.util.Base64")

	Dim Encoder As JavaObject
	Encoder = Base64.RunMethod("getEncoder", Null)

	Return Encoder.RunMethod("encodeToString", Array(Encrypted))

End Sub

Sub RSADecrypt(EncryptedText As String) As Byte()

	' Base64 dekodieren
	Dim Base64 As JavaObject
	Base64.InitializeStatic("java.util.Base64")

	Dim Decoder As JavaObject
	Decoder = Base64.RunMethod("getDecoder", Null)

	Dim Encrypted() As Byte
	Encrypted = Decoder.RunMethod("decode", Array(EncryptedText))

	Dim CipherClass As JavaObject
	CipherClass.InitializeStatic("javax.crypto.Cipher")

	Dim Cipher As JavaObject
	Cipher = CipherClass.RunMethod("getInstance", _
        Array("RSA/ECB/OAEPWithSHA-256AndMGF1Padding", "BC"))

	Dim Params As JavaObject
	Params = CreateOAEPParameters

	' DECRYPT_MODE = 2
	Cipher.RunMethod("init", Array(2, RSAPrivateKey, Params))

	Dim Decrypted() As Byte
	Decrypted = Cipher.RunMethod("doFinal", Array(Encrypted))

	Return Decrypted

End Sub

Sub CreateOAEPParameters As JavaObject

	Dim MGF As JavaObject
	MGF.InitializeStatic("java.security.spec.MGF1ParameterSpec")

	Dim MGF256 As Object
	MGF256 = MGF.GetField("SHA256")

	Dim PS As JavaObject
	PS.InitializeStatic("javax.crypto.spec.PSource$PSpecified")

	Dim DefaultPS As Object
	DefaultPS = PS.GetField("DEFAULT")

	Dim Params As JavaObject
	Params.InitializeNewInstance( _
        "javax.crypto.spec.OAEPParameterSpec", _
        Array("SHA-256", "MGF1", MGF256, DefaultPS))

	Return Params

End Sub


'Public Sub Initialize
'    ' BouncyCastle Provider laden
'	Dim BC As JavaObject
'    Dim Security As JavaObject
'    Security.InitializeStatic("java.security.Security")
'
'    Dim BCClass As JavaObject
'    BCClass.InitializeNewInstance( _
'        "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)
'
'    Security.RunMethod("addProvider", Array(BCClass))
'End Sub

' Verschlüsseln
' Rückgabe: Base64(Nonce + Ciphertext + Authentication Tag)
Public Sub EncryptAESGCM(Data As String, Key() As Byte) As String
	Dim su As StringUtils
    If Key.Length <> 32 Then
        Log("AES-256 benötigt einen Schlüssel mit 32 Bytes.")
        Return ""
    End If

    Try
        Dim Random As JavaObject
        Random.InitializeNewInstance("java.security.SecureRandom", Null)

        ' 12 Byte Nonce erzeugen
        Dim Nonce(12) As Byte
        Random.RunMethod("nextBytes", Array(Nonce))

        ' AES-GCM Cipher
        Dim Cipher As JavaObject
        Cipher.InitializeStatic("javax.crypto.Cipher")

        Dim C As JavaObject
        C = Cipher.RunMethod("getInstance", _
            Array("AES/GCM/NoPadding", "BC"))

        ' AES Key
        Dim SecretKey As JavaObject
        SecretKey.InitializeNewInstance( _
            "javax.crypto.spec.SecretKeySpec", _
            Array(Key, "AES"))

        ' GCM Parameter: 128 Bit Authentication Tag
        Dim GCM As JavaObject
        GCM.InitializeNewInstance( _
            "javax.crypto.spec.GCMParameterSpec", _
            Array(128, Nonce))

        ' Verschlüsselung initialisieren
        C.RunMethod("init", Array(1, SecretKey, GCM))

        Dim Input() As Byte
        Input = Data.GetBytes("UTF8")

        Dim Encrypted() As Byte
        Encrypted = C.RunMethod("doFinal", Array(Input))

        ' Nonce + Ciphertext + Tag zusammenfügen
        Dim Output(Nonce.Length + Encrypted.Length) As Byte
        Bit.ArrayCopy(Nonce, 0, Output, 0, Nonce.Length)
        Bit.ArrayCopy(Encrypted, 0, Output, Nonce.Length, Encrypted.Length)

        Return su.EncodeBase64(Output)

    Catch
        Log(LastException)
        Return ""
    End Try
End Sub

' Entschlüsseln
Public Sub DecryptAESGCM(EncryptedBase64 As String, Key() As Byte) As String
    If Key.Length <> 32 Then Return ""

    Try
        
		Dim su As StringUtils
		Dim Input() As Byte
        Input = su.DecodeBase64(EncryptedBase64)

        If Input.Length < 28 Then Return ""

        ' Nonce extrahieren
        Dim Nonce(12) As Byte
        Bit.ArrayCopy(Input, 0, Nonce, 0, 12)

        ' Ciphertext inklusive Authentication Tag
        Dim Encrypted(Input.Length - 12) As Byte
        Bit.ArrayCopy(Input, 12, Encrypted, 0, Encrypted.Length)

        ' AES-GCM Cipher
        Dim Cipher As JavaObject
        Cipher.InitializeStatic("javax.crypto.Cipher")

        Dim C As JavaObject
        C = Cipher.RunMethod("getInstance", _
            Array("AES/GCM/NoPadding", "BC"))

        ' AES Key
        Dim SecretKey As JavaObject
        SecretKey.InitializeNewInstance( _
            "javax.crypto.spec.SecretKeySpec", _
            Array(Key, "AES"))

        ' GCM Parameter
        Dim GCM As JavaObject
        GCM.InitializeNewInstance( _
            "javax.crypto.spec.GCMParameterSpec", _
            Array(128, Nonce))

        ' Entschlüsselung initialisieren
        C.RunMethod("init", Array(2, SecretKey, GCM))

        Dim Decrypted() As Byte
        Decrypted = C.RunMethod("doFinal", Array(Encrypted))

        Return BytesToString(Decrypted, 0, Decrypted.Length, "UTF8")

    Catch
        ' Beispielsweise falscher Schlüssel oder manipulierte Daten
        Log("AES-GCM: Authentifizierung fehlgeschlagen.")
        Return ""
    End Try
End Sub

Sub BlowfishHashPassword(Password As String,CostFactor As Int) As String
	Dim JO As JavaObject
	JO.InitializeStatic("org.bouncycastle.crypto.generators.OpenBSDBCrypt")

	Dim SecureRandom As JavaObject
	SecureRandom.InitializeNewInstance("java.security.SecureRandom", Null)

	Dim Salt(16) As Byte
	SecureRandom.RunMethod("nextBytes", Array(Salt))

	Dim JOC As JavaObject
	JOC.InitializeNewInstance("java.lang.String", Array(Password))
	Dim PasswordChars() As Char = JOC.RunMethod("toCharArray", Null)

	' Kostenfaktor 12: 2^12 Iterationen
	Return JO.RunMethod("generate", _
        Array(PasswordChars, Salt, CostFactor))
End Sub

Sub BlowfishVerifyPassword(Password As String, StoredHash As String) As Boolean
	Dim JO As JavaObject
	JO.InitializeStatic("org.bouncycastle.crypto.generators.OpenBSDBCrypt")

	Dim JOC As JavaObject
	JOC.InitializeNewInstance("java.lang.String", Array(Password))
	Dim PasswordChars() As Char = JOC.RunMethod("toCharArray", Null)

	Return JO.RunMethod("checkPassword", _
        Array(StoredHash, PasswordChars))
End Sub



'Sub Process_Globals
'	Private JO As JavaObject
'End Sub

'Sub AppStart (Args() As String)
'	Try
'		TestMLKEM
'	Catch
'		Log("Fehler: " & LastException.Message)
'		Log(LastException.StackTrace)
'	End Try
'End Sub

Public Sub ImportRemoteMLKEMPublicKey (PublicMLKEMKey As String)
	
	Dim SU As StringUtils
	Dim PublicMLKEMKeyBytes() As Byte = SU.DecodeBase64(PublicMLKEMKey)
	
	' ML-KEM-768 Parameter
	Dim Params As JavaObject
	Params.InitializeStatic("org.bouncycastle.crypto.params.MLKEMParameters")
	Dim MLKEM768 As Object = Params.GetField("ml_kem_768")

	' Public Key importieren
	Dim PublicKey As JavaObject
	PublicKey.InitializeNewInstance( _
    "org.bouncycastle.crypto.params.MLKEMPublicKeyParameters", _
    Array(MLKEM768,PublicMLKEMKeyBytes))
	
	RemoteMLKEPublicKey=PublicKey
End Sub

Public Sub ImportMLKEMPublicKey (PublicMLKEMKey As String)
	
	Dim SU As StringUtils
	Dim PublicMLKEMKeyBytes() As Byte = SU.DecodeBase64(PublicMLKEMKey)
	
	' ML-KEM-768 Parameter
	Dim Params As JavaObject
	Params.InitializeStatic("org.bouncycastle.crypto.params.MLKEMParameters")
	Dim MLKEM768 As Object = Params.GetField("ml_kem_768")

	' Public Key importieren
	Dim PublicKey As JavaObject
	PublicKey.InitializeNewInstance( _
    "org.bouncycastle.crypto.params.MLKEMPublicKeyParameters", _
    Array(MLKEM768,PublicMLKEMKeyBytes))

	Log("ML-KEM-768 Public Key erfolgreich importiert.")
	
	MLKEMPublicKey=PublicKey
End Sub

Public Sub ExportMLKEMPublicKey As String
	
	Dim SU As StringUtils
	Dim MyMLKEMPublicKeyB64 As String = SU.EncodeBase64(MLKEMPublicKey.RunMethod("getEncoded", Null))
	Dim PG() As Byte=MLKEMPublicKey.RunMethod("getEncoded", Null)
	
	Return MyMLKEMPublicKeyB64
	
End Sub

Public Sub ExportMLKEMPrivateKey As String
	
	Dim SU As StringUtils
	Dim MyMLKEMPrivateKeyB64 As String = SU.EncodeBase64(MLKEMPrivateKey.RunMethod("getEncoded", Null))
	Return MyMLKEMPrivateKeyB64
	 
End Sub

Public Sub GenerateMLKEMKeys
	' Bouncy Castle registrieren
	Dim BC As JavaObject
	BC.InitializeNewInstance( _
        "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

	Dim Security As JavaObject
	Security.InitializeStatic("java.security.Security")
	Security.RunMethod("addProvider", Array(BC))

	' Zufallsgenerator
	Dim SR As JavaObject
	SR.InitializeNewInstance("java.security.SecureRandom", Null)

	' ML-KEM-768 Parameter
	Dim MLSpec As JavaObject
	MLSpec.InitializeStatic("org.bouncycastle.jcajce.spec.MLKEMParameterSpec")
	Dim Params As Object = MLSpec.GetField("ml_kem_768")

	' Schlüsselpaar erzeugen
	Dim KPG As JavaObject
	KPG.InitializeStatic("java.security.KeyPairGenerator")
	Dim Generator As JavaObject = KPG.RunMethod( _
        "getInstance", Array("ML-KEM", "BC"))

	Generator.RunMethod("initialize", Array(Params, SR))

	Dim KP As JavaObject = Generator.RunMethod("generateKeyPair", Null)
	MLKEMPublicKey = KP.RunMethod("getPublic", Null)
	MLKEMPrivateKey = KP.RunMethod("getPrivate", Null)
	
	Dim MyMLKEMPublicKey As JavaObject = KP.RunMethod("getPublic", Null)
	Dim MyMLKEMPrivateKey As JavaObject = KP.RunMethod("getPrivate", Null)

	Dim SU As StringUtils
	Dim MyMLKEMPublicKeyB64 As String = SU.EncodeBase64(MyMLKEMPublicKey.RunMethod("getEncoded", Null))
	Dim MyMLKEMPrivateKeyB64 As String = SU.EncodeBase64(MyMLKEMPrivateKey.RunMethod("getEncoded", Null))
	 
	
End Sub

Public Sub GenerateMLKEMSharedSecret As Byte()
	' PublicKey ist dein importiertes MLKEMPublicKeyParameters-Objekt

	Dim SecureRandom As JavaObject
	SecureRandom.InitializeNewInstance( _
    "java.security.SecureRandom", Null)

	Dim Generator As JavaObject
	Generator.InitializeNewInstance( _
    "org.bouncycastle.crypto.kems.MLKEMGenerator", _
    Array(SecureRandom))

	Dim Encapsulation As JavaObject
	Encapsulation = Generator.RunMethod( _
    "generateEncapsulated", Array(RemoteMLKEPublicKey))

	' Gemeinsames Secret: 32 Bytes
	Dim SharedSecret() As Byte
	SharedSecret = Encapsulation.RunMethod("getSecret", Null)

	' Ciphertext an den Empfänger übertragen
	Dim CipherText() As Byte
	CipherText = Encapsulation.RunMethod("getEncapsulation", Null)

	Dim SU As StringUtils
	Log("Ciphertext: " & SU.EncodeBase64(CipherText))
	Log("Secret: " & SU.EncodeBase64(SharedSecret))

	Log("Secret-Länge: " & SharedSecret.Length)
	Log("Ciphertext-Länge: " & CipherText.Length)
	
	Return CipherText
End Sub

Public Sub GenerateMLKEMSecretfromCyphertext (ReceiverEncapsulation As String) As String
		
	Dim Encapsulation() As Byte=Base64Decode(ReceiverEncapsulation) 
	
	'new
	Dim Builder As JavaObject
	Builder.InitializeNewInstance( _
    "org.bouncycastle.jcajce.spec.KEMExtractSpec$Builder", _
    Array(MLKEMPrivateKey, Encapsulation, "AES", 256))

	Builder.RunMethod("withNoKdf", Null)

	Dim ExtractSpec As JavaObject
	ExtractSpec = Builder.RunMethod("build", Null)
	
	Dim KG As JavaObject
	KG.InitializeStatic("javax.crypto.KeyGenerator")
	Dim KeyGen As JavaObject = KG.RunMethod( _
        "getInstance", Array("ML-KEM", "BC"))

	KeyGen.RunMethod("init", Array(ExtractSpec))

	Dim ReceiverSecret As JavaObject = KeyGen.RunMethod( _
        "generateKey", Null)

	Dim bc As ByteConverter
	
	Return Base64Encode(ReceiverSecret.RunMethod("getEncoded", Null))
End Sub

Public Sub GenerateMLKEMCyphertextAndSecretFromRemotePublicKey As Map

	Dim SR As JavaObject
	SR.InitializeNewInstance("java.security.SecureRandom", Null)

	' ML-KEM-768 Encapsulation
	Dim Generator As JavaObject
	Generator.InitializeNewInstance( _
        "org.bouncycastle.crypto.kems.MLKEMGenerator", _
        Array(SR))

	Dim Encapsulated As JavaObject
	Encapsulated = Generator.RunMethod( _
        "generateEncapsulated", _
        Array(RemoteMLKEPublicKey))

	' Ciphertext / Encapsulation auslesen
	Dim Encapsulation() As Byte = Encapsulated.RunMethod( _
        "getEncapsulation", Null)

	' Gemeinsames Secret auslesen
	Dim SenderSecret() As Byte = Encapsulated.RunMethod( _
        "getSecret", Null)
	Dim m As Map
	m.Initialize
	m.Put("Cyphertext",Base64Encode(Encapsulation))
	m.Put("Secret",Base64Encode(SenderSecret))
	Return m

End Sub
Sub TestMLKEM
	' Bouncy Castle registrieren
	Dim BC As JavaObject
	BC.InitializeNewInstance( _
        "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

	Dim Security As JavaObject
	Security.InitializeStatic("java.security.Security")
	Security.RunMethod("addProvider", Array(BC))

	' Zufallsgenerator
	Dim SR As JavaObject
	SR.InitializeNewInstance("java.security.SecureRandom", Null)

	' ML-KEM-768 Parameter
	Dim MLSpec As JavaObject
	MLSpec.InitializeStatic("org.bouncycastle.jcajce.spec.MLKEMParameterSpec")
	Dim Params As Object = MLSpec.GetField("ml_kem_768")

	' Schlüsselpaar erzeugen
	Dim KPG As JavaObject
	KPG.InitializeStatic("java.security.KeyPairGenerator")
	Dim Generator As JavaObject = KPG.RunMethod( _
        "getInstance", Array("ML-KEM", "BC"))

	Generator.RunMethod("initialize", Array(Params, SR))

	Dim KP As JavaObject = Generator.RunMethod("generateKeyPair", Null)
	Dim PublicKey As Object = KP.RunMethod("getPublic", Null)
	Dim PrivateKey As Object = KP.RunMethod("getPrivate", Null)

	Log("ML-KEM-Schlüsselpaar erzeugt.")
	'##############

	' KEM KeyGenerator
	Dim KG As JavaObject
	KG.InitializeStatic("javax.crypto.KeyGenerator")
	Dim KeyGen As JavaObject = KG.RunMethod( _
        "getInstance", Array("ML-KEM", "BC"))

	' Sender: Geheimnis erzeugen und kapseln
	Dim GenSpecClass As JavaObject
	GenSpecClass.InitializeStatic( _
        "org.bouncycastle.jcajce.spec.KEMGenerateSpec")

	Dim GenSpec As JavaObject
	GenSpec.InitializeNewInstance( _
        "org.bouncycastle.jcajce.spec.KEMGenerateSpec", _
        Array(PublicKey, "AES", 256))

	KeyGen.RunMethod("init", Array(GenSpec, SR))

	Dim SenderSecret As JavaObject = KeyGen.RunMethod( _
        "generateKey", Null)

	' Kapselung auslesen
	Dim Encapsulation() As Byte = SenderSecret.RunMethod( _
        "getEncapsulation", Null)

	Log("Kapselung: " & Encapsulation.Length & " Bytes")

'##################

	' Empfänger: Geheimnis mit privatem Schlüssel rekonstruieren
	Dim ExtractSpec As JavaObject
	ExtractSpec.InitializeNewInstance( _
        "org.bouncycastle.jcajce.spec.KEMExtractSpec", _
        Array(PrivateKey, Encapsulation, "AES", 256))

	KeyGen.RunMethod("init", Array(ExtractSpec))

	Dim ReceiverSecret As JavaObject = KeyGen.RunMethod( _
        "generateKey", Null)

'####################################################

	' Schlüssel vergleichen
	Dim SenderBytes() As Byte = SenderSecret.RunMethod("getEncoded", Null)
	Dim ReceiverBytes() As Byte = ReceiverSecret.RunMethod("getEncoded", Null)

	Dim Arrays As JavaObject
	Arrays.InitializeStatic("java.util.Arrays")

	Dim Same As Boolean = Arrays.RunMethod( _
        "equals", Array(SenderBytes, ReceiverBytes))

	Log("Sender-Schlüssel: " & SenderBytes.Length & " Bytes")
	Log("Empfänger-Schlüssel: " & ReceiverBytes.Length & " Bytes")
	Log("Schlüssel stimmen überein: " & Same)

	If Same = False Then
		Log("FEHLER: Schlüssel stimmen nicht überein!")
	Else
		Log("ML-KEM erfolgreich getestet.")
	End If
End Sub


Sub TestMLDSA
    ' Bouncy Castle registrieren
    Dim BC As JavaObject
    BC.InitializeNewInstance( _
        "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

    Dim Security As JavaObject
    Security.InitializeStatic("java.security.Security")
    Security.RunMethod("addProvider", Array(BC))

    ' Zufallsgenerator
    Dim SR As JavaObject
    SR.InitializeNewInstance("java.security.SecureRandom", Null)

    ' ML-DSA-65 Parameter
    Dim MLSpec As JavaObject
    MLSpec.InitializeStatic( _
        "org.bouncycastle.jcajce.spec.MLDSAParameterSpec")

    Dim Params As Object = MLSpec.GetField("ml_dsa_65")

    ' Schlüsselpaar erzeugen
    Dim KPG As JavaObject
    KPG.InitializeStatic("java.security.KeyPairGenerator")

    Dim Generator As JavaObject = KPG.RunMethod( _
        "getInstance", Array("MLDSA", "BC"))

    Generator.RunMethod("initialize", Array(Params, SR))

    Dim KP As JavaObject = Generator.RunMethod( _
        "generateKeyPair", Null)

    Dim PublicKey As JavaObject = KP.RunMethod("getPublic", Null)
    Dim PrivateKey As JavaObject = KP.RunMethod("getPrivate", Null)

    Log("ML-DSA-65 Schlüsselpaar erzeugt.")

    ' Schlüssel exportieren (X.509 / PKCS#8)
    Dim PublicBytes() As Byte = PublicKey.RunMethod("getEncoded", Null)
    Dim PrivateBytes() As Byte = PrivateKey.RunMethod("getEncoded", Null)

    Log("Public Key:  " & PublicBytes.Length & " Bytes")
    Log("Private Key: " & PrivateBytes.Length & " Bytes")

    ' Nachricht in UTF-8 umwandeln
    Dim JavaMessage As JavaObject
    JavaMessage.InitializeNewInstance( _
        "java.lang.String", Array("Meine wichtige Nachricht"))

    Dim Message() As Byte = JavaMessage.RunMethod( _
        "getBytes", Array("UTF-8"))

    ' Signatur erzeugen
    Dim SigClass As JavaObject
    SigClass.InitializeStatic("java.security.Signature")

    Dim Sig As JavaObject = SigClass.RunMethod( _
        "getInstance", Array("MLDSA", "BC"))

    Sig.RunMethod("initSign", Array(PrivateKey, SR))
    Sig.RunMethod("update", Array(Message))

    Dim SignatureBytes() As Byte = Sig.RunMethod("sign", Null)

    Log("Signatur: " & SignatureBytes.Length & " Bytes")

    ' Signatur überprüfen
    Sig.RunMethod("initVerify", Array(PublicKey))
    Sig.RunMethod("update", Array(Message))

    Dim Valid As Boolean = Sig.RunMethod( _
        "verify", Array(SignatureBytes))

    Log("Signatur gültig: " & Valid)

    ' Manipulierte Nachricht prüfen
    Dim AlteredMessage As JavaObject
    AlteredMessage.InitializeNewInstance( _
        "java.lang.String", Array("Manipulierte Nachricht"))

    Dim AlteredBytes() As Byte = AlteredMessage.RunMethod( _
        "getBytes", Array("UTF-8"))

    Sig.RunMethod("initVerify", Array(PublicKey))
    Sig.RunMethod("update", Array(AlteredBytes))

    Dim AlteredValid As Boolean = Sig.RunMethod( _
        "verify", Array(SignatureBytes))

    Log("Manipulierte Nachricht gültig: " & AlteredValid)
End Sub


Sub TestSLHDSA
    ' Bouncy Castle registrieren
    Dim BC As JavaObject
    BC.InitializeNewInstance( _
        "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

    Dim Security As JavaObject
    Security.InitializeStatic("java.security.Security")
    Security.RunMethod("addProvider", Array(BC))

    ' Zufallsgenerator
    Dim SR As JavaObject
    SR.InitializeNewInstance("java.security.SecureRandom", Null)

    ' SLH-DSA-SHA2-128s Parameter
    Dim SLHSpec As JavaObject
    SLHSpec.InitializeStatic( _
        "org.bouncycastle.jcajce.spec.SLHDSAParameterSpec")

    Dim Params As Object = SLHSpec.GetField("slh_dsa_sha2_128s")

    ' Schlüsselpaar erzeugen
    Dim KPG As JavaObject
    KPG.InitializeStatic("java.security.KeyPairGenerator")

    Dim Generator As JavaObject = KPG.RunMethod( _
        "getInstance", Array("SLH-DSA", "BC"))

    Generator.RunMethod("initialize", Array(Params, SR))

    Dim KP As JavaObject = Generator.RunMethod( _
        "generateKeyPair", Null)

    Dim PublicKey As JavaObject = KP.RunMethod("getPublic", Null)
    Dim PrivateKey As JavaObject = KP.RunMethod("getPrivate", Null)

    Log("SLH-DSA-SHA2-128s Schlüsselpaar erzeugt.")

    ' Schlüssel exportieren
    Dim PublicBytes() As Byte = PublicKey.RunMethod("getEncoded", Null)
    Dim PrivateBytes() As Byte = PrivateKey.RunMethod("getEncoded", Null)

    Log("Public Key:  " & PublicBytes.Length & " Bytes")
    Log("Private Key: " & PrivateBytes.Length & " Bytes")

    ' Nachricht in UTF-8 umwandeln
    Dim Msg As JavaObject
    Msg.InitializeNewInstance( _
        "java.lang.String", Array("Meine wichtige Nachricht"))

    Dim Message() As Byte = Msg.RunMethod( _
        "getBytes", Array("UTF-8"))

    ' Signatur erzeugen
    Dim SigClass As JavaObject
    SigClass.InitializeStatic("java.security.Signature")

    Dim Sig As JavaObject = SigClass.RunMethod( _
        "getInstance", Array("SLH-DSA", "BC"))

    Sig.RunMethod("initSign", Array(PrivateKey, SR))
    Sig.RunMethod("update", Array(Message))

    Dim SignatureBytes() As Byte = Sig.RunMethod("sign", Null)

    Log("Signatur: " & SignatureBytes.Length & " Bytes")

    ' Signatur überprüfen
    Sig.RunMethod("initVerify", Array(PublicKey))
    Sig.RunMethod("update", Array(Message))

    Dim Valid As Boolean = Sig.RunMethod( _
        "verify", Array(SignatureBytes))

    Log("Signatur gültig: " & Valid)

    ' Manipulierte Nachricht prüfen
    Dim AlteredMsg As JavaObject
    AlteredMsg.InitializeNewInstance( _
        "java.lang.String", Array("Manipulierte Nachricht"))

    Dim AlteredBytes() As Byte = AlteredMsg.RunMethod( _
        "getBytes", Array("UTF-8"))

    Sig.RunMethod("initVerify", Array(PublicKey))
    Sig.RunMethod("update", Array(AlteredBytes))

    Dim AlteredValid As Boolean = Sig.RunMethod( _
        "verify", Array(SignatureBytes))

	Log("Manipulierte Nachricht gültig: " & AlteredValid)
End Sub

Public Sub GenerateMLDSAKeys(Algorithm As String)
	
	Dim BC As JavaObject
	BC.InitializeNewInstance( _
        "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

	Dim Security As JavaObject
	Security.InitializeStatic("java.security.Security")
	Security.RunMethod("addProvider", Array(BC))

	
	Dim SR As JavaObject
	SR.InitializeNewInstance("java.security.SecureRandom", Null)

	
	Dim MLSpec As JavaObject
	MLSpec.InitializeStatic( _
        "org.bouncycastle.jcajce.spec.MLDSAParameterSpec")

	'Dim Params As Object = MLSpec.GetField("ml_dsa_65")
	Dim Params As Object = MLSpec.GetField(Algorithm)

	
	Dim KPG As JavaObject
	KPG.InitializeStatic("java.security.KeyPairGenerator")

	Dim Generator As JavaObject = KPG.RunMethod( _
        "getInstance", Array("MLDSA", "BC"))

	Generator.RunMethod("initialize", Array(Params, SR))

	Dim KP As JavaObject = Generator.RunMethod( _
        "generateKeyPair", Null)

	Dim PublicKey As JavaObject = KP.RunMethod("getPublic", Null)
	Dim PrivateKey As JavaObject = KP.RunMethod("getPrivate", Null)

	MLDSAPrivateKey=PrivateKey
	MLDSAPublicKey=PublicKey

		
	Dim PublicBytes() As Byte = PublicKey.RunMethod("getEncoded", Null)
	Dim PrivateBytes() As Byte = PrivateKey.RunMethod("getEncoded", Null)

End Sub

Public Sub GenerateMLDSASignature(message() As Byte) As String

	Dim SigClass As JavaObject
	SigClass.InitializeStatic("java.security.Signature")

	Dim Sig As JavaObject = SigClass.RunMethod( _
        "getInstance", Array("MLDSA", "BC"))

	Dim SR As JavaObject
	SR.InitializeNewInstance("java.security.SecureRandom", Null)

	Sig.RunMethod("initSign", Array(MLDSAPrivateKey, SR))
	Sig.RunMethod("update", Array(message))

	Dim SignatureBytes() As Byte = Sig.RunMethod("sign", Null)
	
	Return Base64Encode(SignatureBytes)
End Sub

Public Sub CheckMLDSASignature(Signature As String, Message() As Byte,UseOwnPublicKey As Boolean) As Boolean
	Dim SignatureBytes() As Byte=Base64Decode(Signature)
	
	' Signatur erzeugen
	Dim SigClass As JavaObject
	SigClass.InitializeStatic("java.security.Signature")

	Dim Sig As JavaObject = SigClass.RunMethod( _
        "getInstance", Array("MLDSA", "BC"))
	
	' Signatur überprüfen
	If UseOwnPublicKey=True Then 
		Sig.RunMethod("initVerify", Array(MLDSAPublicKey))
	Else
		Sig.RunMethod("initVerify", Array(RemoteMLDSAPublicKey))
	End If
	Sig.RunMethod("update", Array(Message))

	Dim Valid As Boolean = Sig.RunMethod( _
        "verify", Array(SignatureBytes))
	
	Return Valid
	
End Sub

Public Sub CreateMLDSACertificate
    Try
        ' -------------------------------------------------
        ' 1. Bouncy Castle Provider registrieren
        ' -------------------------------------------------
        Dim Security As JavaObject
        Security.InitializeStatic("java.security.Security")

        Dim BC As JavaObject
        BC.InitializeNewInstance( _
            "org.bouncycastle.jce.provider.BouncyCastleProvider", Null)

        Security.RunMethod("addProvider", Array(BC))

        ' -------------------------------------------------
        ' 2. ML-DSA-65 Schluesselpaar erzeugen
        ' -------------------------------------------------
        Dim KPG As JavaObject
        KPG.InitializeStatic("java.security.KeyPairGenerator")
        KPG = KPG.RunMethod("getInstance", Array("ML-DSA", "BC"))

        Dim Spec As JavaObject
        Spec.InitializeStatic("org.bouncycastle.jcajce.spec.MLDSAParameterSpec")

        Dim Params As Object = Spec.GetField("ml_dsa_65")

        Dim Random As JavaObject
        Random.InitializeNewInstance("java.security.SecureRandom", Null)

        KPG.RunMethod("initialize", Array(Params, Random))

        Dim KP As JavaObject
        KP = KPG.RunMethod("generateKeyPair", Null)

        Dim PublicKey As JavaObject
        PublicKey = KP.RunMethod("getPublic", Null)

        Dim PrivateKey As JavaObject
        PrivateKey = KP.RunMethod("getPrivate", Null)

        Log("Algorithmus: " & PublicKey.RunMethod("getAlgorithm", Null))
        Log("Public Key Format: " & PublicKey.RunMethod("getFormat", Null))
        Log("Private Key Format: " & PrivateKey.RunMethod("getFormat", Null))

        ' -------------------------------------------------
        ' 3. Zertifikatsdaten
        ' -------------------------------------------------
        Dim X500 As JavaObject
        X500.InitializeNewInstance( _
            "org.bouncycastle.asn1.x500.X500Name", _
            Array("CN=Mein ML-DSA-65 Zertifikat, O=Meine Anwendung, C=DE"))

		Dim Serial As JavaObject
		Serial.InitializeNewInstance( _
    "java.math.BigInteger", _
    Array(1, RandomSerialBytes(16)))

'        ' Positive, eindeutige Seriennummer
'        Serial.InitializeNewInstance( _
'            "java.math.BigInteger", _
'            Array(DateTime.Now))

		Dim StartDate As JavaObject
		StartDate.InitializeNewInstance( _
    "java.util.Date", _
    Array(DateTime.Now))

		Dim EndDate As JavaObject
		EndDate.InitializeNewInstance("java.util.Date",Array(DateTime.Add(DateTime.Now,1,0,0)))

        ' -------------------------------------------------
        ' 4. X.509 Zertifikat erstellen
        ' -------------------------------------------------
        Dim Builder As JavaObject
        Builder.InitializeNewInstance( _
            "org.bouncycastle.cert.jcajce.JcaX509v3CertificateBuilder", _
            Array(X500, Serial, StartDate, EndDate, X500, PublicKey))

        ' -------------------------------------------------
        ' 5. Mit ML-DSA-65 signieren
        ' -------------------------------------------------
        Dim SignerBuilder As JavaObject
        SignerBuilder.InitializeNewInstance( _
            "org.bouncycastle.operator.jcajce.JcaContentSignerBuilder", _
            Array("ML-DSA-65"))

        SignerBuilder.RunMethod("setProvider", Array("BC"))

        Dim Signer As JavaObject
        Signer = SignerBuilder.RunMethod("build", Array(PrivateKey))

        Dim Holder As JavaObject
        Holder = Builder.RunMethod("build", Array(Signer))

        ' -------------------------------------------------
        ' 6. X509Certificate erzeugen
        ' -------------------------------------------------
        Dim Converter As JavaObject
        Converter.InitializeNewInstance( _
            "org.bouncycastle.cert.jcajce.JcaX509CertificateConverter", Null)

        Converter.RunMethod("setProvider", Array("BC"))

        Dim Certificate As JavaObject
        Certificate = Converter.RunMethod("getCertificate", Array(Holder))

        ' Signatur kontrollieren
		Try
			Certificate.RunMethod("verify", Array(PublicKey, "BC"))
			Log("Zertifikatssignatur ist gültig.")
		Catch
			Log("Zertifikatssignaturprüfung fehlgeschlagen:")
			Log(LastException)
		End Try
        ' -------------------------------------------------
        ' 7. Zertifikat als PEM speichern
        ' -------------------------------------------------
        Dim CertWriter As JavaObject
        CertWriter.InitializeNewInstance("java.io.StringWriter", Null)

        Dim CertPEM As JavaObject
        CertPEM.InitializeNewInstance( _
            "org.bouncycastle.openssl.jcajce.JcaPEMWriter", _
            Array(CertWriter))

        CertPEM.RunMethod("writeObject", Array(Certificate))
        CertPEM.RunMethod("close", Null)

        File.WriteString(File.DirApp, "mldsa65-cert.pem", _
            CertWriter.RunMethod("toString", Null))

        ' -------------------------------------------------
        ' 8. Privaten Schluessel als PKCS#8-PEM speichern
        ' -------------------------------------------------
        Dim KeyWriter As JavaObject
        KeyWriter.InitializeNewInstance("java.io.StringWriter", Null)

        Dim KeyPEM As JavaObject
        KeyPEM.InitializeNewInstance( _
            "org.bouncycastle.openssl.jcajce.JcaPEMWriter", _
            Array(KeyWriter))

        KeyPEM.RunMethod("writeObject", Array(PrivateKey))
        KeyPEM.RunMethod("close", Null)

        File.WriteString(File.DirApp, "mldsa65-private.pem", _
            KeyWriter.RunMethod("toString", Null))
			
		Try
			Certificate.RunMethod("checkValidity", Null)
			Log("Zertifikat ist zeitlich gültig.")
		Catch
			Log("Zertifikat ist abgelaufen oder noch nicht gültig.")
			Log(LastException)
		End Try

        Log("X.509 Zertifikat erfolgreich erstellt.")
        Log("Subject: " & Certificate.RunMethod("getSubjectX500Principal", Null))
        Log("Gueltig bis: " & Certificate.RunMethod("getNotAfter", Null))
        Log("Zertifikat: " & File.Combine(File.DirApp, "mldsa65-cert.pem"))
        Log("Privater Schluessel: " & File.Combine(File.DirApp, "mldsa65-private.pem"))

    Catch
        Log("Fehler bei der Zertifikatserstellung:")
        Log(LastException)
    End Try
End Sub

Private Sub RandomSerialBytes(Count As Int) As Byte()
	Dim R As JavaObject
	R.InitializeNewInstance("java.security.SecureRandom", Null)
	Return R.RunMethod("generateSeed", Array(Count))
End Sub