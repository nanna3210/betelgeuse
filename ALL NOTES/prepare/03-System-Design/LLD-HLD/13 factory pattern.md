---
notion_page_id: 3f5db6aa-17a8-81ab-af82-ef84f23c91aa
---
Great question 👍 Let’s break down the **Factory Pattern** in the simplest way:

---

### 🔹 **Simple Definition**

The **Factory Pattern** is a **creational design pattern** that provides an interface (a method or class) to create objects **without exposing the creation logic** to the client.  
👉 In other words, instead of calling `new` directly everywhere, you delegate object creation to a "factory" method/class.

---

### 🔹 **Objective (Goal)**

- To **centralize object creation** logic.
    
- To provide a **common place** to decide which object (of many possible types) to create.
    
- To make code **flexible and loosely coupled** (client doesn’t need to know the exact class name).
    

---

### 🔹 **Cause (Why it exists)**

- In real-world apps, the client may not know **which exact class** to instantiate at runtime.
    
- Object creation logic can be **complex** (e.g., setting defaults, dependencies, validations).
    
- Directly using `new` everywhere makes code **tightly coupled** → hard to change, extend, or test.
    

---

### 🔹 **Why Needed**

1. **Encapsulation of object creation** → hides the complexity of `new`.
    
2. **Loose coupling** → client depends on an interface, not concrete classes.
    
3. **Flexibility** → easily extendable when new object types are added.
    
4. **Reusability** → factory can be reused across multiple clients.
    

---

### 🔹 **Example**

Imagine we need different `Shape` objects (`Circle`, `Square`, `Triangle`).

Without Factory:

```java
Shape s1 = new Circle();
Shape s2 = new Square();
```

With Factory:

```java
Shape shape1 = ShapeFactory.getShape("CIRCLE");
Shape shape2 = ShapeFactory.getShape("SQUARE");
```

👉 Here, the **factory decides** which object to create.

---

✅ **One-Liner Definition**:  
The Factory Pattern is used **to create objects without exposing the creation logic to the client**, by letting a factory method handle the instantiation.

---

Do you want me to also explain **difference between Simple Factory, Factory Method, and Abstract Factory**? That’s usually where people get confused.