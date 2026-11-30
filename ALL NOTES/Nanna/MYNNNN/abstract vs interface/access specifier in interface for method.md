---
notion_page_id: 3f5db6aa-17a8-8126-b60f-f0caf33cc09a
---
Great question! The allowed **access specifiers for methods in interfaces** evolved significantly across Java versions — especially from **Java 7 to Java 9**. Here's a clear breakdown:

---

### ✅ **Java 7:**

- **Only `public abstract` methods** are allowed (even if you don't write `public abstract`, it's implied).
    

#### Example:

```java
interface MyInterface {
    void doSomething(); // implicitly public and abstract
}
```

|Modifier|Allowed?|Notes|
|---|---|---|
|`public`|✅|Required (implicitly if omitted)|
|`abstract`|✅|Also implied|
|`private`|❌|Not allowed|
|`protected`|❌|Not allowed|
|`static`|❌|Not allowed|
|`default`|❌|Not allowed|

---

### ✅ **Java 8:**

Java 8 introduced **`default`** and **`static`** methods in interfaces.

#### Example:

```java
interface MyInterface {
    void doSomething(); // public abstract by default

    default void defaultMethod() {
        System.out.println("Default method");
    }

    static void staticMethod() {
        System.out.println("Static method");
    }
}
```

|Modifier|Allowed?|Notes|
|---|---|---|
|`public`|✅|Still required or implied|
|`abstract`|✅|Still valid (for traditional methods)|
|`default`|✅|New in Java 8|
|`static`|✅|New in Java 8|
|`private`|❌|Not allowed yet|
|`protected`|❌|Not allowed|

---

### ✅ **Java 9:**

Java 9 introduced **`private` methods** in interfaces — both instance and static.

#### Example:

```java
interface MyInterface {
    private void helper() {
        System.out.println("Private instance method");
    }

    private static void staticHelper() {
        System.out.println("Private static method");
    }

    default void defaultMethod() {
        helper(); // calling private method
    }

    static void staticMethod() {
        staticHelper(); // calling private static method
    }
}
```

|Modifier|Allowed?|Notes|
|---|---|---|
|`public`|✅|Default for interface methods|
|`abstract`|✅|Still valid|
|`default`|✅|Supported|
|`static`|✅|Supported|
|`private`|✅|New in Java 9|
|`private static`|✅|New in Java 9|
|`protected`|❌|Still **not** allowed|

---

### 🔍 Summary Table:

|Version|`public`|`abstract`|`default`|`static`|`private`|`protected`|
|---|---|---|---|---|---|---|
|Java 7|✅|✅|❌|❌|❌|❌|
|Java 8|✅|✅|✅|✅|❌|❌|
|Java 9+|✅|✅|✅|✅|✅|❌|

Let me know if you'd like code examples for each or use cases where these new modifiers are helpful!