###  VideoStreaming by Star-Dust
### 12/03/2026
[B4X Forum - B4X - Tutorials](https://www.b4x.com/android/forum/threads/172712/)

For some time I have been studying a way to transmit and receive audio and video quickly. We already have an example created by Erel ([**CCTV**](https://www.b4x.com/android/forum/threads/mjpeg-cctv-server.73792/#content)) and I created something in B4J using VLC ([**here**](https://www.b4x.com/android/forum/threads/sd_streaming-demo.146306/)), but I was not satisfied with speed, quality and simplicity of implementation.  
  
I made a further attempt using a Huffman compression algorithm that I implemented a few years ago, it is not yet satisfactory but it gives a general idea of how to do it.  
Finally I added an algorithm that divides the moving image into a grid and updates only the squares that change… even so I'm not satisfied.  
The Sender is written in B4A and the Receivers in B4A and B4J  
  
Now I am no longer able to go further, it is beyond my competence, but I would like to share the work done to date, perhaps it can be useful to someone else.  
  
(For the moment I will only provide you with the latest version, but the intermediate versions that I will provide you later are also interesting)  
  
A good day