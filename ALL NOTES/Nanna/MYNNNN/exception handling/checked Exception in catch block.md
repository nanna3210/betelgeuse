---
notion_page_id: 3f5db6aa-17a8-8159-8489-d693f7b62926
---
Great question — let's break that confusing statement down **step by step** so it makes complete sense.

---

### ✅ Statement you're asking about:

> If there is **no chance of raising a checked exception** in our code, then we **cannot declare a `catch` block for it**.  
> Doing so causes a **compile-time error**.

---

## 🧠 What does that mean?

Java is **smart enough** to analyze your code and **see if a checked exception can actually occur**.

- If you try to catch a **checked exception** that your code **can’t possibly throw**, the compiler gives an **error**.
    
- Java says: “Why are you catching something that’s impossible to happen?”
    

---

### ❌ Example That Causes a Compile-Time Error

```java
public class Test {
    public static void main(String[] args) {
        try {
            System.out.println("Hello");  // No checked exception here
        } catch (IOException e) {         // ❌ Compile-time error
            System.out.println("Caught IOException");
        }
    }
}
```

### 🧨 Error:

```
error: exception IOException is never thrown in body of corresponding try statement
```

### 🔍 Why?

- `IOException` is a **checked exception**
    
- The `try` block has no code that throws it
    
- So Java says: “You’re trying to catch a checked exception that **cannot occur** — that’s illegal”
    

---

### ✅ Valid Example:

```java
import java.io.*;

public class Test {
    public static void main(String[] args) {
        try {
            FileReader fr = new FileReader("file.txt");  // May throw FileNotFoundException
        } catch (FileNotFoundException e) {              // ✅ OK to catch
            System.out.println("File not found!");
        }
    }
}
```

This compiles fine, because there's a **real possibility** of a checked exception being thrown.

---

### ✅ Summary

|Situation|Allowed?|Why?|
|---|---|---|
|Catching a checked exception when it **can occur**|✅ Yes|Required or optional|
|Catching a checked exception when it **cannot occur**|❌ No|Causes compile-time error — Java avoids unnecessary code|

---

### 🔁 Final Thought:

> Java lets you catch **RuntimeExceptions** anytime (even if they don’t happen),  
> but it won’t let you catch **checked exceptions** unless your code might actually throw them.

Let me know if you want to try a few examples interactively!