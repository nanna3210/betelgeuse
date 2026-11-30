---
notion_page_id: 3f5db6aa-17a8-8132-ae35-d019d0aa0673
---
You're absolutely right — and your **observation is spot on**.

Your code is giving a **compilation error** because you're trying to use `@Override` on a **static method**, which is **not allowed** in Java.

---

## 🛑 Problem:

```java
@Override
static void makeSound() {
    System.out.println("MEAOW");
}
```

### ❌ Why it's wrong:

- `@Override` is only valid for **instance methods** that **override a superclass method**.
    
- **Static methods** **cannot be overridden**, they can only be **hidden**.
    
- So the compiler says:
    
    ```
    Error: method does not override or implement a method from a supertype
    ```
    

---

## ✅ Fix:

Just **remove the `@Override` annotation**:

```java
public class Cat extends Animal {
    static void makeSound() {
        System.out.println("MEAOW");
    }
}
```

This will **work fine** — you're now **hiding** the `makeSound()` method from the superclass, not overriding it.

---

## 🔍 What Happens When You Run This?

```java
public class Main {
    public static void main(String[] args) {
        Animal a = new Cat();
        a.makeSound();  // Output: The animal Is Making sound
    }
}
```

### ❗ Explanation:

Even though `a` refers to a `Cat`, the method called is `Animal.makeSound()` — because:

> Static methods are resolved by the **reference type**, not the object type.

---

## ✅ Corrected and Complete Version:

```java
public class Animal {
    static void makeSound() {
        System.out.println("The animal Is Making sound");
    }
}

public class Cat extends Animal {
    static void makeSound() {
        System.out.println("MEAOW");
    }
}

public class Main {
    public static void main(String[] args) {
        Animal a = new Cat();
        a.makeSound();  // Output: The animal Is Making sound
    }
}
```

---

Let me know if you'd like to see the same example with **instance methods**, where overriding and polymorphism do work!