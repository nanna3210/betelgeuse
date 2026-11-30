---
notion_page_id: 3f5db6aa-17a8-81a5-ab28-d6b306a8800d
---
Yes, absolutely — you **can call** `s.ordinal()` on any enum constant in Java.

---

### ✅ Example:

```java
Status s = Status.FAILURE;
System.out.println(s.ordinal()); // Output: 1
```

### 🧠 Why it works:

- Every enum constant is an **instance** of the enum type.
    
- The method `ordinal()` is a built-in method from the base `Enum` class, which all enums inherit.
    
- It returns the **zero-based index** of that constant based on its declaration order.
    

---

### 🔁 Example with all values:

```java
for (Status s : Status.values()) {
    System.out.println(s + " => " + s.ordinal());
}
```

If you have:

```java
public enum Status {
    SUCCESS,
    FAILURE,
    PENDING;
}
```

You'll get:

```
SUCCESS => 0
FAILURE => 1
PENDING => 2
```

---

### 🔒 Tip:

- You **should not** persist or rely on `ordinal()` values for database or business logic, because if the enum order changes later, the ordinals will change too — causing unexpected bugs.
    

---

Would you like to map enum values from a file or number using their `ordinal()`?