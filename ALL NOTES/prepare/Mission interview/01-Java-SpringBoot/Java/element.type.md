---
notion_page_id: 3f5db6aa-17a8-81ea-9781-cb94be8cb181
---
Great question, Nanna 🙌 — you're diving into core Java annotation concepts now.

---

## ✅ What does `@Target(ElementType.TYPE)` mean?

### It tells Java **where** your annotation is allowed to be used.

---

### 🔹 `ElementType.TYPE` means:

> Your annotation can be used on **types**:

- `class`
    
- `interface`
    
- `enum`
    
- `record` (since Java 14)
    

---

### 🧠 Example:

```java
@Target(ElementType.TYPE)
public @interface Role {
    String value();
}
```

### You can now use `@Role` on:

```java
@Role("ADMIN")  // ✅ Valid
public class User {}

@Role("SERVICE")  // ✅ Valid
public interface MyService {}

@Role("ENUM")  // ✅ Valid
public enum RoleType {}
```

---

### ❌ Invalid usage:

You **cannot** use `@Role` on methods, fields, parameters, etc.

```java
@Role("INVALID")
public void doSomething() {}  // ❌ Error: Not allowed on methods
```

---

## ✅ Other Common `ElementType` values

|ElementType|Can annotate...|
|---|---|
|`TYPE`|class, interface, enum, record|
|`METHOD`|methods|
|`FIELD`|class fields / member variables|
|`PARAMETER`|method parameters|
|`CONSTRUCTOR`|constructors|
|`LOCAL_VARIABLE`|local variables|
|`ANNOTATION_TYPE`|another annotation (meta-annotation)|
|`TYPE_USE`|any type usage (Java 8+)|

---

### ✅ Summary

```java
@Target(ElementType.TYPE)
```

Means: this annotation can be placed on **classes**, **interfaces**, **enums**, etc.

Let me know if you want to apply annotations to methods or fields too — I can show how with multiple targets.