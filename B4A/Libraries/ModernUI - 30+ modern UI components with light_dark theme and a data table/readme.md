###  ModernUI - 30+ modern UI components with light/dark theme and a data table by Brian Michael
### 12/01/2026
[B4X Forum - B4A - Libraries](https://www.b4x.com/android/forum/threads/172683/)

[SIZE=6]**ModernUI 0.7 - modern, accessible UI components for B4A**[/SIZE]  
*Light and dark mode, a brand color in one line, layouts without pixel math. Pure B4X: one b4xlib, no Java, no jar.*  
  
![](https://www.b4x.com/android/forum/attachments/175138)  
![](https://www.b4x.com/android/forum/attachments/175139)  
  
**ModernUI** is a set of 30+ UI components for B4A that look clean, neutral, rounded, with a border instead of shadows. It is written in B4X only, so you install a single [FONT=Courier New]ModernUI.b4xlib[/FONT] and that is all. It was made with accessibility and testing in mind, and it ends with a data table that has search, filters, sorting, selection, paging and inline editing.  
  
[SIZE=5]**What you get**[/SIZE]  

- **Theme**: light, dark or follow the system. Twelve presets (blue, indigo, violet, pink, rose, red, orange, yellow, green, emerald, teal, cyan) or any color of your own: it is adjusted until text, links and the focus ring meet WCAG contrast (4.5:1 and 3:1). Five corner radii.
- **Layout without pixel math**: [FONT=Courier New]MUStack[/FONT] puts controls one after another (row or column, gap, padding, equal sizes, fit to content).
- **Forms**: button (6 variants, 3 sizes, icon, loading), input, text area, field (label + control + help text that turns into an error), checkbox, radio groups, switch, slider, one-time code, select, calendar and date picker.
- **Display**: badge, card, avatar, typography (h1..code), separator, alert, progress, skeleton, 63 original outline icons.
- **Navigation and overlays**: tabs (segmented or underline), accordion, list item, app bar, bottom navigation with badges, menu, popover, bottom sheet, dialog (returns its answer with [FONT=Courier New]Wait For[/FONT]) and toast.
- **Data table** ([FONT=Courier New]MUTable[/FONT]): search, one filter per column, sorting from the headers, row selection, paging, inline editing, totals, row actions, grouping, CSV, loading and empty states. A table on a wide screen, a list of cards on a narrow one.
- **Accessibility**: every control has a name for TalkBack, a touch area of at least 48 dip, the state is part of the name (on/off, expanded/collapsed, selected), and the contrast is checked by a script for every preset in both modes.

  
[SPOILER="Every component, dark mode"]  
**Theme**  
  
![](https://www.b4x.com/android/forum/attachments/175142)![](https://www.b4x.com/android/forum/attachments/175143)![](https://www.b4x.com/android/forum/attachments/175144)![](https://www.b4x.com/android/forum/attachments/175145)![](https://www.b4x.com/android/forum/attachments/175146)![](https://www.b4x.com/android/forum/attachments/175147)![](https://www.b4x.com/android/forum/attachments/175148)![](https://www.b4x.com/android/forum/attachments/175149)![](https://www.b4x.com/android/forum/attachments/175150)![](https://www.b4x.com/android/forum/attachments/175151)![](https://www.b4x.com/android/forum/attachments/175152)![](https://www.b4x.com/android/forum/attachments/175153)![](https://www.b4x.com/android/forum/attachments/175154)![](https://www.b4x.com/android/forum/attachments/175155)![](https://www.b4x.com/android/forum/attachments/175156)![](https://www.b4x.com/android/forum/attachments/175157)  
  
There's more components but B4X Froum limit the ammount of screenshots.  
[/SPOILER]  
  
[SIZE=5]**Quick start**[/SIZE]  

```B4X
Sub Globals  
    Private page As MUStack  
    Private nameInput As MUInput  
    Private toast As MUToast  
End Sub  
  
Sub Activity_Create (FirstTime As Boolean)  
    If FirstTime Then MUTheme.Initialize(False)        'once per process, see "Tips" below  
    Activity.Color = MUTheme.GetColor(MUTheme.BACKGROUND)  
  
    page.Initialize(Me, "")  
    page.AddToParent(Activity, 0, 0, 100%x, 100%y)  
    page.Padding = 16dip  
    page.Gap = 12dip  
  
    nameInput.Initialize(Me, "name")  
    nameInput.Hint = "Your name"  
    nameInput.AddToParent(page.mBase, 0, 0, 100dip, 48dip)   'any size: the stack fixes it  
    page.Add(nameInput.mBase)  
  
    Dim hello As MUButton  
    hello.Initialize(Me, "hello")  
    hello.Text = "Say hello"  
    hello.AddToParent(page.mBase, 0, 0, 100dip, 48dip)  
    page.Add(hello.mBase)  
  
    toast.Initialize(Me, "toast")  
End Sub  
  
Sub hello_Click  
    toast.Show(Activity, "Hello, " & nameInput.Text & "!", "success")  
End Sub
```

  
  
[SIZE=5]**Theme**[/SIZE]  

```B4X
MUTheme.SetMode("system")          'or "light" / "dark". Call MUTheme.SyncWithSystem(Activity) in Activity_Resume  
MUTheme.UsePreset("blue")          'blue, indigo, violet, pink, rose, red, orange, yellow, green, emerald, teal, cyan  
MUTheme.SetAccent(0xFF0F766E)      'or any color: it is darkened (light mode) or lightened (dark mode) just enough  
MUTheme.SetRadius("lg")            'none, sm, md (default), lg, xl  
MUTheme.Refresh(Activity)          'applies the change to every ModernUI view that is already on screen
```

  
  
[SIZE=5]**Layout without pixel math**[/SIZE]  
[FONT=Courier New]MUStack[/FONT] places its children one after another. [FONT=Courier New]Direction[/FONT] is [FONT=Courier New]vertical[/FONT] or [FONT=Courier New]horizontal[/FONT], [FONT=Courier New]Gap[/FONT] and [FONT=Courier New]Padding[/FONT] are in pixels (use [FONT=Courier New]dip[/FONT]), [FONT=Courier New]Equal[/FONT] gives every child the same share, [FONT=Courier New]FitSize[/FONT] makes the stack as big as its content.  

```B4X
Dim row As MUStack  
row.Initialize(Me, "")  
row.AddToParent(page.mBase, 0, 0, page.mBase.Width - 2 * page.Padding, 48dip)  
row.Direction = "horizontal"  
row.Equal = True                   'two buttons, half and half  
row.FitSize = False  
page.Add2(row.mBase, 48dip)        'Add2 gives an explicit main size, Add keeps the current one
```

  
  
[SIZE=5]**A dialog that returns its answer**[/SIZE]  

```B4X
Dim dialog As MUDialog  
dialog.Initialize(Me, "dialog")  
  
Sub DeleteClicked  
    Wait For (dialog.Show(Activity, "Delete project?", "This cannot be undone.", "Delete", "Cancel", True)) Complete (Confirmed As Boolean)  
    If Confirmed Then  
        toast.Show2(Activity, "Deleted", "The project was removed.", "destructive", 3000)  
    End If  
End Sub  
  
Sub Activity_KeyPress (KeyCode As Int) As Boolean  
    If KeyCode = KeyCodes.KEYCODE_BACK Then Return dialog.HandleBack    'back closes the dialog first  
    Return False  
End Sub
```

  
  
[SIZE=5]**The data table**[/SIZE]  
[FONT=Courier New]MUTable[/FONT] uses the data engine of my ModernTable library (records, validation, filter rules, stable multi-column sort) and draws everything with ModernUI components, so the theme, the dark mode and the brand color apply by themselves. Give it a height: the rows scroll inside it. A drag that starts on the table scrolls the table; a drag that starts outside scrolls the page.  
  

```B4X
Table.Initialize(Me, "table")  
Table.AddToParent(page.mBase, 0, 0, 100%x - 32dip, 520dip)  
Table.AddTextColumn("name", "Project", 190dip)  
Table.AddPersonColumn("owner", "Owner", 190dip)  
Table.AddStatusColumn("status", "Status", 150dip)  
Table.AddCurrencyColumn("budget", "Budget", "$", 130dip)  
Table.SetTone("status", "Blocked", "destructive")  
Table.SetEditable("budget", True, True)        'tap a value to edit it  
Table.ShowTotal("budget", True)  
Table.SelectionMode = "multiple"  
Table.AddAction("open", "Open", "external-link", False)  
Table.SetRows(Rows, "id")                      'a List of Maps and the name of the unique key  
  
Private Sub Table_CellEdited (Change As Map)  
    Log(Change.Get("key") & " " & Change.Get("column") & " " & Change.Get("value"))  
End Sub
```

  
Events: [FONT=Courier New]RowClick[/FONT], [FONT=Courier New]SelectionChanged[/FONT], [FONT=Courier New]ActionClick[/FONT], [FONT=Courier New]CellEdited[/FONT], [FONT=Courier New]DataChanged[/FONT], [FONT=Courier New]ExportRequested[/FONT]. Editing and the filters open as a card at the top of the screen because a B4A activity does not move for the keyboard, so a bottom sheet would be hidden behind it.  
  
[SIZE=5]**Accessibility**[/SIZE]  

- Every pressable control has a touch area of at least 48 dip and a content description (the visible text unless you set [FONT=Courier New]ContentDescription[/FONT]).
- Switches, checkboxes and radios append their state ([FONT=Courier New]MUTheme.SetStateText[/FONT] changes the words, for example for another language). A table row is one TalkBack item that reads all its values and says when it is selected.
- Text and controls meet WCAG contrast in light and dark, for every preset (a script checks 72 pairs).
- Skeletons are hidden from screen readers. Dialogs announce their title. Animations respect the system "remove animations" setting.

  
[SIZE=5]**Tips**[/SIZE]  

- Call [FONT=Courier New]MUTheme.Initialize[/FONT] (or [FONT=Courier New]SetMode[/FONT]) **once per process**: [FONT=Courier New]If FirstTime Then …[/FONT]. The activity is recreated on rotation and when the system dark mode changes, and [FONT=Courier New]Initialize[/FONT] resets the mode.
- After changing the theme while views are on screen, call [FONT=Courier New]MUTheme.Refresh(Activity)[/FONT].
- Give controls a height of 48 dip: the drawn body is 36 dip and centered, the rest is the touch area.
- [FONT=Courier New]MUProgress[/FONT] (indeterminate) and [FONT=Courier New]MUSkeleton[/FONT] animate in a loop: call [FONT=Courier New]Dispose[/FONT] on them in [FONT=Courier New]Activity\_Pause (UserClosed)[/FONT].
- An unknown value ([FONT=Courier New]Variant[/FONT], [FONT=Courier New]Size[/FONT], [FONT=Courier New]Tone[/FONT]…) falls back to the default and prints a warning to the log.
- A [FONT=Courier New]Map[/FONT] or a [FONT=Courier New]List[/FONT] must reach [FONT=Courier New]CallSub[/FONT] as a typed variable, not through an [FONT=Courier New]Object[/FONT] parameter (B4A hands over the raw Java object): the components raise their events that way.

  
[SIZE=5]**How it was tested, and what was not**[/SIZE]  

- Tested on an Android 14 emulator (Pixel 3a image): **148 runtime checks** driven through adb and uiautomator (accessibility tree, clicks, ripple, light/dark, dialogs, toasts, forms, lists, sheets, menus, calendar and the data table, including typing with the keyboard and scrolling), plus a logic self-test that runs inside the app (**195 checks**) and a script that checks the contrast of 72 color pairs.
- **Not tested yet**: a physical device, the Designer (CustomView), TalkBack by hand, R8 in release, rotation, large font sizes, right-to-left, other device languages and the speed of a page of 100 table rows. If you try it on a real phone, tell me what you see.
- Not built on purpose: tooltip and hover card (there is no hover on touch), breadcrumb, carousel, command palette and side bar.

  
[SIZE=5]**Download**[/SIZE]  
Attached to this post:  

- [FONT=Courier New]ModernUI.b4xlib[/FONT] - the library
- [FONT=Courier New]ModernUI.b4xtemplate[/FONT] - a project template
- [FONT=Courier New]ModernUIDemo.apk[/FONT] - the demo (debug signed), every component, light and dark
- [FONT=Courier New]AllViews.b4a[/FONT] and [FONT=Courier New]AllViewsActivity.bas[/FONT] - one file that renders every component: open the .b4a as a project, or add the .bas to yours as an Activity module and start it from Main ([FONT=Courier New]StartActivity(AllViewsActivity)[/FONT])

  
[SPOILER="Documentation"]  
**ModernUI  
Comment:** Modern, accessible UI for B4A: buttons, inputs, forms, sliders, avatars, typography, dialogs, toasts, tabs, lists, sheets, menus, a calendar and a data table, in light and dark mode, with a brand color in one line and layouts without pixel math. Pure B4X (one b4xlib, no Java).  
**Author:** ModernUI  
**Version:** 0.7  

- **MUTheme**
Methods:

- **Blend** (Fg As Int, Bg As Int, Amount As Float) **As Int**
*Opaque color of Fg drawn over Bg with the given amount (0 to 1).*- **CardRadius As Int**
*Corner radius in pixels for cards.*- **Contrast** (Color1 As Int, Color2 As Int) **As Double**
*WCAG contrast ratio between two colors, from 1 to 21. Text needs 4.5, controls and icons 3.*- **ControlRadius As Int**
*Corner radius in pixels for buttons and inputs.*- **Font** (SizeSp As Float, Weight As Int) **As B4XFont**
*Font for the theme: weight 400 regular, 500 medium, 600 or more semibold.*- **GetCollapsedText As String**
- **GetColor** (Role As Int) **As Int**
*Color of a role in the current mode. A color set with SetColor wins in both modes.*- **GetExpandedText As String**
- **GetLoadingText As String**
- **GetMode As String**
- **GetOffText As String**
- **GetOnText As String**
- **GetPresets As List**
*Names accepted by UsePreset.*- **GetRadiusName As String**
- **GetRequiredText As String**
*Word a screen reader adds to the name of a required field. Default: required.*- **Initialize** (Dark As Boolean)
*Starts the theme. Calling it is optional: without it the light theme is used.*- **IsDark As Boolean**
- **IsSystemDark As Boolean**
*True when the system is in night mode. The app decides whether to follow it.*- **Luminance** (Value As Int) **As Double**
*WCAG relative luminance of a color (alpha ignored).*- **Refresh** (Root As B4XView)
*Applies the current theme to every ModernUI component under Root (an Activity or any panel).*- **ResetAccent**
*Restores the neutral black and white brand color.*- **ResetColors**
- **SetAccent** (Seed As Int)
*Uses any color as the brand color. The color is darkened in light mode and lightened in dark mode just enough to keep text and controls readable (WCAG 4.5:1), so any seed is safe. It drives PRIMARY, PRIMARY\_FOREGROUND and RING.*- **SetColor** (Role As Int, Value As Int)
- **SetDark** (Value As Boolean)
- **SetExpandedText** (ExpandedWord As String, CollapsedWord As String)
*Words a screen reader adds to the title of an accordion section or a select. Defaults: expanded and collapsed.*- **SetLoadingText** (Value As String)
*Text TalkBack adds while a component is loading. Default: Loading.*- **SetMode** (Mode As String)
*Mode: "light", "dark" or "system". With "system" call SyncWithSystem from Activity\_Resume.*- **SetRadius** (Name As String)
*Corner radius scale: "none", "sm", "md" (default), "lg" or "xl". Badges and switches stay pills.*- **SetRequiredText** (Value As String)
- **SetStateText** (OnText As String, OffText As String)
*Words TalkBack appends to a switch description. Defaults: On and Off.*- **SyncWithSystem** (Root As B4XView) **As Boolean**
*In "system" mode: reads the system setting and, if it changed, refreshes Root. Returns True when it changed. Call it from Activity\_Resume.*- **Tint** (Tone As Int, SurfaceRole As Int) **As Int**
*Tint of a state tone over a surface role: 10% in light mode, 15% in dark mode.*- **TintBorder** (Tone As Int, SurfaceRole As Int) **As Int**
*Border of a state tint: 15% in light mode, 25% in dark mode.*- **UsePreset** (Name As String) **As Boolean**
*Sets the brand color from a preset name. "neutral" restores the default black and white.*- **WithAlpha** (Value As Int, Alpha As Float) **As Int**
*Same color with its alpha multiplied by Alpha (0 to 1).*
- **MUAccordion**
Events:

- **ExpandedChanged** (Index As Int, Expanded As Boolean)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddItem** (Title As String, ContentHeight As Int) **As B4XView**
*Adds a section and returns the panel that holds its content (ContentHeight tall, as wide as the accordion). Add your views to that panel. The section starts closed.*- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **IsExpanded** (Index As Int) **As Boolean**
- **Relayout As Int**
*Recomputes the height of the accordion, resizes it and tells the parent MUStack. Returns the height. It runs by itself when a section opens or closes.*- **SetExpanded** (Index As Int, Value As Boolean)
*Opens or closes a section by code (no ExpandedChanged). Without AllowMultiple, opening one closes the others.*
Properties:- **AllowMultiple As Boolean**
*Allow multiple open. Default: False.*- **Count As Int** *[read only]*

- **MUAlert**
Fields:

- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **AddToParentAuto** (Parent As B4XView, Left As Int, Top As Int, Width As Int) **As Int**
*Creates the alert with the height its text needs and returns that height.*- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **PreferredHeight** (Width As Int) **As Int**
*Height in pixels that fits the title and the description for the given width.*
Properties:- **Description As String**
*Default: Something needs your attention..*- **Title As String**
*Default: Heads up.*- **Tone As String**
*Values: neutral, info, success, warning, destructive. Default: neutral.*
- **MUAppBar**
Events:

- **ActionClick** (Index As Int)
- **LeadingClick**
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddAction** (IconName As String, Description As String) **As Int**
*Adds an icon button after the title (up to three fit well) and returns its index. Description is what TalkBack reads: an icon button has no visible text.*- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
Properties:- **CenterTitle As Boolean**
*Center the title. Default: False.*- **Divider As Boolean**
*Default: True.*- **LeadingDescription As String**
*What TalkBack reads for the leading button ("Open menu", "Back"). Default: Navigation.*- **LeadingIcon As String**
*An icon name for the button before the title (menu, arrow-left). Empty for none.*- **Title As String**
*Default: Title.*
- **MUAvatar**
Fields:

- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **SetImage** (Picture As B4XBitmap)
*Shows a photo cropped to the circle. Pass Null to go back to the initials.*
Properties:- **ContentDescription As String**
*What a screen reader says (the name by default).*- **Name As String**
- **Ring As Boolean**
*Default: False.*- **Text As String**
*Text (overrides the initials).*
- **MUBadge**
Fields:

- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
*Creates the badge by code. PreferredWidth gives the width that fits the text.*- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **PreferredWidth As Int**
*Width in pixels that fits the current text.*
Properties:- **ContentDescription As String**
- **Surface As String**
*Values: background, card. Default: background.*- **Text As String**
*Default: Badge.*- **Tone As String**
*Values: neutral, primary, success, info, warning, destructive. Default: neutral.*
- **MUBottomNav**
Events:

- **SelectionChanged** (Index As Int)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **SetBadge** (Index As Int, Count As Int)
*Shows a count on an item (0 hides it). TalkBack adds the number to the name.*
Properties:- **Count As Int** *[read only]*
- **Items As String**
*The destinations as "icon:Label" separated by |.*- **SelectedIndex As Int**
*Changing it by code does not raise SelectionChanged.*
- **MUBottomSheet**
Events:

- **Closed**
Fields:- **Tag As Object**
Methods:- **Dismiss**
*Closes the sheet with a slide down. Closed is raised when it is gone.*- **Dispose**
- **HandleBack As Boolean**
*Call it from Activity\_KeyPress: closes the sheet and returns True when the back button was used on it.*- **Initialize** (Callback As Object, EventName As String)
- **IsOpen As Boolean**
- **Show** (Root As B4XView, Title As String, ContentHeight As Int) **As B4XView**
*Opens the sheet over Root and returns the panel for your content (ContentHeight tall).*
Properties:- **Cancelable As Boolean**
*False makes the sheet ignore taps outside, dragging down and the back button. Default True.*
- **MUButton**
Events:

- **Click**
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
*Creates the button by code. Use a height of at least 48dip so the hit area is comfortable.*- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
Properties:- **ContentDescription As String**
*Text read by TalkBack. Empty means the visible text.*- **Enabled As Boolean**
*Default: True.*- **Icon As String**
*Name of an icon of MUIcons shown before the text. Empty for none. With an empty Text it is an icon button.*- **Loading As Boolean**
*Default: False.*- **Size As String**
*Values: sm, default, lg. Default: default.*- **Text As String**
*Default: Button.*- **Variant As String**
*Values: default, secondary, outline, ghost, destructive, link. Default: default.*
- **MUCalendar**
Events:

- **DateChanged** (Ticks As Long)
- **MonthChanged** (Year As Int, Month As Int)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **GetDate As Long**
*The selected date (midnight of that day), or 0 when nothing is selected.*- **Initialize** (Callback As Object, EventName As String)
- **PreferredHeight** (Width As Int) **As Int**
*Height that fits the header, the weekday names and six rows of days.*- **SetButtonTexts** (PreviousText As String, NextText As String)
*The words TalkBack reads for the two month buttons (translate them).*- **SetDate** (Ticks As Long)
*Selects a date and shows its month. 0 clears the selection. It does not raise DateChanged.*- **ShowMonth** (Year As Int, Month As Int)
*Shows a month without changing the selection. Month is 1 to 12.*
Properties:- **Enabled As Boolean**
*Default: True.*- **Max As Long** *[write only]*
The latest date that can be chosen (0 for no limit).- **Min As Long** *[write only]*
The earliest date that can be chosen (0 for no limit).- **Month As Int** *[read only]*
- **WeekStartsOnMonday As Boolean**
*Week starts on Monday. Default: True.*- **Year As Int** *[read only]*

- **MUCard**
Fields:

- **Content As B4XView**
- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **PaddingSize As Int**
*Inner padding in pixels.*
Properties:- **Padding As String**
*Values: default, sm. Default: default.*
- **MUCheckbox**
Events:

- **ValueChanged** (Value As Boolean)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
Properties:- **Checked As Boolean**
*Changing it by code does not raise ValueChanged.*- **ContentDescription As String**
*Read by TalkBack together with the state (On or Off). Empty means the visible text.*- **Enabled As Boolean**
*Default: True.*- **Text As String**
*Default: Checkbox.*
- **MUDatePicker**
Events:

- **DateChanged** (Ticks As Long)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Close**
*Closes the calendar without changing the date.*- **Dispose**
- **HandleBack As Boolean**
*Call it from Activity\_KeyPress: closes the calendar and returns True when the back button was used on it.*- **Initialize** (Callback As Object, EventName As String)
- **IsOpen As Boolean**
- **Open**
*Opens the calendar. The user does it by tapping the field.*- **SetButtonTexts** (PreviousText As String, NextText As String)
*The words TalkBack reads for the two month buttons of the calendar (translate them).*
Properties:- **ContentDescription As String**
*What the field is for ("Birthday"). TalkBack reads it before the chosen date.*- **Date As Long**
*The chosen date in ticks, or 0 when nothing is chosen. Setting it does not raise DateChanged.*- **Enabled As Boolean**
*Default: True.*- **Invalid As Boolean**
*Default: False.*- **Max As Long**
*The latest date that can be chosen (ticks, 0 for no limit).*- **Min As Long**
*The earliest date that can be chosen (ticks, 0 for no limit).*- **Placeholder As String**
*Default: Pick a date.*
- **MUDialog**
Events:

- **Closed** (Confirmed As Boolean)
Fields:- **Tag As Object**
Methods:- **Dismiss**
*Closes the dialog as cancelled.*- **Dispose**
- **HandleBack As Boolean**
*Call it from Activity\_KeyPress: returns True (and closes the dialog) when the back button was used on it.*- **Initialize** (Callback As Object, EventName As String)
- **IsOpen As Boolean**
- **Show** (Root As B4XView, Title As String, Message As String, ConfirmText As String, CancelText As String, Destructive As Boolean) **As ResumableSub**
*Shows the dialog over Root and returns the answer: True when the user confirmed.*
Properties:- **Cancelable As Boolean**
*False makes the dialog ignore taps outside the card and the back button. Default True.*
- **MUField**
Fields:

- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **CreateInput** (Callback As Object, EventName As String) **As MUInput**
*Creates an MUInput (48dip tall) inside the field and returns it. Events use Callback and EventName.*- **CreateTextArea** (Callback As Object, EventName As String, Rows As Int) **As MUTextArea**
*Creates an MUTextArea sized for Rows lines inside the field and returns it.*- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **PreferredHeight** (Width As Int) **As Int**
*Height in pixels for the given width.*- **Relayout As Int**
*Computes the height the field needs for its current width, resizes mBase and tells the parent MUStack. Returns the height. It runs by itself when you change Label, Description or Error.*- **SetControl** (Control As B4XView)
*Registers a view that you already added to mBase (a slider, a select…) as the control of the field.*- **SetControl2** (Control As B4XView, ControlHeight As Int)
Properties:- **Control As B4XView** *[read only]*
The view that the field wraps.- **Description As String**
- **Error As String**
*Shows the message in red instead of the description and marks the control invalid. Empty clears it. TalkBack reads the message when it appears.*- **Label As String**
*Default: Label.*- **Required As Boolean**
*Default: False.*
- **MUIcon**
Fields:

- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
Properties:- **Color As Int**
*An explicit color. 0 goes back to the tone.*- **ContentDescription As String**
*Setting it makes the icon visible to screen readers with that text.*- **Name As String**
*Default: circle.*- **StrokeWidth As Float**
*Line thickness on the 24 grid. 2 is the default; 1.5 is lighter.*- **Tone As String**
*default (foreground), muted, primary, success, info, warning or destructive.*
- **MUIcons**
Methods:

- **Has** (Name As String) **As Boolean**
- **Names As List**
*Names of every icon, in the order they were added.*- **Register** (Name As String, PathData As String)
*Adds an icon or replaces one. See the top of this module for the path format.*- **Render** (Name As String, SizePx As Int, Color As Int, StrokeWidth As Float) **As B4XBitmap**
*Draws the icon into a square bitmap of SizePx pixels. StrokeWidth is in grid units (2 on the 24 grid). Unknown names log a warning and draw an alert icon.*
- **MUInput**
Events:

- **EnterPressed**
- **FocusChanged** (HasFocus As Boolean)
- **TextChanged** (Old As String, New As String)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **RequestFocus**
Properties:- **ContentDescription As String**
- **EditText As EditText** *[read only]*
The native EditText, for input type, max length and so on.- **Enabled As Boolean**
*Default: True.*- **Hint As String**
*Default: Type here.*- **Invalid As Boolean**
*Default: False.*- **LeadingIcon As String**
*Name of an MUIcons icon drawn inside the field, before the text (a magnifier for a search field).*- **Text As String**

- **MULabel**
Fields:

- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **AddToParentAuto** (Parent As B4XView, Left As Int, Top As Int, Width As Int) **As Int**
*Creates the label with the height its text needs for Width and returns that height.*- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **PreferredHeight** (Width As Int) **As Int**
*Height in pixels that the text needs when it wraps to Width.*
Properties:- **Align As String**
*Values: left, center, right. Default: left.*- **ContentDescription As String**
*What a screen reader says instead of the text (the text by default).*- **MaxLines As Int**
*0 means no limit. With a limit, the last line ends with an ellipsis.*- **Style As String**
*Values: h1, h2, h3, h4, large, lead, body, small, muted, code. Default: body.*- **Text As String**
*Default: Label.*- **Tone As String**
*default (the style's own color), muted, primary, success, info, warning or destructive.*
- **MUListItem**
Events:

- **Click**
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **PreferredHeight As Int**
*56dip, or 72dip when there is a subtitle.*
Properties:- **Avatar As String**
*A name whose initials are shown in a round avatar before the text.*- **Clickable As Boolean**
*False makes the row plain content: no ripple, no Click.*- **Divider As Boolean**
*Default: True.*- **Enabled As Boolean**
*Default: True.*- **Icon As String**
*Name of an icon of MUIcons, shown in a muted square before the text.*- **Padding As Int**
*Space at both sides of the row in pixels (use dip). 0 by default.*- **ShowChevron As Boolean**
*Show chevron. Default: False.*- **Subtitle As String**
- **Title As String**
*Default: Title.*- **Trailing As String**
*Trailing text.*
- **MUMenu**
Events:

- **ItemClick** (Index As Int, Text As String)
Fields:- **Tag As Object**
Methods:- **AddItem** (Text As String)
- **AddItem2** (Text As String, IconName As String, Destructive As Boolean, Enabled As Boolean)
*An item with an icon name (empty for none), a destructive look and an enabled flag.*- **AddSeparator**
- **Clear**
- **Close**
- **Dispose**
- **HandleBack As Boolean**
*Call it from Activity\_KeyPress: closes the menu and returns True when the back button was used on it.*- **Initialize** (Callback As Object, EventName As String)
- **IsOpen As Boolean**
- **Show** (Anchor As B4XView)
*Opens the menu next to Anchor (below it when it fits).*
Properties:- **Align As String**
*start lines the left edge of the menu up with the button, end (default) the right edge.*- **Width As Int**
*Width of the menu in pixels (use dip). Default 200dip.*
- **MUOtp**
Events:

- **Changed** (Value As String)
- **Complete** (Value As String)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Clear**
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **RequestFocus**
Properties:- **ContentDescription As String**
*What the code is for ("Verification code"). TalkBack adds the number of characters.*- **Enabled As Boolean**
*Default: True.*- **Invalid As Boolean**
*Default: False.*- **Length As Int**
*Number of characters, from 2 to 8.*- **Numeric As Boolean**
*True (default) shows the number keyboard; False accepts letters too.*- **Value As String**
*The characters typed so far. Setting it by code does not raise Changed or Complete.*
- **MUPopover**
Events:

- **Closed**
Fields:- **Tag As Object**
Methods:- **Close**
*Closes the popover. Closed is raised.*- **Dispose**
- **HandleBack As Boolean**
*Call it from Activity\_KeyPress: closes the popover and returns True when the back button was used on it.*- **Initialize** (Callback As Object, EventName As String)
- **IsOpen As Boolean**
- **Show** (Anchor As B4XView, Width As Int, Height As Int) **As B4XView**
*Opens the popover next to Anchor and returns its panel (Width x Height, with the card look). It is made smaller if the screen is smaller. Align "start" lines its left edge up with the anchor and "end" lines its right edge up (for a button at the right of the screen).*
Properties:- **Align As String**
*start (default) or end: which edge of the popover lines up with the anchor.*- **Cancelable As Boolean**
*False makes the popover ignore taps outside it and the back button. Default True.*- **OverlayRoot As B4XView** *[write only]*
The layout that receives the popover. By default the top-most layout above the anchor is used.
- **MUProgress**
Fields:

- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
Properties:- **ContentDescription As String**
*Read by TalkBack together with the percentage. Default: Progress.*- **Indeterminate As Boolean**
*Default: False.*- **Value As Int**
*Progress from 0 to 100. Ignored while Indeterminate is True.*
- **MURadio**
Events:

- **ValueChanged** (Value As Boolean)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **UncheckIfInGroup** (GroupName As String, Except As B4XView)
*Called by the other radios of the group. Not for your code.*
Properties:- **Checked As Boolean**
*Changing it by code does not raise ValueChanged. Checking by code does not uncheck the others.*- **ContentDescription As String**
- **Enabled As Boolean**
*Default: True.*- **Group As String**
*Radios with the same group and the same parent are mutually exclusive.*- **Text As String**
*Default: Option.*
- **MUSelect**
Events:

- **SelectionChanged** (Index As Int, Value As String)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Close**
*Closes the list without changing the selection.*- **Dispose**
- **HandleBack As Boolean**
*Call it from Activity\_KeyPress: closes the list and returns True when the back button was used on it.*- **Initialize** (Callback As Object, EventName As String)
- **IsOpen As Boolean**
- **Open**
*Opens the list. The user does it by tapping the field.*- **SetItems2** (Choices As List)
*The same with a list of strings (choices that contain | need this one).*
Properties:- **ContentDescription As String**
*What the field is for ("Country"). TalkBack reads it before the chosen value.*- **Count As Int** *[read only]*
- **Enabled As Boolean**
*Default: True.*- **Invalid As Boolean**
*Default: False.*- **Items As String**
*The choices separated by |, for example "Spain|Mexico|Chile".*- **OverlayRoot As B4XView** *[write only]*
The layout that receives the list. By default the top-most layout above the field is used.- **Placeholder As String**
*Default: Select….*- **SelectedIndex As Int**
*-1 means nothing chosen (the placeholder is shown). Changing it by code does not raise SelectionChanged.*- **Value As String** *[read only]*
The chosen text, or an empty string.
- **MUSeparator**
Fields:

- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
Properties:- **Orientation As String**
*Values: horizontal, vertical. Default: horizontal.*- **Text As String**
*Text in the middle of a horizontal separator. Empty for a plain line.*
- **MUSkeleton**
Fields:

- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
Properties:- **Animated As Boolean**
*Default: True.*- **Shape As String**
*Values: rect, circle, text. Default: rect.*
- **MUSlider**
Events:

- **ValueChanged** (Value As Double)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
Properties:- **ContentDescription As String**
*What TalkBack reads before the value ("Volume, 40 percent"). Say what the slider controls.*- **Enabled As Boolean**
*Default: True.*- **Max As Double**
*Default: 100.*- **Min As Double**
*Default: 0.*- **Step As Double**
*Distance between the values the thumb can take. It has to be greater than zero.*- **Value As Double**
*Changing it by code does not raise ValueChanged. The value is moved onto the nearest step.*
- **MUStack**
Fields:

- **mBase As B4XView**
- **Tag As Object**
Methods:- **Add** (Child As B4XView)
*Adds a view that is already a child of mBase. The main size is the size the view has now.*- **Add2** (Child As B4XView, MainSize As Int)
*Adds a view that is already a child of mBase with an explicit size on the main axis.*- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Clear**
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **Relayout**
- **Remove** (Child As B4XView)
Properties:- **ContentSize As Int** *[read only]*
Size of the content on the main axis, padding included, after the last layout.- **Count As Int** *[read only]*
- **Direction As String**
*Values: vertical, horizontal. Default: vertical.*- **Equal As Boolean**
*Equal sizes. Default: False.*- **FitSize As Boolean**
*Fit size. Default: True.*- **Gap As Int**
*Space between children, in pixels (use 12dip).*- **Padding As Int**
*Space around the children, in pixels.*
- **MUSwitch**
Events:

- **ValueChanged** (Value As Boolean)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
Properties:- **Checked As Boolean**
*Changing it by code does not raise ValueChanged.*- **ContentDescription As String**
*Read by TalkBack together with the state (On or Off).*- **Enabled As Boolean**
*Default: True.*
- **MUTable**
Events:

- **ActionClick** (ActionId As String, Key As String)
- **CellEdited** (Change As Map)
- **DataChanged** (Total As Int, Filtered As Int)
- **Error** (Message As String)
- **ExportRequested** (Csv As String)
- **RowClick** (Key As String, Row As Map)
- **SelectionChanged** (Keys As List)
Fields:- **LastError As String**
- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddAction** (Id As String, Text As String, IconName As String, Destructive As Boolean) **As Boolean**
*Adds an entry to the menu of every row (a button with three dots). ActionClick(ActionId, Key) is raised. IconName may be empty. Returns False for an empty or repeated Id.*- **AddBooleanColumn** (Id As String, Title As String, Width As Int) **As Boolean**
- **AddColumn** (Id As String, Title As String, Kind As String, Width As Int) **As Boolean**
*Kinds: text, number, currency, date, status, progress, boolean and person (an avatar with the name). A Width of 0 uses the usual width of the kind. Returns False (see LastError) for an empty or repeated Id.*- **AddCurrencyColumn** (Id As String, Title As String, Symbol As String, Width As Int) **As Boolean**
- **AddDateColumn** (Id As String, Title As String, Width As Int) **As Boolean**
- **AddNumberColumn** (Id As String, Title As String, Width As Int) **As Boolean**
- **AddPersonColumn** (Id As String, Title As String, Width As Int) **As Boolean**
- **AddProgressColumn** (Id As String, Title As String, Width As Int) **As Boolean**
- **AddSortBy** (ColumnId As String, Descending As Boolean) **As Boolean**
*Adds a lower-priority criterion (ties are broken by it).*- **AddStatusColumn** (Id As String, Title As String, Width As Int) **As Boolean**
- **AddTextColumn** (Id As String, Title As String, Width As Int) **As Boolean**
- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Aggregate** (ColumnId As String, Operation As String) **As Double**
*sum, avg, min, max or count of a numeric column over the filtered records.*- **ClearActions**
- **ClearFilters**
*Removes the search and every filter. The order and the selection stay.*- **ClearSelection**
- **ClearSort**
- **Configure** (Settings As Map) **As Boolean**
*Sets many things at once from a Map, all or nothing. Keys: viewMode, density, selection, pageSize, toolbar, columns (a List of Maps with id, title, kind, width, visible, editable, required, symbol, total, options, tones, align) and actions (a List of Maps with id, text, icon, destructive). Unknown keys are refused.*- **DeleteRow** (Key As String) **As Boolean**
*Removes a record. The table never deletes on its own: the app decides when to call it.*- **Dispose**
*Closes what is open, stops the animations and releases the view. Call it when its page is destroyed.*- **EditCell** (Key As String, ColumnId As String) **As Boolean**
*Opens the editor of one cell (a switch flips at once). The column must be editable (SetEditable). The change is checked, applied and raised in CellEdited. Returns False when the cell cannot be edited.*- **ExportCsv** (SelectedOnly As Boolean) **As String**
*The filtered records as CSV (visible columns, in order). SelectedOnly limits it to the selected ones.*- **GetFilters As List**
- **GetRow** (Key As String) **As Map**
*A copy of one record (an empty Map when there is none).*- **GetSelectedKeys As List**
- **GroupBy** (ColumnId As String) **As Boolean**
*Groups the records by a column (a band with the value before each group). An empty text removes the grouping.*- **HandleBack As Boolean**
*Call it from Activity\_KeyPress: closes the menu, the lists and the sheet that are open. True when it used the button.*- **Initialize** (Callback As Object, EventName As String)
- **MoveColumn** (ColumnId As String, Index As Int) **As Boolean**
*Moves a column to Index (0 is the first, hidden columns count).*- **RelayChanged** (Id As String, Value As Boolean)
*A column checkbox of the options sheet changed (through MUTableRelay).*- **RemoveFilter** (ColumnId As String)
- **SelectPage** (State As Boolean)
*Selects or clears every record of the page on screen (selection "multiple").*- **SelectRow** (Key As String, State As Boolean) **As Boolean**
*Selects or clears one record. With selection "single" selecting one clears the others.*- **SetActionEnabled** (ActionId As String, Key As String, Enabled As Boolean)
*Turns one action off for one record (its entry in the menu is greyed). The record is found by its key.*- **SetAlign** (ColumnId As String, Align As String) **As Boolean**
*Aligns a column: left, right or center. Numbers, currency and dates are right-aligned by default.*- **SetColumnVisible** (ColumnId As String, Visible As Boolean) **As Boolean**
- **SetColumnWidth** (ColumnId As String, Width As Int) **As Boolean**
- **SetEditable** (ColumnId As String, Enabled As Boolean, Required As Boolean) **As Boolean**
*Marks a column as editable: tapping a cell opens an editor (booleans toggle at once). Required forbids empty values.*- **SetFilter** (ColumnId As String, Operator As String, Value As Object) **As Boolean**
*One condition. Operators: equals, neq, contains, notcontains, starts, ends, ge, le, gt, lt, between (a list of two bounds), in, notin (lists), empty, notempty. It replaces the same column and operator and keeps the rest.*- **SetFilters** (Rules As List, RequireAll As Boolean) **As Boolean**
*Replaces every condition at once. RequireAll True: all must hold (and); False: any of them (or).*- **SetOptions** (ColumnId As String, Choices As List) **As Boolean**
*The choices of a status column (also its filter). Without them the filter lists the values found in the data.*- **SetRows** (Rows As List, KeyField As String) **As Boolean**
*Loads the records: a List of Maps and the name of the field that identifies each one (unique). All or nothing: an invalid record returns False, keeps the previous data and explains why in LastError.*- **SetText** (Key As String, Value As String)
*Changes one of the texts of the table ("search", "filters", "noResults", "save"…) to translate it. The names are the keys of the English texts in InitTexts.*- **SetTone** (ColumnId As String, Value As String, Tone As String) **As Boolean**
*The look of one value of a status column: neutral, primary, success, info, warning or destructive.*- **ShowFilters**
*Opens the filters of the columns: text contains, a choice for statuses and booleans, a range for numbers and dates.*- **ShowOptions**
- **ShowTotal** (ColumnId As String, Enabled As Boolean) **As Boolean**
*Adds the sum of the column (over every filtered record, not only the page) in a row under the table.*- **SortBy** (ColumnId As String, Descending As Boolean) **As Boolean**
*Orders by one column and drops the other criteria.*- **UpdateCell** (Key As String, ColumnId As String, Value As Object) **As Boolean**
*Changes one value, checks it against the kind of the column and raises CellEdited.*
Properties:- **ContentDescription As String**
*Name read by TalkBack for the whole table.*- **Density As String**
*comfortable (52 dip rows) or compact (40 dip).*- **FilteredCount As Int** *[read only]*
Records that match the search and the filters (all pages).- **Loading As Boolean**
*Shows animated placeholders instead of the rows while the data loads.*- **OverlayRoot As B4XView** *[write only]*
The layout that sheets, menus and lists open over. By default the top-most one above the table.- **Page As Int**
*Page to show, from 1 (it is kept between 1 and CountPages).*- **PageCount As Int** *[read only]*
- **PageSize As Int**
*Rows per page. Default: 10.*- **Search As String**
- **SelectionMode As String**
- **Toolbar As Boolean**
*Search, filters and options at the top.*- **TotalCount As Int** *[read only]*
- **ViewMode As String**
*auto (cards on a narrow table), table or cards.*
- **MUTabs**
Events:

- **SelectionChanged** (Index As Int)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **SetItems2** (Texts As List)
*The same with a list of strings (texts that contain | need this one).*
Properties:- **Count As Int** *[read only]*
- **Enabled As Boolean**
*Default: True.*- **Items As String**
*The tab texts separated by |, for example "Account|Password|Billing".*- **SelectedIndex As Int**
*Changing it by code does not raise SelectionChanged.*- **SelectedText As String** *[read only]*
- **Variant As String**
*pill (segmented control) or line (underline).*
- **MUTextArea**
Events:

- **FocusChanged** (HasFocus As Boolean)
- **TextChanged** (Old As String, New As String)
Fields:- **mBase As B4XView**
- **Tag As Object**
Methods:- **AddToParent** (Parent As B4XView, Left As Int, Top As Int, Width As Int, Height As Int)
- **AddToParentAuto** (Parent As B4XView, Left As Int, Top As Int, Width As Int) **As Int**
*Creates the text area with the height that fits Rows lines and returns that height.*- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **PreferredHeight As Int**
*Height in pixels that fits Rows lines of text (never less than 64dip).*- **RequestFocus**
Properties:- **ContentDescription As String**
- **EditText As EditText** *[read only]*
The native EditText, for max length, input filters and so on.- **Enabled As Boolean**
*Default: True.*- **Hint As String**
*Default: Type here.*- **Invalid As Boolean**
*Default: False.*- **Rows As Int**
*Number of text lines the area is sized for by PreferredHeight (the field itself scrolls beyond that).*- **Text As String**

- **MUToast**
Fields:

- **Tag As Object**
Methods:- **DismissAll**
*Closes every toast now.*- **Dispose**
- **Initialize** (Callback As Object, EventName As String)
- **Show** (Root As B4XView, Title As String, Tone As String)
*Shows a one-line toast for the default duration (3 seconds).*- **Show2** (Root As B4XView, Title As String, Message As String, Tone As String, DurationMs As Int)
*Shows a toast with a title and an optional message for DurationMs milliseconds.*
Properties:- **Duration As Int**
*Duration in milliseconds used by Show. Default 3000.*- **Position As String**
*Edge of the screen where toasts appear: "bottom" (default) or "top".*
[/SPOILER]