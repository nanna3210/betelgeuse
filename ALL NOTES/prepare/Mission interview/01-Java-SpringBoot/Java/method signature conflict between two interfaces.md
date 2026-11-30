---
notion_page_id: 3f5db6aa-17a8-819e-b290-dbe8a20847a2
---

Great question! You're now exploring a **method signature conflict** between two interfaces — **`Cat`** and **`Dog`** — where both have methods named `getHello()`, but with **different return types**.

Let’s walk through it clearly.

---

### 🐾 Your Scenario

```java
interface Cat {
    public String getHello();  // returns String
}

interface Dog {
    public boolean getHello(); // returns boolean
}

public class Pet implements Cat, Dog {
    // ???
}
```

---

## ❌ This Will Not Compile

Java does **not allow a class to implement two interfaces** that contain **methods with the same name and parameters** but **different return types**.

This is because **Java resolves method calls by name and parameter types**, **not by return type**.

---

### 🔴 Compilation Error:

> **"types Cat and Dog are incompatible; class Pet inherits unrelated defaults for getHello() from types Cat and Dog"**

---

## 🧠 Why This Happens:

- Both interfaces define a method: `getHello()`
    
- Both have the **same method signature** except **different return types**
    
- Java cannot decide which return type to use when `Pet` is called
    

---

## ✅ Solution Options:

### Option 1: **Redesign one or both interfaces**

- Rename one of the methods (e.g., `getHelloMessage()` and `isHello()`)
    

```java
interface Cat {
    String getHello(); // okay
}

interface Dog {
    boolean isHello(); // renamed to avoid conflict
}
```

### Option 2: **Use composition instead of multiple inheritance**

```java
class Pet {
    private Cat cat;
    private Dog dog;

    public Pet(Cat cat, Dog dog) {
        this.cat = cat;
        this.dog = dog;
    }

    public String getHelloFromCat() {
        return cat.getHello();
    }

    public boolean getHelloFromDog() {
        return dog.getHello();
    }
}
```

---

## 🧠 Final Rule:

> You **cannot implement two interfaces** in Java where methods **have the same signature but different return types.** The class will fail to compile due to ambiguity.

---

Let me know if you want a refactored working example of this!