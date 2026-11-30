---
notion_page_id: 3f5db6aa-17a8-8191-b7e8-ef5f7feb0a83
---
Yes, absolutely! ✅  
**Enums in Java _do have_ private constructors by default** — and you **can define them explicitly** too.

---

### 🔍 Key Rule:

- **Enum constructors are always implicitly `private`**, and you **cannot make them `public` or `protected`**.
    

---

### ✅ Example: Enum with a private constructor

```java
enum Color {
    RED("#FF0000"),
    GREEN("#00FF00"),
    BLUE("#0000FF");

    private final String hexCode;

    // ✅ This is private by default, even if you don’t write "private"
    private Color(String hexCode) {
        this.hexCode = hexCode;
    }

    public String getHexCode() {
        return hexCode;
    }
}
```

---

### ❌ Not Allowed:

```java
// This will cause a compile-time error
public enum Color {
    RED, GREEN, BLUE;

    // ❌ Illegal
    public Color() {}  // Error: Enum constructors cannot be public
}
```

---

### 🔍 Why private?

Because:

- Enum constants are **created by the JVM** automatically.
    
- You **can’t create new enum instances** yourself.
    
- This makes enums behave like **singletons for each constant**.
    

---

### ✅ Summary

|Feature|Enum Support|
|---|---|
|Constructor allowed?|✅ Yes|
|Constructor visibility|✅ Only `private` (explicit or implicit)|
|Public constructor?|❌ Not allowed|
|Multiple constructors?|✅ Yes (via overloading)|

---

Let me know if you want an example with **overloaded enum constructors**, or how enums differ from singletons.