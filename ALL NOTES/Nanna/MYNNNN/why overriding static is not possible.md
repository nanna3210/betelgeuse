---
notion_page_id: 3f5db6aa-17a8-813f-914c-f7d0af5bd9a3
---
Great! Let's walk through a **clear example** using `Animal`, `Dog`, and `Cat` — to understand **why overriding static methods doesn't work** (and what the problem would be if Java allowed it).

---

## ❓ Goal:

What happens if you try to override a static method in subclasses like `Dog` and `Cat`?

---

### 🔁 Let’s define a static method in the parent class:

```java
class Animal {
    static void speak() {
        System.out.println("Animal speaks");
    }
}
```

### 🐶 Subclass tries to "override":

```java
class Dog extends Animal {
    static void speak() {
        System.out.println("Dog barks");
    }
}

class Cat extends Animal {
    static void speak() {
        System.out.println("Cat meows");
    }
}
```

---

### 🧪 Test Code:

```java
public class Main {
    public static void main(String[] args) {
        Animal a1 = new Dog();
        Animal a2 = new Cat();

        a1.speak();  // What happens?
        a2.speak();  // What happens?
    }
}
```

---

### ❌ Output:

```
Animal speaks
Animal speaks
```

---

### 🤯 Why not `Dog barks` or `Cat meows`?

Because:

> Static methods are **resolved at compile time** based on the **reference type**, not the object.

In this case:

```java
Animal a1 = new Dog(); // reference type: Animal
a1.speak();            // calls Animal.speak(), not Dog.speak()
```

So even though the actual object is `Dog`, the **static method is not truly overridden**.

---

### ⚠️ **What would go wrong if overriding was allowed?**

If Java allowed overriding static methods:

- You’d expect **polymorphic behavior**, like with instance methods.
    
- But static methods are bound to **class**, not object.
    
- So behavior would be **confusing**, **inconsistent**, and **unpredictable**.
    

---

### ✅ Correct approach using **instance methods**:

If you want polymorphic behavior, **use instance methods**:

```java
class Animal {
    void speak() {
        System.out.println("Animal speaks");
    }
}

class Dog extends Animal {
    @Override
    void speak() {
        System.out.println("Dog barks");
    }
}

class Cat extends Animal {
    @Override
    void speak() {
        System.out.println("Cat meows");
    }
}
```

### 👇 Then:

```java
Animal a1 = new Dog();
Animal a2 = new Cat();

a1.speak(); // ✅ Dog barks
a2.speak(); // ✅ Cat meows
```

---

## 🧾 Summary:

|Feature|Static Method (`speak`)|Instance Method (`speak`)|
|---|---|---|
|Bound to|Class|Object (runtime)|
|Polymorphic behavior|❌ No|✅ Yes|
|Can override?|❌ Hidden, not overridden|✅ Overridden|
|Resolved at|Compile time|Runtime|

---

Let me know if you want to see how Java internally treats this (like how the bytecode handles static vs instance method dispatch).