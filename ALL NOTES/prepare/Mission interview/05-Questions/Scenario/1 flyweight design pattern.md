---
notion_page_id: 3f5db6aa-17a8-812e-8ebe-c0913abf27c7
---
Perfect 👍 Let’s clean it up and make it crystal clear so you can explain it confidently to others.

---

# 🪶 Flyweight Design Pattern (Clean Explanation)

## 🔹 The Problem

- In some applications, we need to create **a very large number of objects**.
    
- Each object consumes memory, and if objects are too many, the system may run out of memory.
    
- This problem is more serious in **resource-constrained environments** like **mobile devices** and **embedded systems**.
    

**Example (Paint app on mobile):**

- A user can draw many shapes: **circles, squares, triangles**.
    
- If we create **a new Circle object for each drawing**, memory usage will grow rapidly.
    
- With thousands of shapes, the app may crash due to memory shortage.
    

---

## 🔹 The Solution: Flyweight Pattern

The **Flyweight Pattern** reduces memory usage by **reusing objects** instead of creating new ones.

- Keep a **cache (object pool)** of already-created objects.
    
- When you need an object:
    
    - If it already exists in the cache → reuse it.
        
    - If not → create it, store it in the cache, then reuse it later.
        

---

## 🔹 Key Idea: Intrinsic vs Extrinsic State

To make reuse possible, we separate **what is shared** and **what changes**:

- **Intrinsic state (shareable inside the object):**
    
    - Same across many objects.
        
    - Stored in the flyweight object.
        
    - Example: shape type ("Circle") and its drawing logic.
        
- **Extrinsic state (passed from outside each time):**
    
    - Changes for each usage.
        
    - Provided by the client when calling the object.
        
    - Example: position (`x`, `y`), color, size.
        

---

## 🔹 Example (Paint App with Flyweight)

### Without Flyweight:

```java
for (int i = 0; i < 10000; i++) {
    Circle circle = new Circle("red", x[i], y[i], radius[i]);
    circle.draw();
}
```

👉 **10,000 Circle objects** in memory!

---

### With Flyweight:

```java
// Flyweight factory ensures only ONE Circle per color
Circle redCircle = CircleFactory.getCircle("red");

for (int i = 0; i < 10000; i++) {
    // Pass extrinsic state (x, y, radius)
    redCircle.draw(x[i], y[i], radius[i]);
}
```

👉 **Only 1 Circle object** reused 10,000 times.

---

## 🔹 Real-World Examples

1. **Java String Pool**
    
    ```java
    String s1 = "hello";
    String s2 = "hello";
    System.out.println(s1 == s2); // true (same object reused)
    ```
    
2. **Java Integer Caching**
    
    ```java
    Integer i1 = 100;
    Integer i2 = 100;
    System.out.println(i1 == i2); // true (cached between -128 and 127)
    ```
    
3. **Games / Graphics Engines**
    
    - Trees, cars, bullets, characters → reuse **one object per type**, just vary position/size.
        

---

## ✅ Recap (How to Explain Simply)

- **Flyweight is used when we need many similar objects.**
    
- Instead of creating new objects each time, we **reuse shared objects**.
    
- We **separate intrinsic state (shared)** and **extrinsic state (different each time)**.
    
- This saves a lot of memory and improves performance.
    

---

👉 If you want, I can also draw you a **simple UML diagram** (Factory → Flyweight → Client) for this paint app example so you’ll have both words and visuals to explain. Would you like that?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

