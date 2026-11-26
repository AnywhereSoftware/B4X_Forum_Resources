### 🎨🚀 ElevateUI Examples #7 — UISettingsPage: 3 Beautiful Settings Screens with One Component! 📱✨ by fernando1987
### 11/24/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172656/)

![](https://www.b4x.com/android/forum/attachments/175069)  
  
Hello everyone! 😁  
  
Let's continue exploring **ElevateUI!** 🚀  
  
Today, I'm sharing **UISettingsPage**, a component designed to help you create modern, organized, and customizable settings screens for your B4A applications.  
  
But instead of showing just one example, I decided to take things a little further…  
  
**One component, three completely different applications, and three beautiful interface designs!** 🎨🔥  
  
The goal is simple: demonstrate how the same component can adapt to different types of applications without having to build every settings screen from scratch.  
  
[HEADING=2]🎨 Three Complete B4A Examples[/HEADING]  
I've included **three separate projects**, each demonstrating a different design approach.  
  
**🏥 1. Healthcare & Wellness — UISettingsPage.zip**  
  
A clean, soft, and modern settings interface designed for a healthcare application.  
  
Features demonstrated:  
  

- Medication reminders with interactive switches.
- Appointment notifications.
- Adjustable reminder timing using a stepper.
- Weekly health summary with a custom progress card.
- Language and unit preferences.
- Cloud synchronization status.
- Privacy and permission options.
- Soft gradients, rounded cards, and colorful icons.

This example demonstrates how to create an intuitive settings screen with an organized, accessible presentation.  
  
**🎮 2. Gaming & Arcade — UISettingsPage\_Gaming.zip**  
  
The same UISettingsPage component, but with a completely different personality!  
  
Features demonstrated:  
  

- Dark gaming-inspired interface.
- Player profile card with illustrations.
- Gameplay and matchmaking preferences.
- Auto-queue configuration.
- Adjustable match duration.
- Spatial audio and controller haptics.
- Voice chat preferences.
- Display and accessibility settings.
- Neon glow effects on icons.
- **Interactive color palette with 12 accent colors!**

The color palette allows users to select a different accent color and immediately update parts of the interface.  
  
This example demonstrates that UISettingsPage can also be used to create colorful, highly customized gaming interfaces.  
  
**🏠 3. Smart Home — UISettingsPage\_SmartHome.zip**  
  
A modern settings interface inspired by home automation applications.  
  
Features demonstrated:  
  

- Weekly energy overview.
- Custom energy chart using UILineChart.
- Quiet hours configuration.
- Welcome scene preferences.
- Adjustable device standby delay.
- Door alert notifications.
- Device access and permissions.
- Home energy hub status.
- Eco scheduling options.
- Warm colors, soft cards, and custom backgrounds.

This example combines UISettingsPage with other ElevateUI components to create a more complete interface.  
  
[HEADING=2]⚙️ What Can UISettingsPage Do?[/HEADING]  
The examples demonstrate several useful capabilities:  
  

- ✅ Organized settings sections.
- ✅ Customizable headers and subtitles.
- ✅ Interactive switches.
- ✅ Numeric steppers with minimum, maximum, and step values.
- ✅ Standard navigation items.
- ✅ Information items with status labels.
- ✅ Custom icons and icon colors.
- ✅ Configurable backgrounds, text colors, and dividers.
- ✅ Custom panels containing your own interface elements.
- ✅ Item-specific events.
- ✅ Icon glow effects.

And one of my favorite features…  
  
**You can combine UISettingsPage with other ElevateUI components!**  
  
For example, the Smart Home project embeds a UILineChart inside a custom settings panel.  
  
You are not limited to switches and simple text items!  
  
[HEADING=2]💻 Simple Implementation[/HEADING]  
Here's a basic example showing how to create a settings screen.  
  

```B4X
Private settingsPage As UISettingsPage  
Private icons As UIIconFont  
  
icons.Initialize  
  
settingsPage.Initialize(Me, "settingsPage")  
settingsPage.setLayoutStyle(settingsPage.STYLE_GROUPED)  
settingsPage.AddToParent(Root, 0, 0, Root.Width, Root.Height)  
  
settingsPage.AddHeader("Application Settings", _  
"Customize your experience", "AS", 0xFF6366F1)  
  
settingsPage.StartSection("PREFERENCES", False, 0, 0)  
  
settingsPage.AddSwitchItemIcon("notifications", _  
Chr(0xF0F3), icons.IconFontAwesomeSolid, _  
0xFFFFFFFF, 0xFF6366F1, _  
"Notifications", "Receive important updates", True)  
  
settingsPage.AddStepperItemIcon("refresh_time", _  
Chr(0xF017), icons.IconFontAwesomeSolid, _  
0xFFFFFFFF, 0xFF0EA5E9, _  
"Refresh interval", "Minutes between updates", _  
1, 60, 1, 15)  
  
settingsPage.EndSection
```

  
  
That's enough to create a basic settings page with a header, an interactive switch, and a numeric stepper.  
  
[HEADING=2]🔔 Handling Events[/HEADING]  
UISettingsPage also provides events to respond to user interactions.  
  

```B4X
Private Sub settingsPage_SwitchChange(ItemId As String, Checked As Boolean)  
Log(ItemId & " changed to " & Checked)  
End Sub  
  
Private Sub settingsPage_StepperChange(ItemId As String, Value As Int)  
Log(ItemId & " changed to " & Value)  
End Sub  
  
Private Sub settingsPage_ItemClick(ItemId As String)  
Log("Selected: " & ItemId)  
End Sub
```

  
  
These events make it easy to connect your settings interface to your application's own logic.  
  
[HEADING=2]🧩 Combining ElevateUI Components[/HEADING]  
Another important aspect of these examples is how different components work together.  
  
The projects demonstrate the use of:  
  

- **UISettingsPage** — Main settings interface.
- **UIIconFont** — Icons for settings items.
- **UIGradientMarket** — Colorful background gradients.
- **UITastyToast** — Visual feedback when changing settings.
- **UILineChart** — Energy visualization in the Smart Home example.

You can also create your own B4XView panels and insert them into UISettingsPage using <span>AddCustomPanel</span>.  
  
This opens up many possibilities for creating more advanced settings screens.  
  
[HEADING=2]💡 Where Can You Use It?[/HEADING]  
UISettingsPage can be adapted for many types of applications:  
  

- Healthcare and wellness.
- Games and entertainment.
- Smart home and IoT.
- Business management.
- Productivity tools.
- Educational applications.
- User preferences and account settings.

The three projects demonstrate different visual approaches, but they all use the same main component.  
  
[HEADING=2]📦 Download the Examples[/HEADING]  
I'm attaching **three complete B4A source code projects**:  
  

- UISettingsPage.zip— Healthcare & Wellness.
- UISettingsPage\_Gaming.zip — Gaming & Arcade.
- UISettingsPage\_SmartHome.zip — Smart Home.

Each project can be opened separately in B4A and customized.  
  
**Requirement:** ElevateUI library.  
  
The examples are intended to demonstrate interface design and component integration. Settings such as cloud synchronization, matchmaking, and home automation are illustrative; connecting them to real services requires your own application logic.  
  
[HEADING=2]📚 Documentation & AI Skill[/HEADING]  
The ElevateUI documentation includes information about the library and its components.  
  
You can also download the **ElevateUI AI Skill** to help AI coding assistants work with the documented public API.  
  
📖 **Documentation & AI Skill:**  
  
<https://b4xapp.com/docs/elevateui>  
  
[HEADING=2]🚀 One Component, Endless Possibilities![/HEADING]  
These examples demonstrate something I really enjoy about UI development:  
  
**You don't always need a different component for every type of application. Sometimes, a flexible component and a little creativity are enough!** 😁  
  
I'm continuing to expand the ElevateUI example collection with practical B4A projects.  
  
Feel free to explore the source code, combine components, experiment with colors, and create your own designs!  
  
More examples are coming! 🎨🚀  
  
**Happy coding! ❤️  
  
ElevateUI — Take Your B4A Applications to the Next Level! 🚀**