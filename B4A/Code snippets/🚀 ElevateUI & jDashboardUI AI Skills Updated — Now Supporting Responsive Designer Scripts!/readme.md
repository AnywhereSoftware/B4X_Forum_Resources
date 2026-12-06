### 🚀 ElevateUI & jDashboardUI AI Skills Updated — Now Supporting Responsive Designer Scripts! by fernando1987
### 11/29/2026
[B4X Forum - B4A - Code snippets](https://www.b4x.com/android/forum/threads/172684/)

[HEADING=2]![](https://www.b4x.com/android/forum/attachments/175169)[/HEADING]  
I'm happy to announce an important update to the **ElevateUI (B4A)** and **jDashboardUI (B4J)** AI Skills for Codex.  
  
Previously, the Skills primarily focused on helping AI assistants understand the libraries, their components, methods, events, and how to create layouts.  
  
**Now they go a step further!** 🎉  
  
The updated Skills provide guidance for working with the B4X Visual Designer, including generating and modifying layouts, organizing real Custom Views, and writing responsive **Designer Scripts**.  
  
[HEADING=3]✨ What's New?[/HEADING]  
✅ **Visual Designer Integration**  
  
AI assistants can be guided to create and modify .bal layouts in B4A and .bjl layouts in B4J, preserving the actual Custom Views provided by each library.  
  
✅ **Responsive Designer Scripts**  
  
The Skills distinguish between:  
  

- **Code - General (All Variants Script):** Shared responsive layout rules.
- **Code - Variant (Variant Specific Script):** Adjustments for individual variants.
- **Properties Grid:** Initial positions, dimensions, and component properties.

✅ **Automatic Layout Organization**  
  
The Skills guide AI assistants to calculate component positions, widths, heights, margins, and spacing based on the available layout dimensions.  
  
✅ **Real Custom Views**  
  
Components remain genuine library Custom Views instead of being replaced with ordinary Panels or recreated entirely through runtime code.  
  
✅ **Less Layout Code in Main**  
  
The goal is to keep the interface layout in the Visual Designer while reserving B4A/B4J code for events, data, and dynamic behavior.  
  
[HEADING=3]📱 Example: ElevateUI UIProgressMeters[/HEADING]  
In a recent test, Codex successfully wrote responsive layout instructions directly into the **All Variants Script** editor of B4A Designer.  
  
For example:  
  

```B4X
UIGauge1.Width = Min(100%x - 40dip, 340dip)  
UIGauge1.Height = 190dip  
UIGauge1.Left = (100%x - UIGauge1.Width) / 2  
UIGauge1.Top = lblGaugeHeading.Bottom + 12dip  
  
btnRandomSpeed.Width = Min(100%x - 72dip, 320dip)  
btnRandomSpeed.Left = (100%x - btnRandomSpeed.Width) / 2  
btnRandomSpeed.Top = UIGauge1.Bottom + 16dip
```

  
  
This approach makes it possible to define responsive positioning relationships directly in the Designer rather than manually calculating every component's position in Main.  
  
The updated Skills also instruct the AI to respect the editor explicitly requested by the developer and verify that changes were saved in the correct location.  
  
[HEADING=3]🛠️ Two Libraries, One Consistent Workflow[/HEADING]  
**ElevateUI — B4A**  
  
Android UI components, layouts, responsive Designer Scripts, and Custom Views.  
  
**jDashboardUI — B4J**  
  
Desktop UI components, layouts, Designer Scripts, and adaptive interfaces for resizable windows.  
  
Both Skills share the same design principles while respecting the APIs and capabilities of their respective platforms.  
  
[HEADING=3]🤖 Important Note[/HEADING]  
These Skills guide AI coding assistants; they are not new B4X compiler features. Actual layout editing depends on the tools available to the assistant.  
  
The responsive script-writing workflow has been demonstrated in B4A Designer. Equivalent functionality in B4J should be verified with the corresponding project and tools.  
  
The objective is simple:  
  
**Spend less time manually arranging controls and more time building applications.** 🚀  
  
[HEADING=3]🔗 Documentation[/HEADING]  
**ElevateUI:** <https://b4xapp.com/docs/elevateui>  
  
More examples and improvements are planned!  
  
#B4A #B4J #B4X #ElevateUI #jDashboardUI #Codex #AI