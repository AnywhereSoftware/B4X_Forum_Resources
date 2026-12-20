### Steps to configure custom Java + JavaFX versions by Erel
### 12/17/2026
[B4X Forum - B4J - Tutorials](https://www.b4x.com/android/forum/threads/172838/)

Since Java 9, JavaFX - the UI SDK that B4J UI apps depend on, is not part of Java SDK. The Java package that you can download from <https://www.b4x.com/b4j.html> includes JavaFX, however if you want to use different versions or run on different platforms you might need to configure the two components yourself.  
  
Step 1. Download Java JDK. The currently recommended version if Java 19, though newer versions should probably work as well. OpenJDK archive: <https://jdk.java.net/archive/>  
  
Step 2. Download JavaFX: <https://gluonhq.com/products/javafx/>  
  
Step 3. Unpack both packages. Copy the javafx-sdk-xx to the jdk folder.  
Step 4. Rename this folder to javafx.  
  
The folder content should look like this:  
  
![](https://www.b4x.com/android/forum/attachments/175562)  
  
If you want to run a UI jar without building a standalone package:  
1. Copy release\_java\_modules.txt from B4J installation folder and put it together with the jar.  
Assuming that the folder name is jdk-19  
  
2. The command:  
jdk-19/bin/java @"release\_java\_modules.txt" -p jdk-19/javafx/lib -jar yourjar.jar