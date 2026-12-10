### 🚀 jDashboardUI 24.5 for B4J: Meet jCartButton & jAnimationButton by fernando1987
### 12/06/2026
[B4X Forum - B4J - Libraries](https://www.b4x.com/android/forum/threads/172734/)

Hi everyone! 👋  
  
I’ve just released **jDashboardUI 24.5**. This time I wanted to make two everyday actions feel better in B4J desktop apps: adding an item and showing what happens after a click.  
  
🛒 **jCartButton: from “Add to cart” to a quantity picker**  
One click adds the first item and reveals the **− / +** controls. Set your own minimum, maximum and step, and use [ICODE]ValueChanged[/ICODE] to keep the order total in sync. It works just as well for order lines and inventory screens as it does for a storefront.  
  
✨ **jAnimationButton: show progress right where the user clicked**  
The button transitions from its label to a progress bar and then shows a success indicator. For an export or file-processing task, your app can feed in real progress from 0 to 1 with [ICODE]SetProgress[/ICODE]. No separate progress dialog needed.  
  
**Also in 24.5:**  

- 🎨 **jButton** supports solid and gradient backgrounds, with filled and outlined styles.
- 📊 **Charts** now let you set the title and subtitle directly on each chart.
- 🧩 **Ribbon** has a compact layout option when you want more room for your app’s content.

  
📘 [Build your first B4J dashboard](https://b4xapp.com/en/docs/jdashboardui#tutorial)  
🤖 **[Download the new AI Skill v13](https://b4xapp.com/public/assets/downloads/jdashboardui-ai-skill-v13.zip)**. If you already use the Skill with Codex or another coding assistant, update it alongside the library.  
  
🔧 **Upgrading an existing B4J project?**  
  
The [ICODE]jButton[/ICODE] API has changed in 24.5. If your project creates buttons in code, [download AI Skill v13](https://b4xapp.com/public/assets/downloads/jdashboardui-ai-skill-v13.zip) and use it with Codex or your coding assistant to migrate the old calls instead of fixing them one by one.  
  
**Example prompt:**  
> Use the jDashboardUI AI Skill v13 to migrate this B4J project to jDashboardUI 24.5. Find all [ICODE]jButton.AddToParent[/ICODE] calls that use the old signature and update them to the 10-argument API. Set [ICODE]StyleCode[/ICODE] and [ICODE]GradientDirection[/ICODE] separately where needed to preserve each button’s appearance. Keep the Designer layouts, event handlers and app logic unchanged. Do not modify the library. Report the files you changed and any calls you couldn’t verify.

  
Already own jDashboardUI? Grab **24.5** from **My Library** in B4X Store.  
  
Which example would you like to see next: a mini checkout with a live total, or a file export with progress inside the button?