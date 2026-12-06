B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Value, DisplayName: Text to copy, FieldType: String, DefaultValue:
#DesignerProperty: Key: Text, DisplayName: Button text, FieldType: String, DefaultValue: Copy
#DesignerProperty: Key: CopiedText, DisplayName: Text after copying, FieldType: String, DefaultValue: Copied
#DesignerProperty: Key: Variant, DisplayName: Variant, FieldType: String, DefaultValue: outline, List: default|secondary|outline|ghost
#DesignerProperty: Key: Size, DisplayName: Size, FieldType: String, DefaultValue: default, List: sm|default|lg
#Event: Copied (Text As String)

'ModernUI copy button: copies Value to the clipboard and, for a moment, changes into a check with the
'CopiedText ("Copied") so the user knows it worked. With Text "" it is an icon-only button; give it a
'ContentDescription then. Set Value before or after the tap; it is read when the button is pressed.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private btn As MUButton
	Private mValue As String
	Private mText As String = "Copy"
	Private mCopiedText As String = "Copied"
	Private mVariant As String = "outline"
	Private mSize As String = "default"
	Private mDescription As String
	Private mToken As Int
	Private mDuration As Int = 1600
	Private mDisposed As Boolean
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
End Sub

Public Sub AddToParent (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
	Dim b As B4XView = xui.CreatePanel("")
	Parent.AddView(b, Left, Top, Width, Height)
	Dim props As Map
	props.Initialize
	DesignerCreateView(b, Null, props)
End Sub

Public Sub DesignerCreateView (Base As Object, Lbl As Label, Props As Map)
	mBase = Base
	Tag = mBase.Tag
	mBase.Tag = Me
	mValue = Props.GetDefault("Value", mValue)
	mText = Props.GetDefault("Text", mText)
	mCopiedText = Props.GetDefault("CopiedText", mCopiedText)
	mVariant = Props.GetDefault("Variant", mVariant)
	mSize = Props.GetDefault("Size", mSize)
	mBase.Color = xui.Color_Transparent
	btn.Initialize(Me, "btn")
	btn.AddToParent(mBase, 0, 0, mBase.Width, mBase.Height)
	Show(False)
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	If btn.IsInitialized = False Then Return
	btn.mBase.SetLayoutAnimated(0, 0, 0, Width, Height)
	btn.Base_Resize(Width, Height)
End Sub

Private Sub Show (Done As Boolean)
	btn.Variant = mVariant
	btn.Size = mSize
	If Done Then
		btn.Icon = "check"
		If mText <> "" Then btn.Text = mCopiedText Else btn.Text = ""
		btn.ContentDescription = mCopiedText
	Else
		btn.Icon = "copy"
		btn.Text = mText
		If mDescription <> "" Then
			btn.ContentDescription = mDescription
		Else If mText <> "" Then
			btn.ContentDescription = mText
		Else
			btn.ContentDescription = "Copy"
		End If
	End If
End Sub

Private Sub btn_Click
	If mDisposed Then Return
	MUNative.CopyToClipboard(mValue)
	Show(True)
	MUNative.Announce(btn.mBase, mCopiedText)
	MUKit.Raise1(mCallback, mEventName, "_Copied", mValue)
	mToken = mToken + 1
	Dim mine As Int = mToken
	Sleep(mDuration)
	If mine = mToken And mDisposed = False Then Show(False)
End Sub
#if B4J
Private Sub btn_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then btn_Click
End Sub
#end if

Public Sub ApplyTheme
	If btn.IsInitialized Then btn.ApplyTheme
End Sub

'The text that is copied when the button is pressed.
Public Sub setValue (Text As String)
	mValue = Text
End Sub

Public Sub getValue As String
	Return mValue
End Sub

Public Sub setText (Text As String)
	mText = Text
	If btn.IsInitialized Then Show(False)
End Sub

Public Sub getText As String
	Return mText
End Sub

Public Sub setCopiedText (Text As String)
	mCopiedText = Text
End Sub

Public Sub getCopiedText As String
	Return mCopiedText
End Sub

'How long the button says CopiedText, in milliseconds (default 1600). A longer time helps people who read slowly or use a screen reader.
Public Sub setCopiedDuration (Value As Int)
	mDuration = Max(500, Value)
End Sub

Public Sub getCopiedDuration As Int
	Return mDuration
End Sub

Public Sub setVariant (Value As String)
	mVariant = Value
	If btn.IsInitialized Then Show(False)
End Sub

Public Sub getVariant As String
	Return mVariant
End Sub

Public Sub setSize (Value As String)
	mSize = Value
	If btn.IsInitialized Then Show(False)
End Sub

Public Sub getSize As String
	Return mSize
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	If btn.IsInitialized Then Show(False)
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If btn.IsInitialized Then btn.Dispose
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
