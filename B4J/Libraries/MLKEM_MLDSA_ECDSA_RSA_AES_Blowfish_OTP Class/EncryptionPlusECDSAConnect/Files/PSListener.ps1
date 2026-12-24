function VerifyECDSASignature
{
	param(
        [byte[]]$MessageBytes,
		[string]$PublicECDSAKey,
		[byte[]]$ECDSASignatureBytes
		
    )
		
		
	$curve = [System.Security.Cryptography.ECCurve]::CreateFromFriendlyName('secp256r1')
	$ecdsa = [System.Security.Cryptography.ECDsa]::Create($curve)
	$hashName = [System.Security.Cryptography.HashAlgorithmName]::SHA256
	$SigFormat=[System.Security.Cryptography.DSASignatureFormat]::Rfc3279DerSequence
	$ecdsa.ImportFromPem($PublicECDSAKey)
	$isValid=$ecdsa.VerifyData($MessageBytes, $ECDSASignaturebytes, $hashName,$SigFormat)
	
	Return $isValid

}

function GenerateECDSASignature
{
	param(
        [string]$MessageToSign
    )
	$curve = [System.Security.Cryptography.ECCurve]::CreateFromFriendlyName('secp256r1')
	$ecdsa = [System.Security.Cryptography.ECDsa]::Create($curve)
	#Sign with private key
	$ecdsa.ImportFromPem((Get-Content $PathToOwnECDSAPrivateKey -Raw))
	$data = [System.Text.Encoding]::UTF8.GetBytes($MessageToSign)
	$hashName = [System.Security.Cryptography.HashAlgorithmName]::SHA256
	$SigFormat=[System.Security.Cryptography.DSASignatureFormat]::Rfc3279DerSequence
	$sig = $ecdsa.SignData($data, $hashName,$SigFormat)
	$SigHex=[Convert]::ToHexString($sig)
	Return $SigHex
}


function GenerateECDSASharedSecret
{
	param(
        [string]$RemotePublicECDSAKey
    )
	#Import own private key...
	$OwnECDSAprivateKey = [System.Security.Cryptography.ECDiffieHellman]::Create()
	$OwnECDSAprivateKey.ImportFromPem((Get-Content $PathToOwnECDSAPrivateKey -Raw))
	
	#Import remote public key...
	$RPublicECDSAKey = [System.Security.Cryptography.ECDiffieHellman]::Create()
	$RPublicECDSAKey.ImportFromPem($RemotePublicECDSAKey)

	# Raw ECDH-Shared-Secret
	$secret = $OwnECDSAprivateKey.DeriveRawSecretAgreement($RPublicECDSAKey.PublicKey)
	$secretHex=[Convert]::ToHexString($secret)
	Return $SecretHex
	
}


function GenerateECDSAKeys
{
	$curve = [System.Security.Cryptography.ECCurve]::CreateFromFriendlyName('secp256r1')
	$ecdsa = [System.Security.Cryptography.ECDsa]::Create($curve)

	# Create Public & Private Key if not exist... Do not create new keys all the time as the keys then may differ from the other side..
	if (!(Test-Path $PathToOwnECDSAPrivateKey))
	{
		$pub  = [Convert]::ToBase64String($ecdsa.ExportSubjectPublicKeyInfo(), 'InsertLineBreaks')
		$priv = [Convert]::ToBase64String($ecdsa.ExportPkcs8PrivateKey(), 'InsertLineBreaks')
		"-----BEGIN PUBLIC KEY-----`n$pub`n-----END PUBLIC KEY-----" | Set-Content $PathToOwnECDSAPublicKey
		"-----BEGIN PRIVATE KEY-----`n$priv`n-----END PRIVATE KEY-----" | Set-Content $PathToOwnECDSAPrivateKey
		write-host "ECDSA Keys created..."
	}
	else
	{
		write-host "ECDSA Keys already exist..."
	}

}

function CheckMLDSASignature
{
	param(
        [string]$Message,
		[string]$Signature
    )
	$signatureBytes=[Convert]::FromBase64String($signature)
	$messagebytes=[Convert]::FromBase64String($Message)
	$MLDSAPublicKeyB64  = get-Content $PathToOwnMLDSAPublicKey -raw
	$publicKeyBytes=[Convert]::FromBase64String($MLDSAPublicKeyB64)
	$publicKey = [System.Security.Cryptography.MLDsa]::ImportSubjectPublicKeyInfo($publicKeyBytes)
	$valid = $publicKey.VerifyData($messagebytes, $signatureBytes)
	
	Return Valid
}

function GenerateMLDSASignature
{
	 param(
        [string]$Message
    )
	
	$MLDSAPrivateKeyB64 = get-Content $PathToOwnMLDSAPrivateKey -raw
	$privateKeyBytes=[Convert]::FromBase64String($MLDSAPrivateKeyB64)
	$privateKey = [System.Security.Cryptography.MLDsa]::ImportPkcs8PrivateKey($privateKeyBytes)
	$message2signBytes = [System.Text.Encoding]::UTF8.GetBytes($Message)
		
	Return [Convert]::ToBase64String($privateKey.SignData($message2signBytes))
}

function GenerateMLDSAKeys
{
	
	$algorithm = [System.Security.Cryptography.MLDsaAlgorithm]::MLDsa65
	if (!(Test-Path $PathToOwnMLDSAPrivateKey))
	{
		$algorithm = [System.Security.Cryptography.MLDsaAlgorithm]::MLDsa65
		$privateKey = [System.Security.Cryptography.MLDsa]::GenerateKey($algorithm)
		$publicKeyBytes = $privateKey.ExportSubjectPublicKeyInfo()
		$privateKeyBytes = $privateKey.ExportPkcs8PrivateKey()
		$privatekeyB64=[Convert]::ToBase64String($privateKeyBytes)
		$publickeyB64=[Convert]::ToBase64String($publicKeyBytes)
				
		$privatekeyB64 | Set-Content $PathToOwnMLDSAPrivateKey
		$PublicKeyB64 | Set-Content $PathToOwnMLDSAPublicKey
		
		Write-Host "MLDSA keys generated..."
	}
	else 
	{
		$MLDSAPublicKeyB64  = get-Content $PathToOwnMLDSAPublicKey -raw
		$MLDSAPrivateKeyB64 = get-Content $PathToOwnMLDSAPrivateKey -raw
		
		$privateKeyBytes=[Convert]::FromBase64String($MLDSAPrivateKeyB64)
		$publicKeyBytes=[Convert]::FromBase64String($MLDSAPublicKeyB64)

		# Private Key importieren (PKCS#8)
		$privateKey = [System.Security.Cryptography.MLDsa]::ImportPkcs8PrivateKey(
			$privateKeyBytes
		)

		# Public Key importieren (X.509 SubjectPublicKeyInfo)
		$publicKey = [System.Security.Cryptography.MLDsa]::ImportSubjectPublicKeyInfo(
			$publicKeyBytes
		)

		Write-Host "MLDSA Keys imported..."
	}
}





function GenerateMLKEMSecretFromCiphertext {
	param([string]$Ciphertext)
	$CiphertextBytes=[Convert]::FromBase64String($Ciphertext)
	$MLKEMPrivateKeyB64 = get-Content $PathToOwnMLKEMPrivateKey -raw
	$algorithm = [System.Security.Cryptography.MLKemAlgorithm]::MLKem768
	$privateKey = [System.Security.Cryptography.MLKem]::ImportDecapsulationKey(
	$algorithm, [Convert]::FromBase64String($MLKEMPrivateKeyB64))
	$Secret = $privateKey.Decapsulate($CiphertextBytes)
	$SecretBase64=[Convert]::ToBase64String($Secret)
	Return $SecretBase64

}

function GenerateCyphertextMLKEM {
param([string]$RemotePublicMLKEMKey)

	$algorithm = [System.Security.Cryptography.MLKemAlgorithm]::MLKem768
	
	$B4xPublicMLKEMKey=[Convert]::FromBase64String($RemotePublicMLKEMKey)
	#write-host "MLKEMKey from B4X converted..." -ForegroundColor Green
	
	$publicKey = [System.Security.Cryptography.MLKem]::ImportSubjectPublicKeyInfo($B4xPublicMLKEMKey)
	#write-host "MLKEMKey from B4X loaded... $publicKey" -ForegroundColor Green
	[byte[]]$ciphertext = $null
	[byte[]]$sharedSecret = $null

	$publicKey.Encapsulate(
		[ref]$ciphertext,
		[ref]$sharedSecret
	)

		$SharedSecretB64=[Convert]::ToBase64String($sharedSecret)
		$ciphertextB64=[Convert]::ToBase64String($ciphertext)
		
		write-host "MLKEM-Secret (check in B4x if it's the same): $SharedSecretB64" -ForegroundColor Green
		#write-host  [Convert]::ToHexString($sharedSecret)
		#write-host "MLKEM-Ciphertext: $ciphertextB64" -ForegroundColor Green
		
		Return $ciphertextB64
	
	}

function GenerateMLKEMKeys {
	$algorithm = [System.Security.Cryptography.MLKemAlgorithm]::MLKem768

	# 2. Schlüsselpaar erzeugen
	$privateKey = [System.Security.Cryptography.MLKem]::GenerateKey($algorithm)

	if (!(Test-Path $PathToOwnMLKEMPrivateKey))
	{
		$MLKEMPublicKeyB64  = [Convert]::ToBase64String($privateKey.ExportEncapsulationKey())
		$MLKEMPrivateKeyB64 = [Convert]::ToBase64String($privateKey.ExportDecapsulationKey())
		$MLKEMPrivateKeyB64 | Set-Content $PathToOwnMLKEMPrivateKey
		$MLKEMPublicKeyB64 | Set-Content $PathToOwnMLKEMPublicKey
		write-host "MLKEM Keys created..."
	}
	else
	{
		$MLKEMPublicKeyB64  = get-Content $PathToOwnMLKEMPublicKey -raw
		$MLKEMPrivateKeyB64 = get-Content $PathToOwnMLKEMPrivateKey -raw
		
		# Public Key importieren
		$publicKey = [System.Security.Cryptography.MLKem]::ImportEncapsulationKey(
		$algorithm, [Convert]::FromBase64String($MLKEMPublicKeyB64)
		)

	# Private Key importieren
		$privateKey = [System.Security.Cryptography.MLKem]::ImportDecapsulationKey(
		$algorithm, [Convert]::FromBase64String($MLKEMPrivateKeyB64)
		)
		
		write-host "MLKEM Keys loaded from file..."
	}

}

function TestMLKEM {

# ML-KEM-768 mit PowerShell und .NET 10
# Keine zusätzlichen Kryptografie-Bibliotheken

$ErrorActionPreference = "Stop"

# 1. Prüfen, ob ML-KEM unterstützt wird
if (-not [System.Security.Cryptography.MLKem]::IsSupported) {
    throw "ML-KEM wird von diesem .NET-/Betriebssystem nicht unterstützt."
}

$algorithm = [System.Security.Cryptography.MLKemAlgorithm]::MLKem768

# 2. Schlüsselpaar erzeugen
$privateKey = [System.Security.Cryptography.MLKem]::GenerateKey($algorithm)

if (!(Test-Path $PathToOwnMLKEMPrivateKey))
{
	$MLKEMPublicKeyB64  = [Convert]::ToBase64String($privateKey.ExportEncapsulationKey())
	$MLKEMPrivateKeyB64 = [Convert]::ToBase64String($privateKey.ExportDecapsulationKey())
	$MLKEMPrivateKeyB64 | Set-Content $PathToOwnMLKEMPrivateKey
	$MLKEMPublicKeyB64 | Set-Content $PathToOwnMLKEMPublicKey
	write-host "MLKEM Keys created..."
}
else
{
	$MLKEMPublicKeyB64  = get-Content $PathToOwnMLKEMPublicKey
	$MLKEMPrivateKeyB64 = get-Content $PathToOwnMLKEMPrivateKey
	
	# Public Key importieren
	$publicKey = [System.Security.Cryptography.MLKem]::ImportEncapsulationKey(
    $algorithm, [Convert]::FromBase64String($MLKEMPublicKeyB64)
	)

# Private Key importieren
	$privateKey = [System.Security.Cryptography.MLKem]::ImportDecapsulationKey(
    $algorithm, [Convert]::FromBase64String($MLKEMPrivateKeyB64)
	)
	
	write-host "Keys already exist..."
}

#Import Keys...
$algorithm = [System.Security.Cryptography.MLKemAlgorithm]::MLKem768

# Public Key importieren
[byte[]]$publicBytes = [Convert]::FromBase64String($MLKEMPublicKeyB64)

$publicKey = [System.Security.Cryptography.MLKem]::ImportEncapsulationKey(
    $algorithm,
    $publicBytes
)

# Private Key importieren
[byte[]]$privateBytes = [Convert]::FromBase64String($MLKEMPrivateKeyB64)

$privateKey = [System.Security.Cryptography.MLKem]::ImportDecapsulationKey(
    $algorithm,
    $privateBytes
)

# Public Key: Kapselung
$ciphertext = $null
$secretSender = $null
$publicKey.Encapsulate([ref]$ciphertext, [ref]$secretSender)

# Private Key: Entkapselung
$secretReceiver = $privateKey.Decapsulate($ciphertext)

$SecretReceiverBase64=[Convert]::ToBase64String($secretReceiver)

write-host "MLKEM-Secret: $SecretReceiverBase64" -ForegroundColor Green



try {
    # 3. Öffentlichen Schlüssel exportieren
    [byte[]]$publicKeyBytes = $privateKey.ExportEncapsulationKey()

    # 4. Öffentlichen Schlüssel importieren
    $publicKey = [System.Security.Cryptography.MLKem]::ImportEncapsulationKey(
        $algorithm,
        $publicKeyBytes
    )

    try {
        # 5. Gemeinsamen Schlüssel auf Senderseite kapseln
        [byte[]]$ciphertext = [byte[]]::new(1088)
        [byte[]]$secretSender = [byte[]]::new(32)

        $publicKey.Encapsulate([ref]$ciphertext, [ref]$secretSender)

        # 6. Gemeinsamen Schlüssel auf Empfängerseite wiederherstellen
        [byte[]]$secretEmpfaenger = $privateKey.Decapsulate($ciphertext)

        # 7. Ergebnisse vergleichen
        $gleich = [System.Security.Cryptography.CryptographicOperations]::FixedTimeEquals(
            $secretSender,
            $secretEmpfaenger
        )


		$SecretSenderB64=[Convert]::ToBase64String($secretSender)
		$CipherTextB64=[Convert]::ToBase64String($ciphertext)

    }
    finally {
        $publicKey.Dispose()
    }
}
finally {
    $privateKey.Dispose()
}
	
}
	
	
function New-PasswordHash {
    param([string]$Password)

    $salt = New-Object byte[] 16
    [System.Security.Cryptography.RandomNumberGenerator]::Fill($salt)

    $iterations = 600000
    $hash = [System.Security.Cryptography.Rfc2898DeriveBytes]::Pbkdf2(
        $Password,
        $salt,
        $iterations,
        [System.Security.Cryptography.HashAlgorithmName]::SHA256,
        32
    )

    # Version, Iterationen, Salt und Hash speichern
    $salt64 = [Convert]::ToBase64String($salt)
    $hash64 = [Convert]::ToBase64String($hash)

    return "PBKDF2-SHA256`$$iterations`$$salt64`$$hash64"
}

function Test-PasswordHash {
    param(
        [string]$Password,
        [string]$StoredHash
    )

    $parts = $StoredHash -split '\$'
    if ($parts.Count -ne 4 -or $parts[0] -ne 'PBKDF2-SHA256') {
        return $false
    }

    $iterations = 0
    if (-not [int]::TryParse($parts[1], [ref]$iterations) -or
        $iterations -lt 1 -or $iterations -gt 2000000) {
        return $false
    }

    $salt = [Convert]::FromBase64String($parts[2])
    $expected = [Convert]::FromBase64String($parts[3])

    if ($salt.Length -ne 16 -or $expected.Length -ne 32) {
        return $false
    }

    $actual = [System.Security.Cryptography.Rfc2898DeriveBytes]::Pbkdf2(
        $Password,
        $salt,
        $iterations,
        [System.Security.Cryptography.HashAlgorithmName]::SHA256,
        32
    )

    return [System.Security.Cryptography.CryptographicOperations]::FixedTimeEquals(
        $actual, $expected
    )
}

function Encrypt-AESGCM {
    param(
        [string]$Data,
        [byte[]]$Key
    )

    if ($Key.Length -ne 32) {
        throw "AES-256 benötigt einen Schlüssel mit 32 Bytes."
    }

    # 12 Byte Nonce erzeugen
    $nonce = [byte[]]::new(12)
    [System.Security.Cryptography.RandomNumberGenerator]::Fill($nonce)

    # UTF8
    $plaintext = [System.Text.Encoding]::UTF8.GetBytes($Data)

    # Ausgabearrays
    $ciphertext = [byte[]]::new($plaintext.Length)
    $tag = [byte[]]::new(16)

    # AES-GCM
    $aes = [System.Security.Cryptography.AesGcm]::new($Key, 16)

    try {
        $aes.Encrypt(
            $nonce,
            $plaintext,
            $ciphertext,
            $tag
        )
    }
    finally {
        $aes.Dispose()
    }

    # Nonce + Ciphertext + Tag
    $result = [byte[]]::new(
        12 + $ciphertext.Length + 16
    )

    [Buffer]::BlockCopy($nonce, 0, $result, 0, 12)
    [Buffer]::BlockCopy($ciphertext, 0, $result, 12, $ciphertext.Length)
    [Buffer]::BlockCopy($tag, 0, $result, 12 + $ciphertext.Length, 16)

    return [Convert]::ToBase64String($result)
}


function Decrypt-AESGCM {
    param(
        [string]$EncryptedBase64,
        [byte[]]$Key
    )

    if ($Key.Length -ne 32) {
        throw "AES-256 benötigt einen Schlüssel mit 32 Bytes."
    }

    $inputData = [Convert]::FromBase64String($EncryptedBase64)

    if ($inputData.Length -lt 28) {
        throw "Ungültige verschlüsselte Daten."
    }

    # 12 Byte Nonce
    $nonce = [byte[]]::new(12)
    [Buffer]::BlockCopy($inputData, 0, $nonce, 0, 12)

    # Ciphertext
    $cipherLength = $inputData.Length - 28

    $ciphertext = [byte[]]::new($cipherLength)
    [Buffer]::BlockCopy($inputData, 12, $ciphertext, 0, $cipherLength)

    # 16 Byte Authentication Tag
    $tag = [byte[]]::new(16)
    [Buffer]::BlockCopy(
        $inputData,
        12 + $cipherLength,
        $tag,
        0,
        16
    )

    # Entschlüsselung
    $plaintext = [byte[]]::new($cipherLength)

    $aes = [System.Security.Cryptography.AesGcm]::new($Key, 16)

    try {
        $aes.Decrypt(
            $nonce,
            $ciphertext,
            $tag,
            $plaintext
        )
    }
    finally {
        $aes.Dispose()
    }

    return [System.Text.Encoding]::UTF8.GetString($plaintext)
}



function GenerateRSAKeys
{	
	
	if (!(Test-Path $PathToOwnRSAPrivateKey))
	{
		# RSA-Schlüsselpaar erzeugen
		$rsa = [System.Security.Cryptography.RSA]::Create(4096)

		# Private Key: PKCS#8
		$privateBytes = $rsa.ExportPkcs8PrivateKey()

		# Public Key: SubjectPublicKeyInfo
		$publicBytes = $rsa.ExportSubjectPublicKeyInfo()

		# Base64 erzeugen und in 64 Zeichen aufteilen
		function ConvertTo-PEM {
			param(
				[byte[]]$Bytes,
				[string]$Header,
				[string]$Footer
			)

			$base64 = [Convert]::ToBase64String($Bytes)

			$lines = for ($i = 0; $i -lt $base64.Length; $i += 64) {
				$length = [Math]::Min(64, $base64.Length - $i)
				$base64.Substring($i, $length)
			}

			return @(
				$Header
				$lines
				$Footer
			) -join "`n"
		}

		$privatePEM = ConvertTo-PEM `
			-Bytes $privateBytes `
			-Header "-----BEGIN PRIVATE KEY-----" `
			-Footer "-----END PRIVATE KEY-----"

		$publicPEM = ConvertTo-PEM `
			-Bytes $publicBytes `
			-Header "-----BEGIN PUBLIC KEY-----" `
			-Footer "-----END PUBLIC KEY-----"

		# Dateien speichern
		
		$privatePEM | Set-Content $PathToOwnRSAPrivateKey
		$publicPEM | Set-Content $PathToOwnRSAPublicKey
		

		Write-Host "RSA-Keypair created..."
	}
	
		
}

function ImportRSAKeys
{
	
	# Private Key importieren
	$privatePEM = Get-Content $PathToOwnRSAPrivateKey -Raw

	$privateBase64 = $privatePEM `
		-replace "-----BEGIN PRIVATE KEY-----", "" `
		-replace "-----END PRIVATE KEY-----", "" `
		-replace "\s", ""

	$privateBytes = [Convert]::FromBase64String($privateBase64)

	$rsa = [System.Security.Cryptography.RSA]::Create()
	$rsa.ImportPkcs8PrivateKey($privateBytes, [ref]$null)

	# Public Key importieren
	$publicPEM = Get-Content $PathToOwnRSAPublicKey -Raw

	$publicBase64 = $publicPEM `
		-replace "-----BEGIN PUBLIC KEY-----", "" `
		-replace "-----END PUBLIC KEY-----", "" `
		-replace "\s", ""

	$publicBytes = [Convert]::FromBase64String($publicBase64)

	$publicRSA = [System.Security.Cryptography.RSA]::Create()
	$publicRSA.ImportSubjectPublicKeyInfo($publicBytes, [ref]$null)

	Write-Host "RSA-Keypair loaded from file..."

}



function ConvertTo-Base32 {
    param(
        [byte[]]$Bytes
    )

    $alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"
    $bits = ""

    foreach ($byte in $Bytes) {
        $bits += [Convert]::ToString($byte, 2).PadLeft(8, '0')
    }

    $result = ""

    for ($i = 0; $i -lt $bits.Length; $i += 5) {
        $chunk = $bits.Substring($i, [Math]::Min(5, $bits.Length - $i))

        if ($chunk.Length -lt 5) {
            $chunk = $chunk.PadRight(5, '0')
        }

        $value = [Convert]::ToInt32($chunk, 2)
        $result += $alphabet[$value]
    }

    return $result
}



function New-TOTP {
    param (
        [Parameter(Mandatory = $true)]
        [string]$Secret,

        [ValidateRange(1, 10)]
        [int]$Digits = 6,

        [ValidateRange(1, 3600)]
        [int]$Period = 30
    )

    # Base32 Secret dekodieren
    $base32 = $Secret.Trim().TrimEnd('=').ToUpperInvariant()
    $alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567"

    $buffer = 0
    $bits = 0
    $keyBytes = [System.Collections.Generic.List[byte]]::new()

    foreach ($char in $base32.ToCharArray()) {
        $value = $alphabet.IndexOf($char)

        if ($value -lt 0) {
            throw "Ungültiges Base32-Zeichen: $char"
        }

        $buffer = ($buffer -shl 5) -bor $value
        $bits += 5

        if ($bits -ge 8) {
            $bits -= 8
            $keyBytes.Add(
                [byte](($buffer -shr $bits) -band 0xFF)
            )
            $buffer = $buffer -band ((1 -shl $bits) - 1)
        }
    }

    $key = $keyBytes.ToArray()

    if ($key.Length -eq 0) {
        throw "Das Base32-Secret ist leer oder ungültig."
    }

    # Zeit-Counter berechnen
    $unixTime = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $counter = [long][math]::Floor($unixTime / $Period)

    # Counter in 8 Byte Big Endian umwandeln
    $counterBytes = [byte[]]::new(8)

    for ($i = 7; $i -ge 0; $i--) {
        $counterBytes[$i] = [byte]($counter -band 0xFF)
        $counter = $counter -shr 8
    }

    # HMAC-SHA1 berechnen
    $hmac = [System.Security.Cryptography.HMACSHA1]::new($key)

    try {
        $hash = $hmac.ComputeHash($counterBytes)
    }
    finally {
        $hmac.Dispose()
    }

    # Dynamic Truncation (RFC 4226)
    $offset = $hash[$hash.Length - 1] -band 0x0F

    $binary =
        (($hash[$offset] -band 0x7F) -shl 24) -bor
        (($hash[$offset + 1] -band 0xFF) -shl 16) -bor
        (($hash[$offset + 2] -band 0xFF) -shl 8) -bor
        ($hash[$offset + 3] -band 0xFF)

    # OTP berechnen
    $modulo = [math]::Pow(10, $Digits)
    $otp = $binary % $modulo

    $otp = [long]($binary % $modulo)
	return $otp.ToString("D$Digits")
}


$PathToOwnECDSAPrivateKey=".\PrivateECDSAKey.pem"
$PathToOwnECDSAPublicKey=".\PublicECDSAKey.pem"
$PathToOwnECDSASignature=".\ECDSASignature.sig"

$PathToOwnRSAPrivateKey=".\PrivateRSAKey.pem"
$PathToOwnRSAPublicKey=".\PublicRSAKey.pem"

$PathToOwnMLKEMPrivateKey=".\PrivateMLKEMKey.pem"
$PathToOwnMLKEMPublicKey=".\PublicMLKEMKey.pem"

$PathToOwnMLDSAPrivateKey=".\PrivateMLDSAKey.der"
$PathToOwnMLDSAPublicKey=".\PublicMLDSAKey.der"

#Script starts here...

GenerateRSAKeys
ImportRSAKeys
GenerateECDSAKeys
GenerateMLKEMKeys
GenerateMLDSAKeys
#GenerateMLDSASignature -message "Test"

$curve = [System.Security.Cryptography.ECCurve]::CreateFromFriendlyName('secp256r1')
$ecdsa = [System.Security.Cryptography.ECDsa]::Create($curve)

$Port = 8080
$Listener = [System.Net.Sockets.TcpListener]::new(
    [System.Net.IPAddress]::Any,
    $Port
)

try {
    $Listener.Start()

    Write-Host "TCP-Listener started on port $Port"
    Write-Host "Waiting for connections..."

    while ($true) {

        $Client = $Listener.AcceptTcpClient()
        $RemoteEndpoint = $Client.Client.RemoteEndPoint

        Write-Host "`nConnected: $RemoteEndpoint" -ForegroundColor Green

        $Stream = $Client.GetStream()

        # Buffer
        $Buffer = New-Object byte[] 4096

        try {
            while (($BytesRead = $Stream.Read($Buffer, 0, $Buffer.Length)) -gt 0) 
			{

                # Empfangene Bytes in Text umwandeln
                $ReceivedData = [System.Text.Encoding]::UTF8.GetString(
                    $Buffer, 0, $BytesRead
                )

                #Write-Host "Received: $ReceivedData" -ForegroundColor Cyan
				$JsonData = $ReceivedData | ConvertFrom-Json -AsHashtable
				if ($JsonData.ContainsKey("ECDSAPubKey")) 
					{
						Write-Host "Public ECDSA key from B4x received..."
						$B4XPublicECDSAKeyPEM=$JsonData.ECDSAPubKey
						
						#Generate shared secret						
						$SharedECDSASecret=GenerateECDSASharedSecret -RemotePublicECDSAKey $B4XPublicECDSAKeyPEM
						write-host "Secret: $SharedECDSASecret" -ForegroundColor Green
						
						$MessageToSign="hello"
						$ECDSASignature=GenerateECDSASignature -MessageToSign $MessageToSign
						
						#otp
						#Secret
						$OTPSecret = "Secret"
						$OTPsecretBytes = [System.Text.Encoding]::UTF8.GetBytes($OTPSecret)
						$base32Secret = ConvertTo-Base32 -Bytes $OTPsecretBytes
						Write-Host "Base32 Secret: $base32Secret"
						$Base32SecretBytes=[System.Text.Encoding]::UTF8.GetBytes($base32Secret)
						$otp = New-TOTP -Secret $base32Secret
						Write-Host "My OTP Code: $otp"
						
						$OwnPublicECDSAKey=Get-Content $PathToOwnECDSAPublicKey -Raw
						
						#Send a map to B4x						
						$map = @{
						ECDSAPubKey = $OwnPublicECDSAKey
						ECDSASecret = $SharedECDSASecret
						ECDSAMessage=$MessageToSign
						ECDSASignature=$ECDSASignature
						OTP=$OTP
						}
						$json = ConvertTo-Json -InputObject $map
						$bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
						$Stream.Write($bytes, 0, $bytes.Length)
						$Stream.Flush()
	
					}
					if ($JsonData.ContainsKey("ECDSAMessage")) 
					{
						#compare secrets
						If($SharedECDSASecret -eq $JsonData.ECDSASecret)
						{
							Write-Host "ECDSA Secrets are equal :-)" -ForegroundColor Green
						}
						else
						{
							Write-Host "ECDSA Secrets are NOT equal!!!" -ForegroundColor red
							Write-Host "My secret : $secret"
							Write-Host "B4x secret: $($JsonData.Secret)"
						}
												
						#Verify with remote public key from B4x
						$B4XMessage=$JsonData.ECDSAMessage
						$B4XMessageBytes=[System.Text.Encoding]::UTF8.GetBytes($B4XMessage)
						$B4XSignature=$JsonData.ECDSASignature
						Write-Host "B4X Message: $B4XMessage"
						Write-Host "B4X Signature: $B4XSignature"
												
						$SignatureBytes=[Convert]::FromHexString($B4XSignature)
												
						$isVerified=VerifyECDSASignature -MessageBytes $B4XMessageBytes -PublicECDSAKey $B4XPublicECDSAKeyPEM -ECDSASignatureBytes $SignatureBytes
												
						if ($isVerified -eq $true)
						{
							Write-Host "ECDSA Signature is valid :-)" -ForegroundColor Green
						}
						else
						{
							Write-Host "ECDSA Signature is NOT valid :-(" -ForegroundColor Red
						}
						$OTPSecret = "Secret"
						# Secret in Bytes umwandeln
						$OTPsecretBytes = [System.Text.Encoding]::UTF8.GetBytes($OTPSecret)
						# Base32 kodieren
						$base32Secret = ConvertTo-Base32 -Bytes $OTPsecretBytes
						Write-Host "Base32 Secret: $base32Secret"
						# TOTP mit den ursprünglichen Bytes berechnen
						$Base32SecretBytes=[System.Text.Encoding]::UTF8.GetBytes($base32Secret)
						$otp = New-TOTP -Secret $base32Secret
						$B4JOTP=$JsonData.B4JOTP
						
						write-host "B4J-OTP $B4JOTP vs. my OTP: $otp"
						if ($B4JOTP -eq $OTP)
						{
							Write-Host "OTP is equal)" -ForegroundColor Green
						}
						else
						{
							Write-Host "OTP NOT equal. Try again (maybe the timestamps didn't match)" -ForegroundColor Red
						}
					}
					#for RSA
					if ($JsonData.ContainsKey("RSAPublicKey")) 
					{
						#Import Public RSA Key...
						$ForeignPublicRSAKeyPEM = $JsonData.RSAPublicKey
						#write-host "Foreign Public RSA-Key received: $ForeignPublicRSAKeyPEM"
						
						$rsa = [System.Security.Cryptography.RSA]::Create()
						$rsa.ImportFromPem($ForeignPublicRSAKeyPEM)

						# Ursprüngliche Daten laden
						$data = [System.Text.Encoding]::UTF8.GetBytes($JsonData.RSAMessage)

						# Signatur aus Base64 laden
						$signature = [Convert]::FromBase64String($JsonData.RSASignature)
						
						# Signatur überprüfen (SHA256 + PKCS#1 v1.5)
						$isValid = $rsa.VerifyData(
							$data,
							$signature,
							[System.Security.Cryptography.HashAlgorithmName]::SHA256,
							[System.Security.Cryptography.RSASignaturePadding]::Pkcs1
						)

						if ($isValid) {
							Write-Host "RSA Signature is valid :-)" -ForegroundColor Green
						}
						else {
							Write-Host "RSA Signature invalid!!!" -ForegroundColor Red
						}
						#load private rsa key and sign a Message
						$pem = Get-Content $PathToOwnRSAPrivateKey -Raw
						$rsa = [System.Security.Cryptography.RSA]::Create()
						$rsa.ImportFromPem($pem)

						# Nachricht signieren
						$message = "This is a message from PowerShell..."
						$data = [System.Text.Encoding]::UTF8.GetBytes($message)

						$signature = $rsa.SignData(
							$data,
							[System.Security.Cryptography.HashAlgorithmName]::SHA256,
							[System.Security.Cryptography.RSASignaturePadding]::Pkcs1
						)

						# Signatur Base64 ausgeben
						$signatureBase64 = [Convert]::ToBase64String($signature)

						#Write-Host "RSA-Signature: $signatureBase64"
						
						#send own RSA public key and Signature
						$RSAPublicKeyPEM = Get-Content $PathToOwnRSAPublicKey -Raw						
						$map = @{
						RSAPubKey = $RSAPublicKeyPEM
						RSAMessage = $Message
						RSASignature = $signatureBase64
						}
						$json = ConvertTo-Json -InputObject $map
						$bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
						$Stream.Write($bytes, 0, $bytes.Length)
						$Stream.Flush()

					}
					if ($JsonData.ContainsKey("AESEncryptedMessage")) 
					{
						# Decrypt
						$AESEncryptedMessage=$JsonData.AESEncryptedMessage
						$PW = "SecretPW"
						$bytes = [System.Text.Encoding]::UTF8.GetBytes($PW)
						$sha256 = [System.Security.Cryptography.SHA256]::Create()
						$key = $sha256.ComputeHash($bytes)
						$decrypted = Decrypt-AESGCM -EncryptedBase64 $AESEncryptedMessage -Key $key
						Write-Host "AES decrypted: $decrypted"
						
						#Encrypt
						$message = "This is a AES encrypted message from PowerShell..."
						$encrypted = Encrypt-AESGCM -Data $message -Key $key

						$map = @{
						AESEncryptedMessage = $encrypted
						}
						$json = ConvertTo-Json -InputObject $map
						$bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
						$Stream.Write($bytes, 0, $bytes.Length)
						$Stream.Flush()

					}
					if ($JsonData.ContainsKey("MLKEMPubKey")) 
					{
						Write-Host "MLKEMPubKey key received..."
						$B4XMLKEMPubKey=$JsonData.MLKEMPubKey
						$MLKEMCypherText=GenerateCyphertextMLKEM -RemotePublicMLKEMKey $B4XMLKEMPubKey 
						$MLKEMPublicKeyB64  = get-Content $PathToOwnMLKEMPublicKey -raw
						$map = @{
							MLKEMCypherText= $MLKEMCypherText
							MLKEMPublicKey=$MLKEMPublicKeyB64
						}
						$json = ConvertTo-Json -InputObject $map
						$bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
						$Stream.Write($bytes, 0, $bytes.Length)
						$Stream.Flush()
					}
					if ($JsonData.ContainsKey("Ciphertext")) 
					{
						Write-Host "MLKEM Ciphertext received..."
						$B4XMLKEMCiphertext=$JsonData.Ciphertext
						$Secret=GenerateMLKEMSecretFromCiphertext -Ciphertext $B4XMLKEMCiphertext
						
						write-host "MLKEM-Secret: $Secret" -ForegroundColor Yellow
					}
				
            }
        }
        finally {
            $Stream.Close()
            $Client.Close()

            Write-Host "Connection closed..."
        }
    }
}
catch {
    Write-Host "Fehler: $_" -ForegroundColor Red
}
finally {
    $Listener.Stop()
    Write-Host "Listener stopped..."
}






