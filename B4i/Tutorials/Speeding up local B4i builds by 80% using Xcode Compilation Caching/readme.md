### Speeding up local B4i builds by 80% using Xcode Compilation Caching by b4x-de
### 12/14/2026
[B4X Forum - B4i - Tutorials](https://www.b4x.com/android/forum/threads/172820/)

Hi everyone,  
  
While investigating the build times of a rather large B4i project, I discovered that Xcode 26 introduced a compilation cache that can significantly reduce build times, even when performing clean builds. Here are my results in detail:  
  
[TABLE]  
[TR]  
[TH]Build[/TH]  
[TH]Duration[/TH]  
[/TR]  
[TR]  
[TD]Without compilation cache[/TD]  
[TD]9:33 min[/TD]  
[/TR]  
[TR]  
[TD]First build with cache[/TD]  
[TD]10:01 min[/TD]  
[/TR]  
[TR]  
[TD]Second build with cache[/TD]  
[TD]**1:50 min**[/TD]  
[/TR]  
[/TABLE]  
  
How to use it  
**1.** Create a text file named [ICODE]CompilationCache.xcconfig[/ICODE] in your B4iBuildServer folder, next to [ICODE]B4iBuildServer.jar[/ICODE], containing:  

```B4X
COMPILATION_CACHE_ENABLE_CACHING = YES
```

  
**2.** Create a file named [ICODE]start-with-cache.command[/ICODE] in the same folder:  

```B4X
#!/bin/sh  
  
cd "$(dirname "$0")" || exit 1  
  
export XCODE_XCCONFIG_FILE="$PWD/CompilationCache.xcconfig"  
  
java -jar B4iBuildServer.jar
```

  
**3.** Make the script executable using Terminal:  

```B4X
chmod +x start-with-cache.command
```

  
**4.** Stop your running B4iBuildServer and restart it using the new script.  
If you normally use a specific Java installation, keep your existing Java launch command.  
The [ICODE]XCODE\_XCCONFIG\_FILE[/ICODE] environment variable allows additional build settings to be passed to Xcode. The B4iBuildServer inherits this environment variable and passes it on to its Xcode processes.  
Xcode can then reuse previously compiled results when the compiler inputs are unchanged. The first build populates the cache, so don't expect an immediate improvement. Perform a second build of the same project to measure the difference. No modifications to the B4i IDE, B4iBuildServer JAR or generated Xcode project are required. To disable caching, simply restart the build server using your original startup command.  
More information can be found in Apple's [Xcode 26 Release Notes](https://developer.apple.com/documentation/xcode-release-notes/xcode-26-release-notes).   
  
Best regards,  
Thomas