---
notion_page_id: 3f5db6aa-17a8-8149-9307-d96d69bed0b1
---
Great follow-up, Nanna! Let’s clarify this.

---

## 🔍 **What does "All methods are abstract by default (until Java 8+)" mean?**

Before Java 8, **interfaces in Java could only contain:**

- **Abstract methods** (implicitly `public abstract`)
    
- **Constants** (`public static final` fields)
    

You could not provide any **method body** in an interface.

---

## ✅ **What changed in Java 8+?**

### Java 8 introduced:

### 🔸 1. `**default methods**` – with body in interfaces

> Allows you to define method logic inside an interface using the `default` keyword.

```java
interface MyInterface {
    default void greet() {
        System.out.println("Hello from default method");
    }
}
```

- These are **not abstract**.
    
- They allow **code reuse** in interfaces.
    

---

### 🔸 2. `**static methods**` – with body in interfaces

```java
interface MyInterface {
    static void info() {
        System.out.println("Static method inside interface");
    }
}
```

- Can be called using the interface name: `MyInterface.info();`
    
- Not inherited by implementing classes.
    

---

## ✅ Java 9 added even more:

### 🔸 3. `**private methods**` inside interfaces (helper methods)

```java
interface MyInterface {
    private void helper() {
        System.out.println("Private helper inside interface");
    }

    default void greet() {
        helper();  // ✅ can use private method
        System.out.println("Greeting...");
    }
}
```

---

## 🧾 Summary Table

|Feature|Before Java 8|Java 8+|Java 9+|
|---|---|---|---|
|Abstract methods|✅ Yes|✅ Yes|✅ Yes|
|Default methods|❌ No|✅ Yes|✅ Yes|
|Static methods|❌ No|✅ Yes|✅ Yes|
|Private methods|❌ No|❌ No|✅ Yes|

---

## 🤔 Why was this needed?

To support **interface evolution** without breaking existing implementations.

> Example: Java 8 added `default` methods like `forEach()` in `Iterable`  
> so old classes like `ArrayList` didn’t break but still got new behavior.

---

Let me know if you'd like a real-world example where `default` methods help with backward compatibility!