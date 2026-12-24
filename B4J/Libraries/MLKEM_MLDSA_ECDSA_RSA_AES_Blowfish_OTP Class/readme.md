### MLKEM/MLDSA/ECDSA/RSA/AES/Blowfish/OTP Class by KMatle
### 12/19/2026
[B4X Forum - B4J - Libraries](https://www.b4x.com/android/forum/threads/172856/)

This Class supports MLKEM/MLDSA/ECDSA plus RSA/AES/Blowfish/OTP generation  
  
All methods are tested against .net (via PowerShell). I did not provide all possible variations (like for AES). Please use/improve it like you qish.  
  
Quick start:  
  
- unzip the B4J project  
- Download the BouncyCastle jars (google for it…)  

```B4X
#AdditionalJar: bcprov-jdk18on-1.86  
#AdditionalJar: bcpkix-jdk18on-1.86  
#AdditionalJar: bcutil-jdk18on-1.86
```

  
- copy the three libs to your additional libs folder  
- used libs:  
![](https://www.b4x.com/android/forum/attachments/175596)  
- start the B4J project once (it copies the included PowerShell script to the given folder)  
- edit the ip address to the one of your machine  
  
Start the script. It will start a listener to receive the testdata from B4J.  
  
  
**MLDSA**  
  
It's the newest "post-quantum cryptography" signature creation with sign & verify examples included. Similar to RSA or ECDSA but much safer.  
  
**MLKEM**  
  
Also part of "post-quantum cryptography" to create a shared secret without transfering it. This can be later used with AES256 to en-/decrypt data  
  
How it works:  
  
- A and B want to communicate and need to exchange an ecnryption key without transfering the key   
- A sends its public MLKEM key to B  
- B creates the secret with it's private key and generates a ciphertext (aka "encapsulation") and sends this back to A  
- A creates the same secret with its private key and the ciphertext  
- both sides have the same key now   
  
Note that this is a one way creation with different data (one side starts and only this side generates the ciphertext). If B starts the same process after, you get a different key. In some cases this is wanted for a two key communication like A2B: Key1, B2A: Key2.  
   
In ECDSA you always get the shared secret by just using the (same) public & private keys. MLKEM works with an additional ciphertext for the generation which only ONE side generates.