### ECDSA library by KMatle
### 11/25/2026
[B4X Forum - B4A - Libraries](https://www.b4x.com/android/forum/threads/172669/)

With the help from ChatGPT I've created this ECDSA library which supports  
  
- creating ECDSA keypairs (all curves BC supports)  
- ex-/importing keys (PEM format)  
- ex-/importing encrypted private keys (pkcs8# PEM format)  
- creating a shared secret (own private key & remote/foreign public key)  
- signing & verifying data   
- hashing (all algorythms BC supports)  
  
  
As an extra  
  
- hash data with all supported algorythms of BC  
- Base64 en-/decode  
- Base32 encode (for authenticatior apps or OTP)  
- OTP creation  
- creating QRCode data for authenticator apps  
  
Copy these files to the additional libs folder  
![](https://www.b4x.com/android/forum/attachments/175098)  
  
**Just start the app, click the button and watch the logs. It's easy to use. I've added all usecases in the code.**