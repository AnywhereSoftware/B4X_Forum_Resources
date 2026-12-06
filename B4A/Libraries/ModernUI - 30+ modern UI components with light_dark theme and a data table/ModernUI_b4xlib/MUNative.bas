B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=StaticCode
Version=14.2
@EndOfDesignText@
'The only module with platform-specific calls (Android on B4A, JavaFX on B4J). Every call is wrapped: if one fails,
'the component keeps working without that enhancement. On B4J most accessibility and touch details are no-ops.
Sub Process_Globals
	Private xui As XUI
End Sub

#if B4A
Private Sub StateList (Value As Int) As JavaObject
	Dim csl As JavaObject
	csl.InitializeStatic("android.content.res.ColorStateList")
	Return csl.RunMethod("valueOf", Array(Value))
End Sub
#else if B4J
'A JavaFX Text node with the font of Source, to measure how much room a text needs.
Private Sub TextNode (Source As JavaObject, Value As String) As JavaObject
	Dim t As JavaObject
	t.InitializeNewInstance("javafx.scene.text.Text", Array(Value))
	t.RunMethod("setFont", Array(Source.RunMethod("getFont", Null)))
	Return t
End Sub

'Color as the CSS notation #rrggbb.
Private Sub HexColor (Value As Int) As String
	Dim s As String = Bit.ToHexString(Bit.And(Value, 0xFFFFFF))
	Do While s.Length < 6
		s = "0" & s
	Loop
	Return "#" & s
End Sub
#end if

'Replaces the background of Target with a ripple. CornerPx rounds the ripple mask and
'InsetPx shrinks it vertically so a taller hit area can host a shorter drawn body.
Public Sub SetRipple (Target As B4XView, RippleColor As Int, CornerPx As Float, InsetPx As Int) As Boolean
	Return SetRipple2(Target, RippleColor, CornerPx, 0, InsetPx)
End Sub

'Like SetRipple, with a horizontal inset too (an icon button: a 36dip body in a 48dip hit area).
Public Sub SetRipple2 (Target As B4XView, RippleColor As Int, CornerPx As Float, InsetX As Int, InsetY As Int) As Boolean
#if B4A
	Try
		Dim mask As JavaObject
		mask.InitializeNewInstance("android.graphics.drawable.GradientDrawable", Null)
		mask.RunMethod("setColor", Array(0xFFFFFFFF))
		mask.RunMethod("setCornerRadius", Array(CornerPx))
		Dim ripple As JavaObject
		ripple.InitializeNewInstance("android.graphics.drawable.RippleDrawable", Array(StateList(RippleColor), Null, mask))
		Dim drawable As JavaObject = ripple
		If InsetX > 0 Or InsetY > 0 Then
			Dim inset As JavaObject
			inset.InitializeNewInstance("android.graphics.drawable.InsetDrawable", Array(ripple, InsetX, InsetY, InsetX, InsetY))
			drawable = inset
		End If
		Dim jv As JavaObject = Target
		jv.RunMethod("setBackground", Array(drawable))
		Return True
	Catch
		Log("MUNative.SetRipple: " & LastException.Message)
		Return False
	End Try
#else if B4J
	Return False
#end if
End Sub

'Text read by TalkBack for the view.
Public Sub SetContentDescription (Target As B4XView, Description As String)
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("setContentDescription", Array(Description))
	Catch
		Log("MUNative.SetContentDescription: " & LastException.Message)
	End Try
#else if B4J
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("setAccessibleText", Array(Description))
	Catch
		Log("MUNative.SetContentDescription: " & LastException.Message)
	End Try
#end if
End Sub

'One line of text that ends with an ellipsis when it does not fit.
Public Sub SetSingleLineEllipsis (Target As B4XView)
#if B4A
	Try
		Dim jl As JavaObject = Target
		jl.RunMethod("setSingleLine", Array(True))
		Dim truncate As JavaObject
		truncate.InitializeStatic("android.text.TextUtils$TruncateAt")
		jl.RunMethod("setEllipsize", Array(truncate.GetField("END")))
	Catch
		Log("MUNative.SetSingleLineEllipsis: " & LastException.Message)
	End Try
#else if B4J
	Try
		Dim jl As JavaObject = Target
		jl.RunMethod("setWrapText", Array(False))
		Dim overrun As JavaObject
		overrun.InitializeStatic("javafx.scene.control.OverrunStyle")
		jl.RunMethod("setTextOverrun", Array(overrun.GetField("ELLIPSIS")))
	Catch
		Log("MUNative.SetSingleLineEllipsis: " & LastException.Message)
	End Try
#end if
End Sub

Public Sub SetUnderline (Target As B4XView, On As Boolean)
#if B4A
	Try
		Dim jl As JavaObject = Target
		Dim flags As Int = jl.RunMethod("getPaintFlags", Null)
		If On Then
			flags = Bit.Or(flags, 8)
		Else
			flags = Bit.And(flags, Bit.Not(8))
		End If
		jl.RunMethod("setPaintFlags", Array(flags))
	Catch
		Log("MUNative.SetUnderline: " & LastException.Message)
	End Try
#else if B4J
	Try
		Dim jl As JavaObject = Target
		jl.RunMethod("setUnderline", Array(On))
	Catch
		Log("MUNative.SetUnderline: " & LastException.Message)
	End Try
#end if
End Sub

'Tabular figures so digits keep the same width (KPI values, counters).
Public Sub SetTabularFigures (Target As B4XView)
#if B4A
	Try
		Dim jl As JavaObject = Target
		jl.RunMethod("setFontFeatureSettings", Array("tnum"))
	Catch
		Log("MUNative.SetTabularFigures: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Width in pixels of the text currently set on a label.
Public Sub MeasureText (Target As B4XView) As Int
#if B4A
	Try
		Dim jl As JavaObject = Target
		Dim paint As JavaObject = jl.RunMethod("getPaint", Null)
		Dim w As Float = paint.RunMethod("measureText", Array(Target.Text))
		Return Ceil(w)
	Catch
		Log("MUNative.MeasureText: " & LastException.Message)
		Return 80dip
	End Try
#else if B4J
	Try
		Dim jl As JavaObject = Target
		Dim t As JavaObject = TextNode(jl, Target.Text)
		Dim bounds As JavaObject = t.RunMethod("getLayoutBounds", Null)
		Dim w As Double = bounds.RunMethod("getWidth", Null)
		Return Ceil(w) + 1
	Catch
		Log("MUNative.MeasureText: " & LastException.Message)
		Return 80dip
	End Try
#end if
End Sub

Public Sub SetPadding (Target As B4XView, Left As Int, Top As Int, Right As Int, Bottom As Int)
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("setPadding", Array(Left, Top, Right, Bottom))
	Catch
		Log("MUNative.SetPadding: " & LastException.Message)
	End Try
#else if B4J
	Try
		Dim jv As JavaObject = Target
		Dim t As Double = Top
		Dim r As Double = Right
		Dim b As Double = Bottom
		Dim l As Double = Left
		Dim insets As JavaObject
		insets.InitializeNewInstance("javafx.geometry.Insets", Array(t, r, b, l))
		jv.RunMethod("setPadding", Array(insets))
	Catch
		Log("MUNative.SetPadding: " & LastException.Message)
	End Try
#end if
End Sub

'Height in pixels that the text of a label needs when it wraps to WidthPx.
Public Sub MeasureHeight (Target As B4XView, WidthPx As Int) As Int
#if B4A
	Try
		Dim jl As JavaObject = Target
		Dim spec As JavaObject
		spec.InitializeStatic("android.view.View$MeasureSpec")
		Dim widthSpec As Int = spec.RunMethod("makeMeasureSpec", Array(WidthPx, 0x40000000))
		Dim heightSpec As Int = spec.RunMethod("makeMeasureSpec", Array(0, 0))
		jl.RunMethod("measure", Array(widthSpec, heightSpec))
		Dim measured As Int = jl.RunMethod("getMeasuredHeight", Null)
		Return measured
	Catch
		Log("MUNative.MeasureHeight: " & LastException.Message)
		Return 40dip
	End Try
#else if B4J
	Try
		Dim jl As JavaObject = Target
		Dim t As JavaObject = TextNode(jl, Target.Text)
		Dim wrap As Double = Max(1, WidthPx)
		t.RunMethod("setWrappingWidth", Array(wrap))
		Dim bounds As JavaObject = t.RunMethod("getLayoutBounds", Null)
		Dim h As Double = bounds.RunMethod("getHeight", Null)
		Return Ceil(h)
	Catch
		Log("MUNative.MeasureHeight: " & LastException.Message)
		Return 40dip
	End Try
#end if
End Sub

'Makes the view consume touches, so they do not reach the view behind it.
Public Sub SetClickable (Target As B4XView, Value As Boolean)
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("setClickable", Array(Value))
	Catch
		Log("MUNative.SetClickable: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Title that TalkBack announces when a window-like pane (dialog) appears. Android 9 and later.
Public Sub SetPaneTitle (Target As B4XView, Title As String)
#if B4A
	Try
		Dim version As JavaObject
		version.InitializeStatic("android.os.Build$VERSION")
		Dim sdk As Int = version.GetField("SDK_INT")
		If sdk < 28 Then Return
		Dim jv As JavaObject = Target
		jv.RunMethod("setAccessibilityPaneTitle", Array(Title))
	Catch
		Log("MUNative.SetPaneTitle: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Makes TalkBack read Text now (a toast that just appeared).
Public Sub Announce (Target As B4XView, Text As String)
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("announceForAccessibility", Array(Text))
	Catch
		Log("MUNative.Announce: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Lets the children of Target draw outside its bounds (used by the focus ring of MUInput).
Public Sub SetClipChildren (Target As B4XView, Clip As Boolean)
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("setClipChildren", Array(Clip))
	Catch
		Log("MUNative.SetClipChildren: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Hides the view from screen readers (decorations such as skeletons).
Public Sub SetDecorative (Target As B4XView)
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("setImportantForAccessibility", Array(2))
	Catch
		Log("MUNative.SetDecorative: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'True when the user turned off system animations.
Public Sub IsReducedMotion As Boolean
#if B4A
	Try
		Dim ctxt As JavaObject
		ctxt.InitializeContext
		Dim resolver As JavaObject = ctxt.RunMethod("getContentResolver", Null)
		Dim settings As JavaObject
		settings.InitializeStatic("android.provider.Settings$Global")
		Dim def As Float = 1
		Dim scale As Float = settings.RunMethod("getFloat", Array(resolver, "animator_duration_scale", def))
		Return scale = 0
	Catch
		Log("MUNative.IsReducedMotion: " & LastException.Message)
		Return False
	End Try
#else if B4J
	Return False
#end if
End Sub

'Animation duration that respects the system setting: 0 when animations are off.
Public Sub Duration (Ms As Int) As Int
	If IsReducedMotion Then Return 0
	Return Ms
End Sub

'Indeterminate circular indicator tinted with Tint. Check IsInitialized on the result.
Public Sub CreateSpinner (Tint As Int) As B4XView
	Dim result As B4XView
#if B4A
	Try
		Dim ctxt As JavaObject
		ctxt.InitializeContext
		Dim pb As JavaObject
		pb.InitializeNewInstance("android.widget.ProgressBar", Array(ctxt))
		pb.RunMethod("setIndeterminate", Array(True))
		pb.RunMethod("setIndeterminateTintList", Array(StateList(Tint)))
		Dim v As View = pb
		result = v
	Catch
		Log("MUNative.CreateSpinner: " & LastException.Message)
	End Try
#else if B4J
	Try
		Dim pi As JavaObject
		pi.InitializeNewInstance("javafx.scene.control.ProgressIndicator", Null)
		pi.RunMethod("setStyle", Array("-fx-progress-color: " & HexColor(Tint) & ";"))
		Dim n As Node = pi
		result = n
	Catch
		Log("MUNative.CreateSpinner: " & LastException.Message)
	End Try
#end if
	Return result
End Sub

Public Sub SetSpinnerColor (Target As B4XView, Tint As Int)
#if B4A
	Try
		Dim pb As JavaObject = Target
		pb.RunMethod("setIndeterminateTintList", Array(StateList(Tint)))
	Catch
		Log("MUNative.SetSpinnerColor: " & LastException.Message)
	End Try
#else if B4J
	Try
		Dim pi As JavaObject = Target
		pi.RunMethod("setStyle", Array("-fx-progress-color: " & HexColor(Tint) & ";"))
	Catch
		Log("MUNative.SetSpinnerColor: " & LastException.Message)
	End Try
#end if
End Sub

'Line spacing as a multiple of the font height (1 is the Android default).
Public Sub SetLineSpacing (Target As B4XView, Multiplier As Float)
#if B4A
	Try
		Dim jv As JavaObject = Target
		Dim extra As Float = 0
		Dim factor As Float = Multiplier
		jv.RunMethod("setLineSpacing", Array(extra, factor))
	Catch
		Log("MUNative.SetLineSpacing: " & LastException.Message)
	End Try
#else if B4J
	Try
		Dim jl As JavaObject = Target
		Dim font As JavaObject = jl.RunMethod("getFont", Null)
		Dim size As Double = font.RunMethod("getSize", Null)
		Dim extra As Double = (Multiplier - 1) * size
		jl.RunMethod("setLineSpacing", Array(extra))
	Catch
		Log("MUNative.SetLineSpacing: " & LastException.Message)
	End Try
#end if
End Sub

'Limits a label to MaxLines lines and ends the last one with an ellipsis. 0 means no limit.
Public Sub SetMaxLines (Target As B4XView, MaxLines As Int)
#if B4A
	Try
		Dim jv As JavaObject = Target
		Dim lines As Int = MaxLines
		If lines <= 0 Then lines = 0x7FFFFFFF
		jv.RunMethod("setMaxLines", Array(lines))
		If MaxLines > 0 Then
			Dim trunc As JavaObject
			trunc.InitializeStatic("android.text.TextUtils$TruncateAt")
			jv.RunMethod("setEllipsize", Array(trunc.GetField("END")))
		End If
	Catch
		Log("MUNative.SetMaxLines: " & LastException.Message)
	End Try
#else if B4J
	If MaxLines = 1 Then SetSingleLineEllipsis(Target)
#end if
End Sub

'Marks a label as a heading so TalkBack users can jump between headings (Android 9 and newer).
Public Sub SetHeading (Target As B4XView, Value As Boolean)
#if B4A
	Try
		Dim version As JavaObject
		version.InitializeStatic("android.os.Build$VERSION")
		Dim sdk As Int = version.GetField("SDK_INT")
		If sdk < 28 Then Return
		Dim jv As JavaObject = Target
		jv.RunMethod("setAccessibilityHeading", Array(Value))
	Catch
		Log("MUNative.SetHeading: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Clips the children of Target to its rounded background (a round avatar photo).
Public Sub SetClipToOutline (Target As B4XView)
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("setClipToOutline", Array(True))
	Catch
		Log("MUNative.SetClipToOutline: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Makes an image view fill its bounds, cropping the picture instead of stretching it.
Public Sub SetCenterCrop (Target As B4XView)
#if B4A
	Try
		Dim scale As JavaObject
		scale.InitializeStatic("android.widget.ImageView$ScaleType")
		Dim jv As JavaObject = Target
		jv.RunMethod("setScaleType", Array(scale.GetField("CENTER_CROP")))
	Catch
		Log("MUNative.SetCenterCrop: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Turns a native SeekBar into an invisible input layer: no track, no thumb drawing, no padding and no
'background. The thumb keeps a ThumbPx square so its travel matches the drawn thumb of MUSlider, and
'the bar keeps what Android gives for free: dragging, keys and the TalkBack slider gestures.
Public Sub PrepareSeekBar (Target As B4XView, ThumbPx As Int)
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("setBackground", Array(Null))
		jv.RunMethod("setPadding", Array(0, 0, 0, 0))
		Dim clear As JavaObject
		clear.InitializeNewInstance("android.graphics.drawable.ColorDrawable", Array(0))
		jv.RunMethod("setProgressDrawable", Array(clear))
		Dim thumb As JavaObject
		thumb.InitializeNewInstance("android.graphics.drawable.GradientDrawable", Null)
		thumb.RunMethod("setSize", Array(ThumbPx, ThumbPx))
		thumb.RunMethod("setColor", Array(0))
		jv.RunMethod("setThumb", Array(thumb))
		jv.RunMethod("setThumbOffset", Array(0))
		jv.RunMethod("setSplitTrack", Array(False))
	Catch
		Log("MUNative.PrepareSeekBar: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Marks the view as selected (a tab, a navigation item). TalkBack says "selected" and uiautomator shows it.
Public Sub SetSelected (Target As B4XView, Value As Boolean)
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("setSelected", Array(Value))
	Catch
		Log("MUNative.SetSelected: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Position of the view on the screen in pixels: Array(x, y). It includes any scrolling of the parents.
Public Sub LocationOnScreen (Target As B4XView) As Int()
	Dim loc(2) As Int
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("getLocationOnScreen", Array(loc))
	Catch
		Log("MUNative.LocationOnScreen: " & LastException.Message)
	End Try
#else if B4J
	Try
		Dim jv As JavaObject = Target
		Dim zero As Double = 0
		Dim p As JavaObject = jv.RunMethod("localToScreen", Array(zero, zero))
		If p.IsInitialized Then
			Dim x As Double = p.RunMethod("getX", Null)
			Dim y As Double = p.RunMethod("getY", Null)
			loc(0) = x
			loc(1) = y
		End If
	Catch
		Log("MUNative.LocationOnScreen: " & LastException.Message)
	End Try
#end if
	Return loc
End Sub

'Hides or shows the text cursor of an EditText (the code field of MUOtp draws its own).
Public Sub SetCursorVisible (Target As B4XView, Value As Boolean)
#if B4A
	Try
		Dim jv As JavaObject = Target
		jv.RunMethod("setCursorVisible", Array(Value))
	Catch
		Log("MUNative.SetCursorVisible: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'True when Target is a component (an object) that has the sub. A view tag can hold a number or a text
'(the tabs keep their index there), and asking SubExists about those crashes, so they answer False.
Public Sub HasSub (Target As Object, SubName As String, ParamCount As Int) As Boolean
	If Target = Null Then Return False
	If GetType(Target).StartsWith("java.lang.") Then Return False
	Return xui.SubExists(Target, SubName, ParamCount)
End Sub

'Hides the keyboard. AnyView is any view of the window.
Public Sub HideKeyboard (AnyView As B4XView)
#if B4A
	Try
		Dim ctx As JavaObject
		ctx.InitializeContext
		Dim imm As JavaObject = ctx.RunMethod("getSystemService", Array("input_method"))
		Dim view As JavaObject = AnyView
		imm.RunMethod("hideSoftInputFromWindow", Array(view.RunMethod("getWindowToken", Null), 0))
	Catch
		Log("MUNative.HideKeyboard: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Gives the focus to a view that is not a text field. When the text field that had the focus goes away, Android
'hands the focus to the first text field it finds (a search box far from the sheet that just closed).
Public Sub TakeFocus (Target As B4XView)
#if B4A
	Try
		Dim jo As JavaObject = Target
		jo.RunMethod("setFocusable", Array(True))
		jo.RunMethod("setFocusableInTouchMode", Array(True))
		jo.RunMethod("requestFocus", Null)
	Catch
		Log("MUNative.TakeFocus: " & LastException.Message)
	End Try
#else if B4J
	Try
		Dim jo As JavaObject = Target
		jo.RunMethod("requestFocus", Null)
	Catch
		Log("MUNative.TakeFocus: " & LastException.Message)
	End Try
#end if
End Sub

'A scroll view is focusable by default, so on a screen in keyboard mode (a connected keyboard, a D-pad) it can
'take the focus. The table turns that off for the scroll views that are inside it.
Public Sub SetFocusable (Target As B4XView, Value As Boolean)
#if B4A
	Try
		Dim jo As JavaObject = Target
		jo.RunMethod("setFocusable", Array(Value))
	Catch
		Log("MUNative.SetFocusable: " & LastException.Message)
	End Try
#else if B4J
	Try
		Dim jo As JavaObject = Target
		jo.RunMethod("setFocusTraversable", Array(Value))
	Catch
		Log("MUNative.SetFocusable: " & LastException.Message)
	End Try
#end if
End Sub

'How a view group hands out the keyboard focus: 131072 to itself before its children (the default of a panel),
'262144 after them and 393216 never.
Public Sub SetDescendantFocus (Target As B4XView, Mode As Int)
#if B4A
	Try
		Dim jo As JavaObject = Target
		jo.RunMethod("setDescendantFocusability", Array(Mode))
	Catch
		Log("MUNative.SetDescendantFocus: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'A scroll view inside another scroll view (a table inside a page that scrolls): the page takes every vertical drag
'and the inner one never moves. With nested scrolling on, the inner one tells the page that it is scrolling and the
'page lets it. A drag that starts outside the inner one still scrolls the page.
Public Sub SetNestedScrolling (Target As B4XView, Value As Boolean)
#if B4A
	Try
		Dim jo As JavaObject = Target
		jo.RunMethod("setNestedScrollingEnabled", Array(Value))
	Catch
		Log("MUNative.SetNestedScrolling: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'True when part of the view is visible on the screen (not scrolled out of the page, not hidden).
Public Sub IsOnScreen (Target As B4XView) As Boolean
#if B4A
	Try
		Dim jo As JavaObject = Target
		Dim rect As JavaObject
		rect.InitializeNewInstance("android.graphics.Rect", Null)
		Dim shown As Boolean = jo.RunMethod("isShown", Null)
		If shown = False Then Return False
		Dim visible As Boolean = jo.RunMethod("getGlobalVisibleRect", Array(rect))
		Return visible
	Catch
		Log("MUNative.IsOnScreen: " & LastException.Message)
		Return True
	End Try
#else if B4J
	Try
		Dim jo As JavaObject = Target
		Dim shown As Boolean = jo.RunMethod("isVisible", Null)
		If shown = False Then Return False
		Dim scene As JavaObject = jo.RunMethod("getScene", Null)
		Return scene.IsInitialized
	Catch
		Log("MUNative.IsOnScreen: " & LastException.Message)
		Return True
	End Try
#end if
End Sub

'Asks the parents (the page scroll view) not to take over the touch gesture that is in progress. A chart calls it
'when the finger moves sideways to read values, so the page does not scroll at the same time.
Public Sub SetDisallowIntercept (Target As B4XView, Value As Boolean)
#if B4A
	Try
		Dim jo As JavaObject = Target
		Dim parent As JavaObject = jo.RunMethod("getParent", Null)
		If parent.IsInitialized Then parent.RunMethod("requestDisallowInterceptTouchEvent", Array(Value))
	Catch
		Log("MUNative.SetDisallowIntercept: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'Puts Text on the clipboard of the device. Returns False when the system refused (never raises).
Public Sub CopyToClipboard (Text As String) As Boolean
#if B4A
	Try
		Dim baStatic As JavaObject
		baStatic.InitializeStatic("anywheresoftware.b4a.BA")
		Dim ctx As JavaObject = baStatic.GetField("applicationContext")
		Dim manager As JavaObject = ctx.RunMethod("getSystemService", Array("clipboard"))
		Dim clipData As JavaObject
		clipData.InitializeStatic("android.content.ClipData")
		Dim clip As Object = clipData.RunMethod("newPlainText", Array("text", Text))
		manager.RunMethod("setPrimaryClip", Array(clip))
		Return True
	Catch
		Log("MUNative.CopyToClipboard: " & LastException.Message)
		Return False
	End Try
#else if B4J
	Try
		Dim content As JavaObject
		content.InitializeNewInstance("javafx.scene.input.ClipboardContent", Null)
		content.RunMethod("putString", Array(Text))
		Dim board As JavaObject
		board.InitializeStatic("javafx.scene.input.Clipboard")
		board = board.RunMethod("getSystemClipboard", Null)
		board.RunMethod("setContent", Array(content))
		Return True
	Catch
		Log("MUNative.CopyToClipboard: " & LastException.Message)
		Return False
	End Try
#end if
End Sub

'Makes an ImageView stretch its bitmap to fill the whole view (FIT_XY), for gradients drawn at a small size.
Public Sub SetStretch (Target As B4XView)
#if B4A
	Try
		Dim jo As JavaObject = Target
		Dim types As JavaObject
		types.InitializeStatic("android.widget.ImageView$ScaleType")
		jo.RunMethod("setScaleType", Array(types.GetField("FIT_XY")))
	Catch
		Log("MUNative.SetStretch: " & LastException.Message)
	End Try
#else if B4J
	'Not needed on B4J.
#end if
End Sub

'True when a mouse click was made with the secondary (right) button. Always False on B4A, where there is no such button.
Public Sub IsSecondaryClick (EventData As Object) As Boolean
#if B4J
	Try
		Dim e As JavaObject = EventData
		Dim button As String = e.RunMethod("getButton", Null)
		Return button = "SECONDARY"
	Catch
		Return False
	End Try
#else
	Return False
#end if
End Sub
