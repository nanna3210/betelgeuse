---
notion_page_id: 3f5db6aa-17a8-819c-8a69-e12c4cd622cb
---
Great question! Let's break this down clearly because the **behavior is different** for **`default` methods** and **`static` methods** when there’s a **conflict** between two interfaces.

---

## ✅ Scenario: Two Interfaces with Same Method Signature

### Suppose:

```java
interface A {
    default void greet() {
        System.out.println("Hello from A");
    }

    static void sayHello() {
        System.out.println("Static hello from A");
    }
}

interface B {
    default void greet() {
        System.out.println("Hello from B");
    }

    static void sayHello() {
        System.out.println("Static hello from B");
    }
}
```

---

### And you implement both:

```java
public class MyClass implements A, B {
    // What happens now?
}
```

---

## 🔹 1. **Conflict with `default` methods — must be overridden**

When **two interfaces have the same `default` method**, the compiler will throw an error **unless you override the method** in your class.

### ❌ Compilation Error:

```java
public class MyClass implements A, B {
    // Error: Duplicate default methods named greet
}
```

### ✅ You MUST override:

```java
public class MyClass implements A, B {
    @Override
    public void greet() {
        // Resolve ambiguity explicitly
        A.super.greet(); // or B.super.greet();
    }
}
```

---

## 🔹 2. **Static methods do NOT conflict — they are not inherited**

- **Static methods in interfaces are not inherited** into the implementing class.
    
- So even if `A` and `B` have the same `static` method signature, **no override is required** and **no conflict occurs**.
    

### Example:

```java
public class MyClass implements A, B {
    // No need to override sayHello()
}
```

### Accessing static methods:

```java
A.sayHello(); // prints: Static hello from A
B.sayHello(); // prints: Static hello from B
```

---

## 🔍 Summary Table:

|Method Type|Conflict?|Action Needed|
|---|---|---|
|`default` method|✅ Yes|Must override in implementing class|
|`static` method|❌ No|No conflict; accessed via interface name|

---

## 🧠 Key Rules:

- `default` methods **can conflict**, and **you must resolve them**
    
- `static` methods **cannot conflict**, because they are **not inherited**
    
- You call interface static methods via the **interface name**, not via object or class
    

---

Let me know if you want to see an example using abstract classes with interfaces or multiple inheritance edge cases!