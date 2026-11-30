---
notion_page_id: 3f5db6aa-17a8-810f-a0a8-f0b7d913ff6e
---
Yes ✅, you can create your **own marker interface** in Java.

A **marker interface** is just an **empty interface** (i.e., it has no methods). It is used to "mark" or "tag" a class, giving it some special meaning to the compiler, JVM, or frameworks/libraries.

---

### Example: Custom Marker Interface

```java
// Custom Marker Interface
public interface Auditable {
    // No methods, just a marker
}
```

```java
// A class implementing the marker interface
public class Transaction implements Auditable {
    private String id;
    private double amount;
    
    public Transaction(String id, double amount) {
        this.id = id;
        this.amount = amount;
    }
}
```

---

### How to Use It

We can use **`instanceof`** or **reflection** to check if an object has that marker:

```java
public class MarkerTest {
    public static void main(String[] args) {
        Transaction t = new Transaction("T123", 5000.0);

        if (t instanceof Auditable) {
            System.out.println("This transaction should be audited.");
        } else {
            System.out.println("No audit required.");
        }
    }
}
```

---

### Practical Usage

- **Frameworks** often define marker interfaces.  
    For example:
    
    - `java.io.Serializable` → Marks that the class can be serialized.
        
    - `java.rmi.Remote` → Marks that a class can be used in RMI.
        
- **Custom marker interfaces** can be used when:
    
    - You want to apply **conditional logic** in your framework/library based on class capabilities.
        
    - You want to enforce certain **categories of classes** without forcing method implementations.
        

---

👉 However, today **annotations** are usually preferred over marker interfaces because they are more flexible (you can pass values, and they have better readability).

Would you like me to show you how your custom marker interface can be **converted into an annotation** (modern approach)?