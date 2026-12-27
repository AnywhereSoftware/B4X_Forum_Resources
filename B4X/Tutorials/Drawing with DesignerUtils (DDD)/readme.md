###  Drawing with DesignerUtils (DDD) by Erel
### 12/25/2026
[B4X Forum - B4X - Tutorials](https://www.b4x.com/android/forum/threads/172897/)

DesignerUtils v1.06 adds drawing methods to DDD. Using these methods, simple drawings can be made directly from the designer script.  
  
![](https://www.b4x.com/android/forum/attachments/175638)  
  
It couples the drawings together with the layout. The drawings are automatically redrawn when the container is resized (B4J / B4i and soon coming to B4A).  
  
How to use:  
1. Call DDD.CreateCanvas and pass the pane(l) where the drawings will be made.  
2. Call the various drawing methods.  

```B4X
DDD.CreateCanvas(pnlBackground)  
DDD.DrawLine(2%x, Pane1.Bottom + 30dip, 98%x, Pane1.Bottom + 25dip, "Black", 3dip)  
DDD.DrawLine(6%x, Pane1.Bottom + 40dip, 94%x, Pane1.Bottom + 35dip, 0xFF606060, 3dip)
```

  
  
Note that booleans as in the case of the Fill property are set as strings:  

```B4X
DDD.DrawCircle(cx, cy, r, 0xff009688, "False", 2dip)
```

  
  
A B4XCanvas is created and assigned to the panel's tag. You can retrieve it at runtime as demonstrated in the example.  
  
DesignerUtils is an internal library. Latest version is available here: <https://www.b4x.com/android/forum/threads/b4x-dse-designer-script-extensions.141312>