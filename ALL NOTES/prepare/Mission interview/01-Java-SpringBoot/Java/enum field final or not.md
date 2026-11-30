---
notion_page_id: 3f5db6aa-17a8-8104-9970-db479ac4e4d2
---
✅ **Great observation!**  
In the case of enums in Java, the field **can** be either:

- `private String hexCode;` — mutable (you could change it later — **not recommended**)
    
- `private final String hexCode;` — immutable (value set once during construction — **recommended** ✅)
    

---

## 🔒 Why `final` is better?

Because:

- Enum constants are **meant to be constant, singleton-like objects**.
    
- Their state should not change after construction.
    
- Making the field `final` enforces **immutability**, which is safer and cleaner.
    

---

### 🔍 Example with `final` (Best Practice):

```java
enum Color {
    RED("#FF0000"),
    GREEN("#00FF00"),
    BLUE("#0000FF");

    private final String hexCode;

    Color(String hexCode) {
        this.hexCode = hexCode;
    }

    public String getHexCode() {
        return hexCode;
    }
}
```

This ensures:

- Each `Color` has a fixed hex code.
    
- No one can accidentally modify it later.
    

---

### ❌ Avoid this:

```java
private String hexCode;  // not final
```

Unless you **intentionally want mutable state** (which is rare and discouraged in enums).

---

### ✅ Conclusion:

Always prefer:

```java
private final Type field;
```

for enum fields — to keep them truly **constant, safe, and immutable**. Let me know if you’d like an example with behavior or comparison to static constants.