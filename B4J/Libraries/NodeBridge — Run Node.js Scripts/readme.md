### NodeBridge — Run Node.js Scripts by jkhazraji
### 12/09/2026
[B4X Forum - B4J - Libraries](https://www.b4x.com/android/forum/threads/172772/)

Hi everyone,  
  
in reference to [My wish](https://www.b4x.com/android/forum/threads/b4j-nodejsbridge.170737/) which was had no response, I've wrapped up a small library that lets B4J drive Node.js directly — spawn scripts, install npm packages on the fly, stream stdout/stderr line-by-line, and pass structured payloads into the JS side. No sockets, no HTTP, no daemon: just jShell running node (and npm) as child processes in a working directory you control.  
  
What it does:  
  
Auto-resolves node and npm paths on Windows / macOS / Linux (or you supply your own paths)  
  
 Installs npm packages into a working directory on demand — InstallPackages(List)  
  
 Runs a .js file or inline JS code — RunScriptWithPackages(…)  
  
Streams stdout/stderr line-by-line to your class via events (\_Line, \_Error, \_Finished)  
  
 Passes a structured payload into the JS process via the B4J\_PAYLOAD environment variable (JSON)  
  
Returns the parsed JSON result (if the script prints a JSON line) as a Map — great for Wait For … Complete (res As Map)  
  
  
  
**Requirements**  
B4J libraries: jCore, jShell, jSON (and JavaObject — needed for OS detection and npm path resolution)  
  
Node.js installed, and node on PATH (or pass an explicit path — see Initialize)  
  
npm installed alongside Node  
  
**Installation**  
Copy nodebridge.jar and nodebridge.xml into your B4J Additional Libraries folder.  
  
In the B4J IDE: Project → Libraries Manager → tick NodeBridge (plus jCore, jShell, jSON, javaObject).  
  
That's it — no service, no port, no config file.  
  
  
Happy to hear from you.