###  Tip: logging arrays of numeric values by Erel
### 12/04/2026
[B4X Forum - B4X - Code snippets](https://www.b4x.com/android/forum/threads/172721/)

```B4X
Dim d() As Double = Array As Double(1, 2.3, 4.5)  
Log(d)
```

  
  
The result of this code is a compilation error:  
  
src\b4j\example\main.java:44: error: no suitable method found for NumberToString(double[])  
anywheresoftware.b4a.keywords.Common.LogImpl("265538",BA.NumberToString(\_d),0);  
 ^  
 method BA.NumberToString(double) is not applicable  
 (argument mismatch; double[] cannot be converted to double)…  
  
  
The solution is to cast the array to a List:  

```B4X
Log(d.As(List))
```

  
  
Output:  
(ArrayList) [1.0, 2.3, 4.5]  
  
  
And for bytes I usually use agraham's useful ByteConverter library (internal library in B4A and B4J, and integrated in iRandomAccessFile library in B4i):  

```B4X
Dim bc As ByteConverter  
Dim b() As Byte = Array As Byte(1, 2, 3, 4, 5, 0xab)  
Log(bc.HexFromBytes(b))
```

  
  
0102030405AB