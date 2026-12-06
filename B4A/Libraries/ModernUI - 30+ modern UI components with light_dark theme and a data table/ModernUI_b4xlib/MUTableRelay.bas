B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
'Internal helper of MUTable. A component raises its events through CallSub and sets no Sender, so a list of
'controls (one checkbox per column, for instance) cannot tell which one changed. Each control gets its own
'relay, which forwards the event together with its Id.
Sub Class_Globals
	Private mOwner As Object
	Private mId As String
End Sub

Public Sub Initialize (Owner As Object, Id As String)
	mOwner = Owner
	mId = Id
End Sub

'Event of an MUCheckbox created with the event name "cb".
Public Sub cb_ValueChanged (Value As Boolean)
	CallSub3(mOwner, "RelayChanged", mId, Value)
End Sub
