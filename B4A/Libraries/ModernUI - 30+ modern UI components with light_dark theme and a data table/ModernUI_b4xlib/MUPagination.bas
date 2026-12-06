B4A=true
B4J=true
Group=ModernUI
ModulesStructureVersion=1
Type=Class
Version=14.2
@EndOfDesignText@
#DesignerProperty: Key: PageCount, DisplayName: Number of pages, FieldType: Int, DefaultValue: 10
#DesignerProperty: Key: Page, DisplayName: Current page (1 based), FieldType: Int, DefaultValue: 1
#DesignerProperty: Key: Enabled, DisplayName: Enabled, FieldType: Boolean, DefaultValue: True
#Event: PageChanged (Page As Int)

'ModernUI pagination (ReUI look): previous and next buttons around the page numbers, with "..." where pages
'are skipped. The numbers shrink to fit the width: first, last and the current page with a neighbour on each
'side, and "Page 3 of 10" between the arrows when even that does not fit. Pages count from 1.
Sub Class_Globals
	Private xui As XUI
	Public mBase As B4XView
	Public Tag As Object
	Private mCallback As Object
	Private mEventName As String
	Private mCount As Int = 10
	Private mPage As Int = 1
	Private mEnabled As Boolean = True
	Private mDescription As String = "Pagination"
	Private mPrevText As String = "Previous page"
	Private mNextText As String = "Next page"
	Private mPageText As String = "Page"
	Private mOfText As String = "of"
	Private mDisposed As Boolean
	Private Const CELL_W As Int = 40dip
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
	mCount = Max(1, Props.GetDefault("PageCount", mCount))
	mPage = Props.GetDefault("Page", mPage)
	mPage = Max(1, Min(mCount, mPage))
	mEnabled = Props.GetDefault("Enabled", mEnabled)
	mBase.Color = xui.Color_Transparent
	Rebuild
End Sub

Public Sub Base_Resize (Width As Double, Height As Double)
	Rebuild
End Sub

'The entries between the arrows: page numbers as text and "..." for a gap.
Private Sub BuildEntries (Siblings As Int) As List
	Dim result As List
	result.Initialize
	Dim shown As List
	shown.Initialize
	For k = 1 To mCount
		If k = 1 Or k = mCount Or (k >= mPage - Siblings And k <= mPage + Siblings) Then shown.Add(k)
	Next
	Dim last As Int = 0
	For Each p As Int In shown
		If last > 0 Then
			If p - last = 2 Then
				result.Add(last + 1)
			Else If p - last > 2 Then
				result.Add("...")
			End If
		End If
		result.Add(p)
		last = p
	Next
	Return result
End Sub

Private Sub Rebuild
	If mBase.IsInitialized = False Or mDisposed Then Return
	MUKit.Clear(mBase)
	Dim fore As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	Dim w As Int = mBase.Width
	Dim entries As List = BuildEntries(1)
	If (entries.Size + 2) * CELL_W > w Then entries = BuildEntries(0)
	Dim compact As Boolean = (entries.Size + 2) * CELL_W > w
	Dim n As Int = entries.Size + 2
	Dim textW As Int = 0
	If compact Then
		Dim sample As B4XView = MUKit.MakeLabel(mBase, mPageText & " " & mPage & " " & mOfText & " " & mCount, 14, 500, fore, "CENTER", 0, 0, 10dip, 10dip)
		textW = MUNative.MeasureText(sample) + 16dip
		sample.RemoveViewFromParent
		n = 2
	End If
	Dim total As Int = n * CELL_W + textW
	If compact = False Then total = n * CELL_W
	Dim x As Int = Max(0, (w - total) / 2)
	Dim top As Int = (mBase.Height - 36dip) / 2
	AddArrow("prev", "chevron-left", x, top, mPage > 1, mPrevText)
	x = x + CELL_W
	If compact Then
		Dim txt As B4XView = MUKit.MakeLabel(mBase, mPageText & " " & mPage & " " & mOfText & " " & mCount, 14, 500, fore, "CENTER", x, top, textW, 36dip)
		MUNative.SetDecorative(txt)
		x = x + textW
	Else
		For Each e As Object In entries
			If e Is String Then
				Dim dots As B4XView = MUKit.MakeLabel(mBase, "...", 14, 500, MUTheme.GetColor(MUTheme.MUTED_FOREGROUND), "CENTER", x, top, CELL_W, 36dip)
				MUNative.SetDecorative(dots)
			Else
				Dim pg As Int = e
				AddPage(pg, x, top)
			End If
			x = x + CELL_W
		Next
	End If
	AddArrow("next", "chevron-right", x, top, mPage < mCount, mNextText)
	If mEnabled Then mBase.Alpha = 1 Else mBase.Alpha = 0.5
	MUNative.SetContentDescription(mBase, mDescription)
End Sub

Private Sub AddPage (Page As Int, X As Int, Top As Int)
	Dim current As Boolean = (Page = mPage)
	Dim cell As B4XView = xui.CreatePanel("")
	mBase.AddView(cell, X + 2dip, Top, CELL_W - 4dip, 36dip)
	MUNative.SetDecorative(cell)
	If current Then cell.SetColorAndBorder(MUTheme.GetColor(MUTheme.BACKGROUND), 1dip, MUTheme.GetColor(MUTheme.CONTROL), MUTheme.ControlRadius) Else cell.Color = xui.Color_Transparent
	Dim w As Int = 500
	If current Then w = 600
	Dim lbl As B4XView = MUKit.MakeLabel(cell, "" & Page, 14, w, MUTheme.GetColor(MUTheme.FOREGROUND), "CENTER", 0, 0, CELL_W - 4dip, 36dip)
	MUNative.SetDecorative(lbl)
	Dim t As B4XView = xui.CreatePanel("page")
	t.Color = xui.Color_Transparent
	t.Tag = Page
	mBase.AddView(t, X, 0, CELL_W, mBase.Height)
	t.Enabled = mEnabled
	MUNative.SetRipple2(t, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.08), MUTheme.ControlRadius, 2dip, Max(0, Top))
	MUNative.SetContentDescription(t, mPageText & " " & Page)
	MUNative.SetSelected(t, current)
End Sub

Private Sub AddArrow (EventName As String, Icon As String, X As Int, Top As Int, CanUse As Boolean, Description As String)
	Dim color As Int = MUTheme.GetColor(MUTheme.FOREGROUND)
	If CanUse = False Then color = MUTheme.GetColor(MUTheme.MUTED_FOREGROUND)
	MUKit.MakeIcon(mBase, Icon, 18dip, color, 2, X + (CELL_W - 18dip) / 2, Top + 9dip)
	Dim t As B4XView = xui.CreatePanel(EventName)
	t.Color = xui.Color_Transparent
	mBase.AddView(t, X, 0, CELL_W, mBase.Height)
	t.Enabled = mEnabled And CanUse
	MUNative.SetRipple2(t, MUTheme.WithAlpha(MUTheme.GetColor(MUTheme.FOREGROUND), 0.08), MUTheme.ControlRadius, 2dip, Max(0, Top))
	MUNative.SetContentDescription(t, Description)
End Sub

Private Sub ChangePage (Page As Int)
	Dim p As Int = Max(1, Min(mCount, Page))
	If p = mPage Then Return
	mPage = p
	Rebuild
	MUNative.Announce(mBase, mPageText & " " & mPage & " " & mOfText & " " & mCount)
	MUKit.Raise1(mCallback, mEventName, "_PageChanged", mPage)
End Sub

Private Sub page_Click
	If mDisposed Or mEnabled = False Then Return
	Dim t As B4XView = Sender
	Dim p As Int = t.Tag
	ChangePage(p)
End Sub
#if B4J
Private Sub page_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then page_Click
End Sub
#end if

Private Sub prev_Click
	If mDisposed Or mEnabled = False Then Return
	ChangePage(mPage - 1)
End Sub
#if B4J
Private Sub prev_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then prev_Click
End Sub
#end if

Private Sub next_Click
	If mDisposed Or mEnabled = False Then Return
	ChangePage(mPage + 1)
End Sub
#if B4J
Private Sub next_MouseClicked (EventData As MouseEvent)
	If MUNative.IsSecondaryClick(EventData) = False Then next_Click
End Sub
#end if

Public Sub ApplyTheme
	Rebuild
End Sub

Public Sub setPageCount (Value As Int)
	mCount = Max(1, Value)
	mPage = Max(1, Min(mCount, mPage))
	Rebuild
End Sub

Public Sub getPageCount As Int
	Return mCount
End Sub

'The current page, from 1. Setting it does not raise PageChanged.
Public Sub setPage (Value As Int)
	mPage = Max(1, Min(mCount, Value))
	Rebuild
End Sub

Public Sub getPage As Int
	Return mPage
End Sub

Public Sub setEnabled (Value As Boolean)
	mEnabled = Value
	Rebuild
End Sub

Public Sub getEnabled As Boolean
	Return mEnabled
End Sub

'Words for a screen reader and for the compact text ("Page 3 of 10"), to translate the control.
Public Sub SetTexts (PreviousText As String, NextText As String, PageWord As String, OfWord As String)
	mPrevText = PreviousText
	mNextText = NextText
	mPageText = PageWord
	mOfText = OfWord
	Rebuild
End Sub

Public Sub setContentDescription (Value As String)
	mDescription = Value
	Rebuild
End Sub

Public Sub getContentDescription As String
	Return mDescription
End Sub

Public Sub Dispose
	If mDisposed Then Return
	mDisposed = True
	If mBase.IsInitialized Then mBase.Tag = Tag
End Sub
