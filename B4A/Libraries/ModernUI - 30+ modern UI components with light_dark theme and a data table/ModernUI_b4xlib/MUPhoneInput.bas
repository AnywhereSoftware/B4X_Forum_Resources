B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: Country, DisplayName: Country (ISO code), FieldType: String, DefaultValue: US
#DesignerProperty: Key: Hint, DisplayName: Hint, FieldType: String, DefaultValue: Phone number
#DesignerProperty: Key: Invalid, DisplayName: Invalid, FieldType: Boolean, DefaultValue: False
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: CountryChanged (Iso As String)
#Event: NumberChanged (E164 As String)

'ModernUI phone input (ReUI look): a field with the country code on the left ("US +1" and a chevron that opens a
'list of countries) and the number on the right, grouped while typing for that country ("415 555 0132").
'Number is the digits the user typed, E164 the full international number ("+14155550132") and IsValid is True
'when the digits have the length the country uses. The list has 30 countries; the rules are approximate (they
'check the length, not that the number exists). Call HandleBack from Activity_KeyPress for the back button.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private ring, frame, countryText, chevron, divider, countryTouch, editView As B4XView
	Private edit As MUTextBox
	Private pop As MUPopover
	Private countries As List
	Private mIso As String = "US"
	Private mHint As String = "Phone number"
	Private mInvalid As Boolean
	Private mEnabled As Boolean = True
	Private mFocused As Boolean
	Private mSilent As Boolean
	Private mDescription As String = "Phone number"
	Private mCountryText As String = "Country"
	Private mOpen, mDisposed As Boolean
	Private Const FRAME_H As Int = 36dip
	Private Const COUNTRY_W As Int = 92dip
	Private Const ROW_H As Int = 44dip
End Sub

Public Sub Initialize (Callback As Object, EventName As String)
	mCallback = Callback
	mEventName = EventName
	pop.Initialize(Me, "pop")
	LoadCountries
End Sub

'Name, ISO code, dial code and the grouping of the national number ("#" is a digit).
Private Sub LoadCountries
	countries.Initialize
	Dim data() As String = Array As String( _
		"United States|US|1|### ### ####", "Canada|CA|1|### ### ####", "Mexico|MX|52|## #### ####", _
		"Brazil|BR|55|## #####-####", "Argentina|AR|54|## ####-####", "Chile|CL|56|# #### ####", _
		"Colombia|CO|57|### ### ####", "Peru|PE|51|### ### ###", "Spain|ES|34|### ## ## ##", _
		"France|FR|33|# ## ## ## ##", "Germany|DE|49|#### #######", "Italy|IT|39|### ### ####", _
		"Portugal|PT|351|### ### ###", "United Kingdom|GB|44|#### ######", "Ireland|IE|353|## ### ####", _
		"Netherlands|NL|31|# ########", "Belgium|BE|32|### ## ## ##", "Switzerland|CH|41|## ### ## ##", _
		"Sweden|SE|46|## ### ## ##", "India|IN|91|##### #####", "China|CN|86|### #### ####", _
		"Japan|JP|81|## #### ####", "South Korea|KR|82|## #### ####", "Australia|AU|61|### ### ###", _
		"New Zealand|NZ|64|## ### ####", "South Africa|ZA|27|## ### ####", "Nigeria|NG|234|### ### ####", _
		"Egypt|EG|20|### ### ####", "United Arab Emirates|AE|971|## ### ####", "Turkey|TR|90|### ### ## ##")
	For Each line As String In data
		Dim p() As String = Regex.Split("\|", line)
		Dim m As Map
		m.Initialize
		m.Put("name", p(0))
		m.Put("iso", p(1))
		m.Put("dial", p(2))
		m.Put("pattern", p(3))
		countries.Add(m)
	Next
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
	If countries.IsInitialized = False Then
		pop.Initialize(Me, "pop")
		LoadCountries
	End If
	mIso = Props.GetDefault("Country", mIso).As(String).ToUpperCase
	If CountryOf(mIso).IsInitialized = False Then mIso = "US"
	mHint = Props.GetDefault("Hint", mHint)
	mInvalid = Props.GetDefault("Invalid", mInvalid)
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	ring = xui.CreatePanel("")
	frame = xui.CreatePanel("")
	divider = xui.CreatePanel("")
	Dim l As Label
	l.Initialize("")
	countryText = l
	countryText.SetTextAlignment("CENTER", "LEFT")
	MUNative.SetDecorative(countryText)
	Dim iv As ImageView
	iv.Initialize("")
	chevron = iv
	MUNative.SetDecorative(chevron)
	countryTouch = xui.CreatePanel("country")
	countryTouch.Color = xui.Color_Transparent
	edit.Initialize(Me, "edit", False)
	edit.Mode = "phone"
	editView = edit.View
	edit.MakeTransparent
	mBase.AddView(ring, 0, 0, 1dip, 1dip)
	mBase.AddView(frame, 0, 0, 1dip, 1dip)
	mBase.AddView(divider, 0, 0, 1dip, 1dip)
	mBase.AddView(countryText, 0, 0, 1dip, 1dip)
	mBase.AddView(chevron, 0, 0, 1dip, 1dip)
	mBase.AddView(editView, 0, 0, 1dip, 1dip)
	mBase.AddView(countryTouch, 0, 0, 1dip, 1dip)
	MUNative.SetClipChildren(mBase, False)
	MUNative.SetPadding(editView, 0, 0, 0, 0)
	Layout(mBase.Width, mBase.Height)
	ApplyTheme
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Layout(Width, Height)
End Sub

Private Sub CountryOf (Iso As String) As Map
	For Each m As Map In countries
		If m.Get("iso") = Iso Then Return m
	Next
	Dim none As Map
	Return none
End Sub

Private Sub Layout (Width As Double, Height As Double)
	If frame.IsInitialized = False Then Return
	Dim h As Int = Min(Height, FRAME_H)
	Dim top As Int = (Height - h) / 2
	frame.SetLayoutAnimated(0, 0, top, Width, h)
	ring.SetLayoutAnimated(0, -3dip, top - 3dip, Width + 6dip, h + 6dip)
	countryText.SetLayoutAnimated(0, 12dip, top, COUNTRY_W - 36dip, h)
	chevron.SetLayoutAnimated(0, COUNTRY_W - 24dip, top + (h - 14dip) / 2, 14dip, 14dip)
	divider.SetLayoutAnimated(0, COUNTRY_W, top + 6dip, 1dip, h - 12dip)
	countryTouch.SetLayoutAnimated(0, 0, 0, COUNTRY_W, Height)
	editView.SetLayoutAnimated(0, COUNTRY_W + 10dip, top, Max(1dip, Width - COUNTRY_W - 20dip), h)
	MUNative.SetRipple2(countryTouch, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.06), MUTheme.ControlRadius, 0, top)
End Sub

Public Sub ApplyTheme
	If mBase.IsInitialized = False Or mDisposed Then Return
	Dim borderColor As Int = MUTheme.GetColor(MUTheme.CONTROL)
	Dim ringColor As Int = 0
	If mInvalid Then
		borderColor = MUTheme.GetColor(MUTheme.DESTRUCTIVE)
		Dim alpha As Float = 0.2
		If MUTheme.IsDark Then alpha = 0.4
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.DESTRUCTIVE), alpha)
	Else If mFocused Or mOpen Then
		borderColor = MUTheme.GetColor(MUTheme.RING)
		ringColor = MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.RING), 0.5)
	End If
	frame.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 1dip, borderColor, MUTheme.ControlRadius)
	If ringColor <> 0 Then
		ring.SetColorAndBorder(xui.Color_Transparent, 3dip, ringColor, MUTheme.ControlRadius + 3dip)
		ring.Visible = True
	Else
		ring.Visible = False
	End If
	divider.Color = MUTheme.GetColor(MUTheme.BORDER)
	Dim c As Map = CountryOf(mIso)
	countryText.Font = MUTheme.Font(14, 500)
	countryText.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	countryText.Text = mIso & " +" & c.Get("dial")
	Dim bmp As B4XBitmap = MUIcons.Render("chevron-down", 14dip, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), 2)
	If bmp.IsInitialized Then chevron.SetBitmap(bmp)
	edit.Font = MUTheme.Font(14, 400)
	edit.TextColor = MUTheme.GetColor(MUTheme.FOREGROUND)
	edit.HintColor = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	edit.Hint = mHint
	editView.Enabled = mEnabled
	countryTouch.Enabled = mEnabled
	MUNative.SetContentDescription(editView, mDescription)
	Dim word As String = MUTheme.GetCollapsedText
	If mOpen Then word = MUTheme.GetExpandedText
	MUNative.SetContentDescription(countryTouch, mCountryText & ", " & c.Get("name") & " +" & c.Get("dial") & ", " & word)
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
End Sub

'---------------------------------------------------------------------- formatting

Private Sub DigitsOf (Text As String) As String
	Dim sb As StringBuilder
	sb.Initialize
	For i = 0 To Text.Length - 1
		Dim ch As String = Text.SubString2(i, i + 1)
		If "0123456789".Contains(ch) Then sb.Append(ch)
	Next
	Return sb.ToString
End Sub

Private Sub MaxDigits (Pattern As String) As Int
	Dim n As Int = 0
	For i = 0 To Pattern.Length - 1
		If Pattern.SubString2(i, i + 1) = "#" Then n = n + 1
	Next
	Return n
End Sub

'Puts the digits into the groups of the pattern ("4155550132" gives "415 555 0132").
Private Sub GroupDigits (Digits As String, Pattern As String) As String
	Dim sb As StringBuilder
	sb.Initialize
	Dim d As Int = 0
	For i = 0 To Pattern.Length - 1
		If d >= Digits.Length Then Exit
		Dim p As String = Pattern.SubString2(i, i + 1)
		If p = "#" Then
			sb.Append(Digits.SubString2(d, d + 1))
			d = d + 1
		Else
			sb.Append(p)
		End If
	Next
	Return sb.ToString
End Sub

Private Sub edit_TextChanged (Old As String, New As String)
	If mSilent Or mDisposed Then Return
	Dim c As Map = CountryOf(mIso)
	Dim limit As Int = MaxDigits(c.Get("pattern"))
	Dim digits As String = DigitsOf(New)
	If digits.Length > limit Then digits = digits.SubString2(0, limit)
	Dim shown As String = GroupDigits(digits, c.Get("pattern"))
	If shown <> New Then
		mSilent = True
		edit.Text = shown
		edit.SelectionStart = shown.Length
		mSilent = False
	End If
	MUKit.Raise1(mCallback, mEventName, "_NumberChanged", getE164)
End Sub

Private Sub edit_FocusChanged (HasFocus As Boolean)
	mFocused = HasFocus
	ApplyTheme
End Sub

'---------------------------------------------------------------------- country list

Private Sub country_Click
	If mDisposed Or mEnabled = False Then Return
	If mOpen Then
		pop.Close
		Return
	End If
	mOpen = True
	Dim rows As Int = Min(7, countries.Size)
	Dim h As Int = rows * ROW_H + 8dip
	Dim w As Int = Min(300dip, mBase.Width)
	Dim card As B4XView = pop.Show(mBase, w, h)
	MUNative.SetPaneTitle(card, mCountryText)
	Dim sv As MUScrollBox
	sv.Initialize(countries.Size * ROW_H + 8dip, False)
	card.AddView(sv.View, 0, 0, w, h)
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim muted As Int = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	Dim selected As Int = 0
	For i = 0 To countries.Size - 1
		Dim c As Map = countries.Get(i)
		Dim isCurrent As Boolean = (c.Get("iso") = mIso)
		If isCurrent Then selected = i
		Dim row As B4XView = xui.CreatePanel("pick")
		row.Tag = c.Get("iso")
		sv.Panel.AddView(row, 4dip, 4dip + i * ROW_H, w - 8dip, ROW_H)
		If isCurrent Then row.SetColorAndBorder(MUTheme.GetColor(MUTheme.MUTED), 0, 0, MUTheme.ControlRadius) Else row.Color = xui.Color_Transparent
		Dim name As B4XView = MUKit.MakeLabel(row, c.Get("name"), 14, 400, fore, "LEFT", 12dip, 0, w - 100dip, ROW_H)
		MUNative.SetSingleLineEllipsis(name)
		MUNative.SetDecorative(name)
		Dim code As B4XView = MUKit.MakeLabel(row, "+" & c.Get("dial"), 13, 500, muted, "RIGHT", w - 92dip, 0, 76dip, ROW_H)
		MUNative.SetDecorative(code)
		MUNative.SetRipple2(row, MUTheme.WithAlpha(fore, 0.08), MUTheme.ControlRadius, 0, 2dip)
		MUNative.SetContentDescription(row, c.Get("name") & " +" & c.Get("dial"))
		MUNative.SetSelected(row, isCurrent)
	Next
	ApplyTheme
	Sleep(40)
	If mOpen Then sv.ScrollPosition = Max(0, selected * ROW_H - 2 * ROW_H)
End Sub
#if B4J
Private Sub country_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then country_Click
End Sub
#end if

Private Sub pick_Click
	Dim row As B4XView = Sender
	Dim iso As String = row.Tag
	pop.Close
	setCountry(iso)
	MUKit.Raise1(mCallback, mEventName, "_CountryChanged", iso)
	MUKit.Raise1(mCallback, mEventName, "_NumberChanged", getE164)
End Sub
#if B4J
Private Sub pick_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then pick_Click
End Sub
#end if

Private Sub pop_Closed
	mOpen = False
	ApplyTheme
End Sub

'Call it from Activity_KeyPress: closes the list and returns True when the back button was used on it.
Public Sub HandleBack As Boolean
	Return pop.HandleBack
End Sub

'---------------------------------------------------------------------- properties

'The ISO code of the country ("US", "ES"). The digits are kept and grouped for the new country; no event is raised.
Public Sub setCountry (Iso As String)
	Dim v As String = Iso.ToUpperCase
	If CountryOf(v).IsInitialized = False Then
		Log("MUPhoneInput: unknown country '" & Iso & "', keeping " & mIso & ".")
		Return
	End If
	mIso = v
	If edit.IsInitialized Then
		Dim c As Map = CountryOf(mIso)
		Dim digits As String = DigitsOf(edit.Text)
		Dim limit As Int = MaxDigits(c.Get("pattern"))
		If digits.Length > limit Then digits = digits.SubString2(0, limit)
		mSilent = True
		edit.Text = GroupDigits(digits, c.Get("pattern"))
		mSilent = False
		ApplyTheme
	End If
End Sub

Public Sub getCountry As String
	Return mIso
End Sub

'The digits that were typed, without spaces.
Public Sub getNumber As String
	If edit.IsInitialized = False Then Return ""
	Return DigitsOf(edit.Text)
End Sub

Public Sub setNumber (Digits As String)
	If edit.IsInitialized = False Then Return
	Dim c As Map = CountryOf(mIso)
	Dim d As String = DigitsOf(Digits)
	Dim limit As Int = MaxDigits(c.Get("pattern"))
	If d.Length > limit Then d = d.SubString2(0, limit)
	mSilent = True
	edit.Text = GroupDigits(d, c.Get("pattern"))
	mSilent = False
End Sub

'The full international number: "+" and the dial code and the digits ("+14155550132"). "" when no digits were typed.
Public Sub getE164 As String
	Dim d As String = getNumber
	If d = "" Then Return ""
	Dim c As Map = CountryOf(mIso)
	Return "+" & c.Get("dial") & d
End Sub

'True when the digits have the length the country uses.
Public Sub getIsValid As Boolean
	Dim c As Map = CountryOf(mIso)
	Return getNumber.Length = MaxDigits(c.Get("pattern"))
End Sub

Public Sub setHint (Value As String)
	mHint = Value
	ApplyTheme
End Sub

Public Sub getHint As String
	Return mHint
End Sub

Public Sub setInvalid (Value As Boolean)
	mInvalid = Value
	ApplyTheme
End Sub

Public Sub getInvalid As Boolean
	Return mInvalid
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	ApplyTheme
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	ApplyTheme
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

'The word a screen reader says for the country button ("Country, Spain +34"), to translate the control.
Public Sub SetCountryText (Value As String)
	mCountryText = Value
	ApplyTheme
End Sub

#if B4A
Public Sub getEditText As EditText
	Dim e As EditText = edit.Native
	Return e
End Sub
#else if B4J
Public Sub getEditText As Object
	Return edit.Native
End Sub
#end if

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	pop.Dispose
	If editView.IsInitialized Then editView.Enabled = False
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
