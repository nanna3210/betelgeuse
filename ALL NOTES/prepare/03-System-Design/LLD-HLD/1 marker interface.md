---
notion_page_id: 3f5db6aa-17a8-814b-ad1c-cc0322e666a7
---
Good question 👍 Let’s break it down step by step.

### **Marker Interface (aka Tag Interface)**

- A **marker interface** is an interface that has **no methods or fields** in it.
    
- Its purpose is **not behavior**, but **to tag a class with metadata**, so that some part of the system (like JVM, framework, or libraries) can recognize those classes at **runtime** and give them special treatment.
    

---

### **Examples in Java**

1. **`java.io.Serializable`**
    
    - Tells JVM that the object of this class can be serialized.
        
    - JVM/Serialization API checks for this marker at runtime.
        
    
    ```java
    class Employee implements Serializable {
        int id;
        String name;
    }
    ```
    
    Without implementing `Serializable`, writing an object to a stream would fail.
    
2. **`java.lang.Cloneable`**
    
    - Tells JVM that the class supports cloning using `Object.clone()`.
        
    - If you call `clone()` on a class **not implementing Cloneable**, it throws `CloneNotSupportedException`.
        
3. **`java.util.RandomAccess`**
    
    - Marks that a `List` supports fast (constant time) random access.
        
    - E.g., `ArrayList` implements it, but `LinkedList` does not.
        
    - Algorithms (like in Collections framework) check this marker at runtime to optimize performance.
        

---

### **Runtime Capabilities**

Marker interfaces essentially **give runtime capabilities** to classes.

- Example: If a class implements `Serializable`, the JVM **knows at runtime** it can serialize objects of that class.
    
- Similarly, `Cloneable` enables cloning at runtime.
    

---

### **Why Marker Interfaces Instead of Annotations?**

Before Java 5, there were **no annotations**, so marker interfaces were the only way to provide metadata.  
Now, many marker interfaces could be replaced with annotations (e.g., `@FunctionalInterface`), but old ones are still heavily used for **backward compatibility**.

---

✅ **Summary**

- **Marker/Tag Interface** = Empty interface with **semantic meaning**.
    
- Used to **tag classes** to provide **runtime capabilities**.
    
- Examples: `Serializable`, `Cloneable`, `RandomAccess`.
    

---

👉 Nanna, do you want me to also show you how to **create your own custom marker interface** and check it at runtime using reflection?