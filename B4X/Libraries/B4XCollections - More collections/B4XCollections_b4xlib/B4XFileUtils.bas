B4J=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=10.7
@EndOfDesignText@
Sub Process_Globals
	#if B4J or B4A
	Private NioPath, NioPaths As JavaObject
	Private NioPathEmptyArgs() As String
	Private NioPathEmptyLinkOptions As JavaObject
	#End If
	Public Const OS_WINDOWS = "windows", OS_MAC = "mac", OS_LINUX = "linux", OS_ANDROID = "android", OS_IOS = "ios" As String
End Sub

'Replaces the file extension or adds one if the filename has none, preserving the directory prefix.
'NewExtension is the extension without the leading dot.
'This method does not modify the actual file. Use Rename to rename a file.
Public Sub ReplaceExtension(Path As String, NewExtension As String) As String
	Dim ext As String = Extension(Path, True)
	Return Path.SubString2(0, Path.Length - ext.Length) & IIf(NewExtension <> "",  "." & NewExtension, "")
End Sub

'Returns the file extension.
Public Sub Extension(Path As String, WithLeadingDot As Boolean = False) As String
	Dim FileName As String = Name(Path)
	Dim i As Int = FileName.LastIndexOf(".")
	If i > 0 Then
		Return FileName.SubString(IIf(WithLeadingDot, i, i + 1))
	Else
		Return ""
	End If
End Sub

'Returns the file name without extension and without the directory prefix.
Public Sub NameWithoutExtension (Path As String) As String
	Path = Name(Path)
	Dim ext As String = Extension(Path, True)
	If ext = "" Then
		Return Path
	Else
		Return Path.SubString2(0, Path.Length - ext.Length)
	End If
End Sub

'Returns the file or folder name.
Public Sub Name(Path As String) As String
	#if B4J
	Return File.GetName(Path)
	#Else
	Path = RemoveTrailingSlash(Path)
	Dim i As Int = Path.LastIndexOf("/")
	Return IIf(i < Path.Length - 1, Path.SubString(i + 1), "")
	#End If
End Sub

'Returns the file or folder parent.
Public Sub Parent(Path As String) As String
	#If B4J
	Return File.GetFileParent(Path)
	#Else
	Path = RemoveTrailingSlash(Path)
	Dim i As Int = Path.LastIndexOf("/")
	If i = 0 Then Return "/"
	If i < 0 Then Return ""
	Return Path.SubString2(0, i)
	#End If
End Sub

'Renames a file or folder.
Public Sub Rename(Source As String, Target As String)
	#if B4A or B4J
	Dim Source1, Target1 As JavaObject
	Source1.InitializeNewInstance("java.io.File", Array(Source))
	Target1.InitializeNewInstance("java.io.File", Array(Target))
	If Source1.RunMethod("renameTo", Array(Target1)) = False Then ThrowException($"Failed to rename ${Source} to ${Target}"$)
	#else if B4i
	Me.As(NativeObject).RunMethod("renameFile::", Array(Source, Target))
	#end if
End Sub


'Copies a complete folder. Source and Target are expected to be absolute paths.
'Recursive - True (default) to copy subfolders.
Public Sub CopyFolder(Source As String, Target As String, Recursive As Boolean = True)
	If File.Exists(Target, "") = False Then File.MakeDir(Target, "")
	Source = RemoveTrailingSlash(Source)
	Target = RemoveTrailingSlash(Target)
	Dim Files As List = ListFilesPlus(Source, Recursive)
	For i = 0 To Files.Size - 1
		Dim path As String = Files.Get(i)
		If File.IsDirectory(path, "") Then
			If Recursive Then
				File.MakeDir(Target & path.SubString(Source.Length), "")
			End If
			Files.Set(i, "")
		End If
	Next
	For Each path As String In Files
		If path = "" Then Continue
		File.Copy(path, "", Target & path.SubString(Source.Length), "")
	Next
End Sub

Private Sub RemoveTrailingSlash(s As String) As String
	If s.Length <= 1 Then Return s
	If s.EndsWith("\") = False And s.EndsWith("/") = False Then Return s
	If s.Length = 3 And s.CharAt(1) = ":" Then Return s
	Return s.SubString2(0, s.Length - 1)
End Sub

'Deletes files and optionally subfolders.
'Recursive - Set to true to delete folder content and all subfolders. Be careful!
'RaiseExceptionIfFailedToDelete - If True an exception will be raised if deletion fails.
Public Sub DeleteFolder (Folder As String, Recursive As Boolean, RaiseExceptionIfFailedToDelete As Boolean = True)
	Dim Files As List = ListFilesPlus(Folder, Recursive)
	For Each Path As String In Files
		If Recursive = False And File.IsDirectory(Path, "") Then Continue
		If File.Delete(Path, "") = False And RaiseExceptionIfFailedToDelete Then ThrowException("Failed to delete: " & Path)
	Next
End Sub

'Recursively lists the files and folders in the given folder.
'Extensions - zero or more filter extensions.
'Recursive - set to False for non-recursive.
Public Sub ListFilesPlus(Folder As String, Recursive As Boolean = True, Extensions As List = Null) As List
	Dim res As List
	res.Initialize
	Dim ExtensionsSet As B4XSet
	If Initialized (Extensions) And Extensions.Size > 0 Then
		ExtensionsSet.Initialize
		For Each e As String In Extensions
			e = e.ToLowerCase
			If e.StartsWith(".") Then e = e.SubString(1)
			ExtensionsSet.Add(e)
		Next
	End If
	RecursiveListHelper(Folder, res, B4XCollections.CreateSet, ExtensionsSet, Recursive)
	Return res
End Sub

Private Sub RecursiveListHelper(Folder As String, Result As List, AlreadyListed As B4XSet, Extensions As B4XSet, Recursive As Boolean)
	#if B4J
	Dim CurrentAbs As String = RealPath(Folder)
	#End If
	For Each f As String In File.ListFiles(Folder)
		#if B4J
		Dim CanonicalPath As String = RealPath(File.Combine(Folder, f))
		If CanonicalPath.StartsWith(CurrentAbs) = False Then Continue
		If AlreadyListed.Contains(CanonicalPath) Then Continue
		AlreadyListed.Add(CanonicalPath)
		#End If
		If File.IsDirectory(Folder, f) And Recursive Then
			RecursiveListHelper(File.Combine(Folder, f), Result, AlreadyListed, Extensions, Recursive)
			If Initialized(Extensions) Then Continue
		End If
		If Initialized(Extensions) Then
			Dim i As Int = f.LastIndexOf(".")
			If i > 0 And i < f.Length - 1 Then
				Dim Extension1 As String = f.SubString(i + 1).ToLowerCase
				If Extensions.Contains(Extension1) Then
					Result.Add(File.Combine(Folder, f))
				End If
			End If
		Else
			Result.Add(File.Combine(Folder, f))
		End If
	Next
End Sub

#if B4J Or B4A
'Returns the canonical path. Resolves symlinks if needed.
'B4J, B4A method.
Public Sub RealPath (Path As String) As String
	If NotInitialized(NioPath) Then
		NioPath.InitializeStatic("java.nio.file.Path")
		NioPaths.InitializeStatic("java.nio.file.Paths")
		NioPathEmptyLinkOptions.InitializeArray("java.nio.file.LinkOption", Array())
	End If
	Return NioPaths.RunMethodJO("get", Array(Path, NioPathEmptyArgs)).RunMethodJO("toRealPath", Array(NioPathEmptyLinkOptions)).RunMethod("toString")
End Sub
#End If
#if objc
- (void)renameFile: (NSString*)source :(NSString*)target {
	NSError *error = nil;
   if (![[NSFileManager defaultManager] moveItemAtPath:source toPath:target error:&error])
   		[NSException raise:@"" format:@"Failed to rename %@ to %@: %@, source, target, error"];
}
#end if

'Returns one of the OS constants.
'On B4J, unrecognized OS names fall back to OS_LINUX.
Public Sub DetectOS As String
	#if B4J
	Dim OSName As String = GetSystemProperty("os.name", "").ToLowerCase
	If OSName.StartsWith("windows") Then Return OS_WINDOWS
	If OSName.StartsWith("mac") Or OSName = "darwin" Then Return OS_MAC
	Return OS_LINUX
	#else if B4A
	Return OS_ANDROID
	#Else If B4i
	Return OS_IOS
	#End If
End Sub