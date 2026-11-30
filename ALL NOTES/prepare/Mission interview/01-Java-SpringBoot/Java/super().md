---
notion_page_id: 3f5db6aa-17a8-81d7-b5b9-ce58fb74c9ce
---
Sure! Here's a clear example where the **parent class has three constructors**, and the **child class calls `super(...)` with two parameters** to invoke the correct constructor.

---

## ✅ Example

### 👨‍👦 Parent Class with 3 Constructors

```java
class Parent {
    Parent() {
        System.out.println("Parent: No-arg constructor");
    }

    Parent(String name) {
        System.out.println("Parent: One-arg constructor - " + name);
    }

    Parent(String name, int age) {
        System.out.println("Parent: Two-arg constructor - Name: " + name + ", Age: " + age);
    }
}
```

---

### 🧒 Child Class Calling `super(String, int)`

```java
class Child extends Parent {
    Child() {
        super("Nanna", 25);  // 👈 This calls the 2-arg constructor of Parent
        System.out.println("Child: Constructor");
    }
}
```

---

### 🚀 Main Method

```java
public class Main {
    public static void main(String[] args) {
        Child c = new Child();
    }
}
```

---

### ✅ Output:

```
Parent: Two-arg constructor - Name: Nanna, Age: 25
Child: Constructor
```

---

## 🧠 What's happening:

1. `new Child()` is called.
    
2. The `Child()` constructor calls `super("Nanna", 25)`.
    
3. That matches this constructor in `Parent`:
    
    ```java
    Parent(String name, int age)
    ```
    
4. Then, the child constructor continues execution.
    

---

Let me know if you'd like an example where **each child constructor picks a different parent constructor** (constructor overloading + chaining)!