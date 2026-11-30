---
notion_page_id: 3f5db6aa-17a8-816c-9f07-dcd994481b26
---
Great question 👌

If the problem is:

> **“I want to add new responsibilities/behaviors to an existing object dynamically (instead of by modifying its code or using inheritance)”**

👉 The design pattern you should use is the **Decorator Pattern**.

---

### 🔹 Why Not Just Inheritance?

- With inheritance, you’d have to create multiple subclasses for every new combination of features.
    
- That quickly becomes unmanageable (“class explosion”).
    

---

### 🔹 How Decorator Solves It

- The **Decorator** wraps an existing object.
    
- It **implements the same interface** as the object it decorates.
    
- It can **add new behavior** before or after delegating the call to the original object.
    

---

### 🔹 Example (Java I/O is full of decorators!)

```java
InputStream input = new FileInputStream("data.txt");

// Add buffering (new responsibility)
InputStream buffered = new BufferedInputStream(input);

// Add compression (another responsibility)
InputStream gzip = new GZIPInputStream(buffered);
```

Here:

- `FileInputStream` = core object
    
- `BufferedInputStream` = decorator that adds buffering
    
- `GZIPInputStream` = decorator that adds decompression
    

Each **wraps** the other without changing the original classes.

---

### 🔹 UML Sketch

```
Component (interface)
   ↑
ConcreteComponent (original object)
   ↑
Decorator (abstract wrapper)
   ↑
ConcreteDecorator (adds new behavior)
```

---

✅ So the answer:  
Use the **Decorator Pattern** when you want to add new responsibilities **at runtime, flexibly, without subclassing**.

---

Would you like me to also show you a **custom non-I/O example** (like decorating a basic `Notifier` with Email, SMS, Slack notifications)? That usually makes the idea click better.