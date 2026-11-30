---
notion_page_id: 3f5db6aa-17a8-8156-8197-e161c1bd3744
---
Excellent question, and you're diving deep into Java's **polymorphism**!

Let’s walk through this line:

```java
Parent obj = new Child();
obj.greet();
```

---

### ✅ **Yes, this will call the child’s overridden method.**

Why?

This is an example of **runtime polymorphism** (also called **dynamic method dispatch**) in Java.

---

## 🔍 Breakdown:

### 📌 `Parent obj = new Child();`

- `obj` is a **reference** of type `Parent`.
    
- But it **points to** an object of **type `Child`**.
    
- So:  
    🔹 **Reference type** = `Parent`  
    🔹 **Object type (actual instance)** = `Child`
    

### 📌 `obj.greet();`

- At **compile-time**, Java checks:
    
    - Does `Parent` have a method named `greet()`? ✅ Yes.
        
- At **runtime**, Java looks at:
    
    - What is the **actual object**? → It’s a `Child`
        
    - Has `Child` **overridden** `greet()`? → ✅ Yes
        
    - So it calls `Child`'s version of the method.
        

---

### 🧪 Example:

```java
class Parent {
    void greet() {
        System.out.println("Hello from Parent");
    }
}

class Child extends Parent {
    @Override
    void greet() {
        System.out.println("Hello from Child");
    }
}

public class Main {
    public static void main(String[] args) {
        Parent obj = new Child();  // Parent reference → Child object
        obj.greet();               // Output: Hello from Child
    }
}
```

---

### 🔁 Output:

```
Hello from Child
```

---

## 🔄 So to directly answer your question:

> 🔸 `obj.greet()` — ✅ **calls the child’s overridden method**  
> 🔸 `obj` is a **reference of type `Parent`**  
> 🔸 But it **refers to an object of type `Child`**

---

Let me know if you want to explore what happens with `final`, `static`, or `private` methods in this same pattern!

✅ **Exactly right!**

Your understanding is spot on:

---

### ⚙️ **Compile-Time vs. Runtime in Java (Polymorphism)**

|Stage|What it checks|Based on...|
|---|---|---|
|**Compile-Time**|Checks the **reference type**|e.g., `Parent obj`|
|**Runtime**|Executes based on **object type**|e.g., `new Child()`|

---

### 🧠 In Other Words:

- **At compile-time**, the compiler just verifies:
    
    > “Does the **reference type** (`Parent`) have this method?”
    
- **At runtime**, the JVM asks:
    
    > “What is the **actual object** in memory (`Child`)? If it has overridden the method, use that version.”
    

---

### 🔁 Example Recap:

```java
Parent obj = new Child();  // reference type: Parent, object type: Child
obj.greet();               // compile-time: is greet() in Parent? ✅ Yes
                           // runtime: actual object is Child → call Child's greet()
```

✅ So the method that gets called is based on **actual object**, not reference.

---

### ❗ Bonus: Not true for static methods

```java
class Parent {
    static void greet() {
        System.out.println("Static greet from Parent");
    }
}

class Child extends Parent {
    static void greet() {
        System.out.println("Static greet from Child");
    }
}

public class Main {
    public static void main(String[] args) {
        Parent obj = new Child();
        obj.greet(); // Output: Static greet from Parent
    }
}
```

> 🔸 **Static methods** are resolved at **compile time**, not runtime → based on reference type.

---

Let me know if you want a cheat sheet comparing dynamic vs static binding!

Great question! Let's break it down clearly:

---

## ✅ Why is **method overriding** called **runtime polymorphism**?

### 🔁 Because the method that gets called is determined at **runtime**, not compile-time.

---

### 🧠 First, What is Polymorphism?

> **Polymorphism** = "many forms"  
> In Java, it means the same method name can behave differently depending on the **object type**.

---

### ⚙️ Types of Polymorphism in Java:

|Type|Also called|Resolved at|
|---|---|---|
|**Compile-time**|Method **overloading**|Compile-time|
|**Runtime**|Method **overriding**|Runtime|

---

### 🔍 What happens in **overriding**?

```java
class Animal {
    void sound() {
        System.out.println("Animal sound");
    }
}

class Dog extends Animal {
    @Override
    void sound() {
        System.out.println("Dog barks");
    }
}

public class Main {
    public static void main(String[] args) {
        Animal a = new Dog();  // Parent reference → Child object
        a.sound();             // ? What method is called?
    }
}
```

---

### ✅ Answer:

- At **compile-time**, Java only knows:
    
    ```java
    Animal a;
    a.sound(); // Looks for method in Animal class
    ```
    
- At **runtime**, the object is actually `Dog`, so:
    
    ```java
    Dog's sound() is called
    ```
    

### ▶ Output:

```
Dog barks
```

---

## 🟢 So why is this **runtime polymorphism**?

Because:

- The method call **a.sound()** is resolved to the correct implementation (`Dog`'s `sound()`) **at runtime** based on the actual object type.
    
- Java uses **dynamic method dispatch** to decide which method to call.
    

---

## 🔁 Summary

|Feature|Method Overloading|Method Overriding|
|---|---|---|
|Resolved at|Compile-time|Runtime|
|Based on|Method signature (params)|Actual object type|
|Also called|Compile-time polymorphism|Runtime polymorphism|
|Example|`add(int)` vs `add(double)`|`sound()` in `Animal` vs `Dog`|

---

Let me know if you want to see how Java internally handles this with the method table (vtable)!