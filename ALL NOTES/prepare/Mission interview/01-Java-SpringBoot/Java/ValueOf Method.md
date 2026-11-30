---
notion_page_id: 3f5db6aa-17a8-8166-89ad-fc060686cc3e
---
Great question!

### ✅ `valueOf()` in Java Enums

The `valueOf()` method is used to **convert a string** to the corresponding **enum constant**.

---

### ✅ Syntax:

```java
EnumType.valueOf("CONSTANT_NAME")
```

- Must match the **exact enum constant name** (`case-sensitive`).
    
- Returns the **enum constant** of the specified name.
    

---

### ✅ Example:

Given this enum:

```java
public enum Status {
    SUCCESS,
    FAILURE,
    PENDING
}
```

You can use `valueOf()` like this:

```java
public class Main {
    public static void main(String[] args) {
        Status status = Status.valueOf("SUCCESS");
        System.out.println(status);           // SUCCESS
        System.out.println(status.ordinal()); // 0
    }
}
```

---

### ⚠️ If the string doesn't match:

```java
Status s = Status.valueOf("success"); // ❌ Throws IllegalArgumentException
```

> Enums are **case-sensitive**, so `"success"` is invalid — must be `"SUCCESS"`.

---

### ✅ To avoid errors — use safe lookup:

```java
public static Status safeValueOf(String name) {
    try {
        return Status.valueOf(name.toUpperCase());
    } catch (IllegalArgumentException e) {
        return null; // or a default value like Status.PENDING
    }
}
```

---

### 🧠 Tip:

If you want to convert from **ordinal or custom field**, don't use `valueOf()` — instead iterate over `Status.values()` or use a map.

Would you like a helper method to convert from a string or ordinal safely?