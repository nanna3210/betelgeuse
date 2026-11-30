---
notion_page_id: 3f5db6aa-17a8-8108-8ceb-dcbe6e35f34a
---
Excellent question! Understanding **checked vs unchecked exceptions** and their **hierarchy** is fundamental in Java. Let’s break it down clearly.

---

## ✅ 1. **Exception Hierarchy in Java**

All exceptions in Java derive from the class `Throwable`.

```
              ┌─────────────┐
              │ Throwable   │
              └────┬────────┘
                   │
         ┌─────────┴────────────┐
         │                      │
     Exception              Error   ← Serious system failures
         │
 ┌───────┴────────┐
 │                │
Checked        Unchecked (Runtime)
```

---

## 🔹 `Throwable`

- Root class of all errors and exceptions.
    
- Has two main subclasses: `Exception` and `Error`.
    

---

## 🔹 `Error` (Unchecked)

- Represents **serious problems** that applications should **not try to catch**.
    
- Example: `OutOfMemoryError`, `StackOverflowError`
    

---

## 🔹 `Exception`

This is where **your application errors** usually live.

### ➤ Subdivided into:

1. **Checked Exceptions**
    
2. **Unchecked Exceptions (RuntimeException and its subclasses)**
    

---

## ✅ 2. **Checked Exceptions**

- **Checked at compile-time**
    
- You **must handle them** using `try-catch` or declare with `throws`
    
- If you don't handle them, you'll get a **compile-time error**
    

### 🧾 Examples:

- `IOException`
    
- `SQLException`
    
- `ParseException`
    
- `FileNotFoundException`
    

### ✅ Example:

```java
import java.io.*;

public class CheckedExample {
    public static void main(String[] args) throws IOException {
        FileReader reader = new FileReader("file.txt"); // must be caught or declared
    }
}
```

---

## ✅ 3. **Unchecked Exceptions**

- **Not checked at compile-time**
    
- **Runtime exceptions** — you may handle them, but not required
    
- Usually result from **programming errors**
    

### 🧾 Examples:

- `NullPointerException`
    
- `ArithmeticException`
    
- `ArrayIndexOutOfBoundsException`
    
- `IllegalArgumentException`
    

### ✅ Example:

```java
public class UncheckedExample {
    public static void main(String[] args) {
        int x = 5 / 0; // ArithmeticException
    }
}
```

---

## 🧠 Summary Table

|Feature|Checked Exceptions|Unchecked Exceptions|
|---|---|---|
|Subclass of|`Exception`|`RuntimeException`|
|Checked by compiler?|✅ Yes|❌ No|
|Must be caught/thrown?|✅ Yes|❌ No|
|Typical causes|External issues (files, DB)|Programming errors (nulls)|
|Examples|`IOException`, `SQLException`|`NullPointerException`, `ArithmeticException`|

---

## 🧩 Real-World Use Case

|Case|Type of Exception|Example|
|---|---|---|
|Reading a file|Checked|`FileNotFoundException`|
|Connecting to a database|Checked|`SQLException`|
|Dividing by zero|Unchecked|`ArithmeticException`|
|Using a null object|Unchecked|`NullPointerException`|

---

## 📌 Visual Hierarchy:

```
Throwable
├── Error (unchecked)
│   ├── OutOfMemoryError
│   └── StackOverflowError
└── Exception
    ├── IOException       ← Checked
    ├── SQLException      ← Checked
    └── RuntimeException  ← Unchecked
        ├── NullPointerException
        ├── ArithmeticException
        └── IndexOutOfBoundsException
```

---

Let me know if you want a cheat sheet, quiz questions, or real project examples using checked and unchecked exceptions!