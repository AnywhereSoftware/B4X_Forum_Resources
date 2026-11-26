### 🎨🚀 ElevateUI Examples #6 — UIOnBoardingPage: 7 Beautiful Onboarding Styles for B4A! 📱✨ by fernando1987
### 11/24/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172649/)

![](https://www.b4x.com/android/forum/attachments/175068)  
  
Hello everyone! 😁  
  
Let's continue exploring **ElevateUI**!  
  
This time, I'm sharing **UIOnBoardingPage**, a component designed to create modern, attractive, and customizable onboarding experiences for B4A applications.  
  
And here's the interesting part…  
  
**One component, 7 different visual styles, and 3 Glassmorphism finishes!** 🎨🔥  
  
Instead of building your application's welcome screens from scratch, you can use UIOnBoardingPage to introduce features, explain important information, or guide users through their first experience.  
  
[HEADING=2]🎨 7 Beautiful Onboarding Styles[/HEADING]  
The component supports seven different visual styles:  
  

1. **3D Card** — A modern card-based presentation.
2. **Full Image** — An image-focused layout.
3. **Glassmorphism** — Translucent-style visual presentations.
4. **Split Pastel** — A soft, colorful layout.
5. **Decorative Blob** — A design with decorative background shapes.
6. **Wave Fit** — A layout featuring colorful wave effects.
7. **Gradient Blob** — A contemporary style combining gradients and decorative elements.

The Glassmorphism style also offers three finishes:  
  

- ☀️ **Light**
- 🌙 **Dark**
- ❄️ **Frost**

That's **9 visual options to explore in the attached project!**  
  
[HEADING=2]📱 What's Included in This Example?[/HEADING]  
The attached B4A project includes an interactive style gallery where you can select and preview each design.  
  
Every preview contains three onboarding pages demonstrating:  
  

- 🖼️ Illustrations loaded from application assets.
- 📝 Custom titles and descriptions.
- 🎨 Configurable colors and backgrounds.
- 🔘 Navigation buttons and page indicators.
- ⏭️ Next, Back, and Skip actions.
- ✅ A final action to complete the onboarding experience.
- 🔔 Events for page changes, navigation, skipping, and completion.

The example uses a healthcare-inspired interface, but **UIOnBoardingPage is not limited to medical applications**.  
  
You can adapt it for almost any type of B4A project!  
  
[HEADING=2]⚙️ Simple Implementation[/HEADING]  
Here's a small example showing how to create an onboarding experience:  
  

```B4X
Private onboarding As OnBoardingPage  
  
onboarding.Initialize(Me, "onboarding")  
onboarding.ActiveStyle = 3  
onboarding.GlassEffect = "dark"  
  
onboarding.TextNext = "Continue"  
onboarding.TextBack = "Back"  
onboarding.TextSkip = "Skip"  
onboarding.TextGetStarted = "Start Exploring"  
  
onboarding.AddPage(File.DirAssets, "welcome.png", _  
"Welcome!", _  
"Discover everything our application has to offer.")  
  
onboarding.AddPage(File.DirAssets, "features.png", _  
"Explore the Features", _  
"Everything you need in one place.")  
  
onboarding.AddPage(File.DirAssets, "start.png", _  
"Ready to Begin?", _  
"Let's get started!")  
  
onboarding.Show(Activity)
```

  
  
The complete project also demonstrates additional color configuration, gradient backgrounds, wave customization, and event handling.  
  
[HEADING=2]🔔 Navigation Events[/HEADING]  
UIOnBoardingPage provides callbacks that allow your application to respond to user interactions:  
  

- <span>onboarding\_PageChanged</span>
- <span>onboarding\_NextClick</span>
- <span>onboarding\_PrevClick</span>
- <span>onboarding\_SkipClick</span>
- <span>onboarding\_Finished</span>

You can use these events to connect the onboarding experience to your application's own navigation and startup logic.  
  
[HEADING=2]💡 Where Can You Use It?[/HEADING]  
Some practical examples include:  
  

- Welcome screens for new users.
- Introducing features after a major application update.
- Explaining how an application works.
- Presenting a short tutorial.
- Guiding users through an initial setup process.
- Introducing services or important application functions.

[HEADING=2]📚 Documentation & AI Skill[/HEADING]  
I'm continuing to improve the ElevateUI documentation with practical examples, public API references, and detailed explanations.  
  
You can also download the **ElevateUI AI Skill**, which helps AI coding assistants understand and use the library's documented public API.  
  
📖 **Documentation and AI Skill:**  
  
<https://b4xapp.com/docs/elevateui>  
  
[HEADING=2]🚀 And There's Much More![/HEADING]  
UIOnBoardingPage is just another example of what you can create with ElevateUI.  
  
The goal of this series is to demonstrate the different components through real, practical B4A projects that you can inspect, modify, and adapt to your own applications.  
  
**📦 The complete example source code is attached:** <strong><span>UIOnBoardingPage.zip</span></strong>**.  
  
Requirement:** ElevateUI library.  
  
Feel free to experiment with the different styles, change the illustrations, modify the colors, and create your own onboarding experiences!  
  
More ElevateUI examples are coming! 😎  
  
**Happy coding! ❤️  
  
ElevateUI — Take Your B4A Applications to the Next Level! 🚀**