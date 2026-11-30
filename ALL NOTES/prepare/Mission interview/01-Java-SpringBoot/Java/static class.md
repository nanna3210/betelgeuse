---
notion_page_id: 3f5db6aa-17a8-81d0-9e85-f36fae6f3d2d
---
Correct — **only inner classes can be `static`**, **outer classes cannot be `static`** in Java. Here's why and what it means:

---

### 🔹 1. **Outer Classes Cannot Be `static`**

You **cannot declare a top-level (outer) class as `static`** in Java because `static` means "belongs to the enclosing class", and outer classes are not enclosed within another class.

#### ❌ Invalid:

```java
static class MyClass {
    // Compilation error: modifier 'static' not allowed here
}
```

#### ✅ Valid:

```java
class MyClass {
    // OK, no 'static' on top-level class
}
```

---

### 🔹 2. **Inner Classes Can Be `static`**

When you declare a class inside another class (i.e., a **nested** or **inner** class), you can make it `static`.

#### ✅ Example:

```java
class Outer {
    static class StaticInner {
        void display() {
            System.out.println("Static Inner Class");
        }
    }
}
```

This is called a **static nested class**, and it **does not need an instance of the outer class** to be instantiated.

#### Usage:

```java
Outer.StaticInner obj = new Outer.StaticInner(); // Valid
```

---

### 🔸 Why Outer Class Can't Be Static?

Because `static` applies to class members that belong to an instance-less context. Top-level classes don't exist inside another class, so there's no enclosing class for them to be "static" **within**.

---

### ✅ Summary

|Class Type|Can be `static`?|Notes|
|---|---|---|
|Top-level class|❌ No|Not allowed in Java|
|Inner class|✅ Yes|Becomes a static nested class|

Let me know if you want a diagram or example comparing `static` vs non-static inner classes.