---
notion_page_id: 3f5db6aa-17a8-81e3-80d8-fb94edc78c8c
---
Excellent topic! Let's talk about **multiple `catch` blocks** and how **unreachable catch blocks** can cause **compile-time errors** in Java.

---

## ✅ Multiple Catch Blocks — The Rule

Java allows you to use multiple `catch` blocks to handle **different exception types** separately:

```java
try {
    // risky code
} catch (IOException e) {
    // handle IO
} catch (SQLException e) {
    // handle SQL
}
```

### ✅ But here's the key rule:

> **Java requires catch blocks to be ordered from most specific to most general.**

If a **superclass exception is caught before a subclass exception**, the subclass catch block becomes **unreachable** — and **you’ll get a compile-time error**.

---

## ❌ Example of Unreachable Catch Block

```java
try {
    // some code
} catch (Exception e) {
    System.out.println("Caught Exception");
} catch (ArithmeticException e) {
    // ❌ Unreachable!
    System.out.println("Caught ArithmeticException");
}
```

### 🧨 Compile-time Error:

```
error: exception ArithmeticException has already been caught
```

Because:

- `ArithmeticException` is a **subclass of `Exception`**
    
- And since `Exception` is already caught **first**, the later catch block can **never be reached**
    

---

## ✅ Correct Version:

```java
try {
    // some code
} catch (ArithmeticException e) {
    System.out.println("Caught ArithmeticException");
} catch (Exception e) {
    System.out.println("Caught General Exception");
}
```

Now it's valid because Java will:

- First try to catch the more specific `ArithmeticException`
    
- Then fall back to the general `Exception` if it doesn't match any earlier catch block
    

---

## 🧠 Tip:

Always **order catch blocks from most specific to most general**:

```
catch (FileNotFoundException e) ✅
catch (IOException e) ✅
catch (Exception e) ✅
```

---

## ✅ Summary:

|Rule|Explanation|
|---|---|
|Catch order matters|Specific exceptions must come before general ones|
|Unreachable catch = compile error|If a broader exception is caught first, narrower ones can't be reached|
|Java checks this at compile-time|To prevent dead/unreachable code|

---

Let me know if you want to try a few examples or understand how this plays with **multi-catch (`|`)**!