---
notion_page_id: 3f5db6aa-17a8-8172-839c-f1e209d5c2cc
---
Absolutely, Nanna! Let's go through a **clear example** where:

1. An interface has a `default` method.
    
2. A class implements the interface.
    
3. The class **overrides** the default method.
    

---

## ✅ Example: Interface with Default Method & Overridden in Class

### 🔹 Step 1: Define an interface with a `default` method

```java
interface Greetable {
    default void greet() {
        System.out.println("Hello from the interface");
    }
}
```

---

### 🔹 Step 2: Implementing class overrides the default method

```java
class Person implements Greetable {
    @Override
    public void greet() {
        System.out.println("Hello from the Person class");
    }
}
```

---

### 🔹 Step 3: Run it in `main()`

```java
public class Main {
    public static void main(String[] args) {
        Greetable g = new Person(); // interface reference
        g.greet(); // Output: Hello from the Person class
    }
}
```

---

## 🧠 What’s Happening?

- `Greetable` defines a default method `greet()`.
    
- `Person` overrides that method.
    
- So when you call `g.greet()`, the **class’s version is used**, not the interface default.
    

---

## ✅ Output:

```
Hello from the Person class
```

---

## 🧾 Bonus: What if you **don’t** override?

If `Person` didn’t override the method:

```java
class Person implements Greetable {
    // no override
}
```

Then the output would be:

```
Hello from the interface
```

Because the **default implementation from the interface** would be used.

---

Let me know if you'd like to see how multiple interfaces with default methods behave (like with conflicts)!