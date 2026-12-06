### 🛒🎨 ElevateUI Examples #8 — UICartButton: Modern Shopping Cart & Quantity Selector for B4A! by fernando1987
### 11/28/2026
[B4X Forum - B4A - Tutorials](https://www.b4x.com/android/forum/threads/172682/)

[HEADING=2]![](https://www.b4x.com/android/forum/attachments/175164)[/HEADING]  
Hello B4X community! 👋  
  
Today I'm sharing **ElevateUI Example #8**, featuring **UICartButton**, one of the new components introduced in ElevateUI v5.6.  
  
UICartButton is a modern, customizable add-to-cart control that combines a shopping button with expandable quantity selection.  
  
It is designed to make product selection easier, with built-in animations, gradients, images, icons, configurable limits and events.  
  
[HEADING=2]🛒 1. What Is UICartButton?[/HEADING]  
UICartButton starts as a compact action button and can expand into quantity controls when the user interacts with it.  
  
This makes it useful for:  
  

- E-commerce applications.
- Shopping carts and product catalogs.
- Restaurant ordering systems.
- Inventory and stock-management interfaces.
- Any application that requires interactive quantity selection.

Instead of creating separate Add, Plus and Minus buttons, UICartButton provides these interactions in one reusable component.  
  
[HEADING=2]✨ 2. Main Features[/HEADING]  
✅ **Expandable quantity controls** — Switch between an Add button and quantity selection.  
  
✅ **Increment and decrement** — Increase or decrease quantities directly.  
  
✅ **Configurable limits** — Define minimum and maximum values.  
  
✅ **Custom step size** — Increase quantities by 1, 2 or other configured increments.  
  
✅ **Solid and gradient backgrounds** — Customize the appearance to match your application.  
  
✅ **Custom images and icons** — Display product images or icons inside the control.  
  
✅ **Animations** — Enable or disable animated transitions.  
  
✅ **Customizable colors** — Configure text, controls, badges and backgrounds.  
  
✅ **Disabled state** — Display unavailable products without allowing interaction.  
  
✅ **Events** — React to quantity changes, clicks, expansion and limit conditions.  
  
✅ **Visual Designer support** — Add UICartButton as a real Custom View and configure its supported properties directly in the B4A Designer.  
  
[HEADING=2]🎨 3. Four Examples in One Project[/HEADING]  
The attached demonstration contains four different UICartButton configurations.  
  
[HEADING=3]🧹 Example 1 — Eco Cleaning Kit[/HEADING]  
This example demonstrates a colorful gradient shopping button with a custom product image.  
  
Features include:  
  

- Purple-to-blue gradient.
- Custom image.
- Animated expansion.
- Increment and decrement controls.
- Maximum quantity of 9.
- Customized badge colors.
- Quantity and state events.

[HEADING=3]🛍️ Example 2 — Fresh Home Bundle[/HEADING]  
A green gradient button demonstrating custom quantity increments.  
  
Features include:  
  

- Green gradient background.
- Custom icon.
- Quantity increments of 2.
- Maximum quantity of 12.
- Animation disabled.
- Custom badge colors.

This is useful when products are sold in packs or predefined quantities.  
  
[HEADING=3]✅ Example 3 — Checked Supplies[/HEADING]  
This example demonstrates a solid-color button with a custom bitmap image.  
  
Features include:  
  

- Solid background.
- Custom bitmap.
- Quantity controls.
- Maximum quantity of 6.
- ValueChanged and LimitReached events.

[HEADING=3]🚫 Example 4 — Out of Stock[/HEADING]  
Shows how UICartButton behaves when a product is unavailable.  
  
The control remains visible but is disabled, preventing the user from changing the quantity.  
  
This is useful for product catalogs that need to clearly indicate unavailable items.  
  
[HEADING=2]🔔 4. Handling UICartButton Events[/HEADING]  
UICartButton provides events to respond to user interactions.  
  
For example, you can track quantity changes:  
  

```B4X
Private Sub UICartButton1_ValueChanged(Value As Int)  
Log("Current quantity: " & Value)  
End Sub
```

  
  
Detect increments and decrements:  
  

```B4X
Private Sub UICartButton1_Increment(Value As Int)  
Log("Quantity increased to: " & Value)  
End Sub  
  
Private Sub UICartButton1_Decrement(Value As Int)  
Log("Quantity decreased to: " & Value)  
End Sub
```

  
  
Handle quantity limits:  
  

```B4X
Private Sub UICartButton1_LimitReached(Value As Int)  
Log("Maximum quantity reached: " & Value)  
End Sub
```

  
  
Detect expansion and collapse:  
  

```B4X
Private Sub UICartButton1_StateChanged(Expanded As Boolean)  
Log("Expanded: " & Expanded)  
End Sub
```

  
  
These events make it easy to connect the component to shopping carts, order totals, inventory systems or other application logic.  
  
[HEADING=2]🔄 5. Reading and Resetting Quantities[/HEADING]  
You can read the current value using the <span>Value</span> property:  
  

```B4X
Dim quantity As Int = UICartButton1.Value  
Log("Selected quantity: " & quantity)
```

  
  
You can also reset the control:  
  

```B4X
UICartButton1.Value = 0
```

  
  
The attached example includes buttons to read the quantities of all four components and restore their initial values.  
  
[HEADING=2]🧩 6. Visual Designer Integration[/HEADING]  
One of the most useful features of UICartButton is its support for the B4A Visual Designer.  
  
You can insert the component as a Custom View and configure supported properties such as:  
  

- Button text.
- Background color.
- Text color and size.
- Minimum and maximum quantities.
- Default value.
- Increment step.
- Corner radius.
- Animation settings.
- Gradient direction.

Additional visual customization can be performed through the component's public API.  
  
**You don't need to recreate the control manually with native Buttons and Panels.**  
  
[HEADING=2]📱 7. What's Included in the Example?[/HEADING]  
The demonstration contains:  
  

- Four UICartButton configurations.
- Product cards with images.
- An editable <span>CartDemo.bal</span> layout.
- Scrollable content using UIScrollView.
- Action buttons using UIButton.
- Notifications using UITastyToast.
- Quantity events and state management.
- Examples of gradients, solid colors, icons and bitmaps.

The interface is designed to demonstrate how UICartButton can be integrated into a modern Android shopping application.  
  
[HEADING=2]🤖 8. An Interesting Detail About This Example[/HEADING]  
This is also **the first example in our ElevateUI series developed with an AI-assisted, editable B4A layout using OpenAI Codex and the ElevateUI AI Skill**.  
  
The example contains real Custom Views inside <span>CartDemo.bal</span>, allowing developers to inspect and edit the interface through the regular B4A Visual Designer.  
  
The focus of this example, however, is demonstrating the capabilities of UICartButton.  
  
[HEADING=2]📦 9. Download the Complete Example[/HEADING]  
I'm attaching the complete project:  
  
**UICartButton.zip**  
  
Requirements:  
  

- B4A.
- ElevateUI v5.6.
- XUI and IME libraries.

Download the attachment, open the project in B4A and experiment with the different UICartButton configurations.  
  
[HEADING=2]📚 Documentation[/HEADING]  
English:  
<https://b4xapp.com/docs/elevateui>  
  
Spanish:  
<https://b4xapp.com/es/docs/elevateui>  
  
The documentation includes the public API, methods, properties and integration examples.  
  
[HEADING=2]❤️ Feedback Welcome![/HEADING]  
I'd love to hear your thoughts about UICartButton.  
  
What additional customization options or features would you find useful in shopping-cart applications?  
  
Feel free to download the example, test it and share your suggestions.  
  
**ElevateUI v5.6 — Modern UI components, less development time and more possibilities for B4A!** 🚀  
  
Happy coding!