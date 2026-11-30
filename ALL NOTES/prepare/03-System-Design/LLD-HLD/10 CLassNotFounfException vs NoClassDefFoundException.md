---
notion_page_id: 3f5db6aa-17a8-810c-a7ab-e99084a7b229
---

Great question 👍 Let’s break this down carefully — because **`ClassNotFoundException`** and **`NoClassDefFoundError`** are similar-sounding but happen in very different scenarios.

---

### 🔹 1. **`ClassNotFoundException`**

- **Type:** _Checked Exception_ (subclass of `Exception`).
    
- **When it happens:**  
    It occurs **at runtime when a class is explicitly requested but the JVM cannot find it on the classpath.**  
    Example cases:
    
    - Using `Class.forName("com.example.SomeClass")` but `SomeClass` isn’t on the classpath.
        
    - JDBC drivers (old style) often trigger this if the driver jar is missing.
        

👉 You **must handle or declare** this exception since it’s checked.

**Example:**

```java
try {
    Class.forName("com.mysql.jdbc.Driver"); // throws ClassNotFoundException if not found
} catch (ClassNotFoundException e) {
    e.printStackTrace();
}
```

---

### 🔹 2. **`NoClassDefFoundError`**

- **Type:** _Error_ (subclass of `LinkageError`).
    
- **When it happens:**  
    It occurs when a class was **present during compilation** but **is missing during runtime** (JVM tries to load it but fails).
    

👉 It usually means: _“You compiled with it, but now JVM can’t find it at execution.”_

**Example:**

```java
public class Test {
    public static void main(String[] args) {
        MissingClass obj = new MissingClass(); // Compiles fine if MissingClass exists
    }
}
```

- If `MissingClass.class` is **deleted** from classpath at runtime → `NoClassDefFoundError`.
    

---

### 🔑 Key Differences:

|Aspect|`ClassNotFoundException`|`NoClassDefFoundError`|
|---|---|---|
|Type|Checked Exception|Error|
|Cause|Trying to load a class dynamically (reflection) but not found|Class available at compile-time but missing at runtime|
|Handling|Must be caught or declared (`throws`)|Usually indicates serious problem → should not normally be caught|
|Example|`Class.forName("SomeClass")` fails|Referencing `SomeClass` at runtime but JVM can’t load it|

---

✅ So in short:

- **`ClassNotFoundException` → You asked for a class (reflection), JVM couldn’t find it.**
    
- **`NoClassDefFoundError` → You compiled with a class, but JVM can’t load it now.**
    

---

Would you like me to **make a small runnable demo project** where we deliberately trigger both so you can actually see them inside IntelliJ?