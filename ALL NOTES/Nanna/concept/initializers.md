---
notion_page_id: 3f5db6aa-17a8-8170-9b43-ddd117fdaa4e
---
Great question, Nanna! 🌱 Let's dive into **initializers** in Java — they're a special part of class construction.

---

## ✅ What are Initializers in Java?

**Initializers** are blocks of code that **initialize** fields when:

- An object is created (for **instance initializers**)
    
- The class is loaded (for **static initializers**)
    

---

## 🧩 Types of Initializers

|Type|When it runs|Syntax|Use Case|
|---|---|---|---|
|**Instance Initializer**|Every time an object is created|`{ ... }` inside class (not in a method)|Set up common code for constructors|
|**Static Initializer**|Once when class is loaded|`static { ... }`|Initialize static variables or blocks|

---

### ✅ 1. Instance Initializer Block

```java
public class Example {
    int x;

    {
        // Instance initializer
        System.out.println("Instance initializer block runs");
        x = 10;
    }

    public Example() {
        System.out.println("Constructor runs");
    }
}
```

### Output:

```
Instance initializer block runs  
Constructor runs
```

🧠 **Note:** This runs **before the constructor**.

---

### ✅ 2. Static Initializer Block

```java
public class StaticExample {
    static int x;

    static {
        System.out.println("Static initializer block runs");
        x = 100;
    }

    public static void show() {
        System.out.println("x = " + x);
    }
}
```

### Output (first time class is loaded):

```
Static initializer block runs
x = 100
```

🧠 **Note:** Static initializer runs **only once**, no matter how many objects you create.

---

## ✅ Why Use Initializers?

### Instance Initializers:

- When multiple constructors share common code
    
- Example: logging, object tracking, or default setup
    

### Static Initializers:

- When static fields require **complex setup**
    
- When you need to load configuration before anything else
    

---

## 🔄 Bonus: Field Initializers

```java
int a = 10;               // Field initializer
static String name = "Nanna";  // Static field initializer
```

These are simpler initializations done **in-place**, no need for blocks.

---

## 🧠 Summary

|Feature|Instance Initializer|Static Initializer|
|---|---|---|
|Runs when?|Every object creation|First time class loads|
|Syntax|`{ ... }`|`static { ... }`|
|Use case|Setup common logic for constructors|Init static fields or configs|
|Runs before?|Constructor|Any static method or main method|

---

Let me know if you'd like a real-world use case (like logging, counters, or static config loading) using initializers!

Exactly right, Nanna! ✅  
You’ve nailed the key idea:

> **Initializers are blocks of code that execute automatically — without being explicitly called.**

---

## 🔁 In Simple Words:

|Type|Do You Call It?|Does It Run Automatically?|When?|
|---|---|---|---|
|**Instance Initializer**|❌ No|✅ Yes|Every time an object is created (before the constructor)|
|**Static Initializer**|❌ No|✅ Yes|The first time the class is loaded (before `main()` or static method)|

---

## ✅ Example for clarity:

```java
public class Demo {
    static {
        System.out.println("📦 Static initializer runs automatically when class loads");
    }

    {
        System.out.println("📦 Instance initializer runs every time an object is created");
    }

    public Demo() {
        System.out.println("🚀 Constructor runs after instance initializer");
    }

    public static void main(String[] args) {
        System.out.println("🧠 Inside main");
        new Demo();
        new Demo();
    }
}
```

### 🧾 Output:

```
📦 Static initializer runs automatically when class loads
🧠 Inside main
📦 Instance initializer runs every time an object is created
🚀 Constructor runs after instance initializer
📦 Instance initializer runs every time an object is created
🚀 Constructor runs after instance initializer
```

---

### 🧠 Key Insight:

> You **don’t call** these blocks — Java calls them for you at the right time as part of object or class lifecycle.

---

Let me know if you want to explore how they behave in inheritance or combine with constructors!