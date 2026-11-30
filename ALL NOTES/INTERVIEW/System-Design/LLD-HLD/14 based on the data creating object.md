---
notion_page_id: 3f5db6aa-17a8-8131-b800-e76ac5bb2667
---
Yes 👍 you got it — that’s the **essence of the Factory Pattern**.

👉 **Simple Definition**:  
The Factory Pattern is a **creational design pattern** that provides a way to create objects **based on the data we pass**, without exposing the actual instantiation logic to the client.

---

### 🔹 Objective

- To **delegate object creation** to a separate method (factory), instead of using `new` directly everywhere.
    
- To make code **flexible**, **loosely coupled**, and easier to maintain.
    

---

### 🔹 Why Needed / Cause

1. **Encapsulation of Object Creation** – You don’t want your client code to know which exact class to instantiate.
    
2. **Centralized Control** – Creation logic is in one place.
    
3. **Polymorphism Support** – Based on input, different subclasses can be returned.
    
4. **Scalability** – If a new type is introduced, you just extend the factory without touching client code.
    

---

### 🔹 How It Works

Yes ✅ — **Factory Pattern creates objects based on the data we pass** (input/parameters).

Example in Java:

```java
// Product interface
interface Shape {
    void draw();
}

// Concrete products
class Circle implements Shape {
    public void draw() {
        System.out.println("Drawing Circle");
    }
}

class Square implements Shape {
    public void draw() {
        System.out.println("Drawing Square");
    }
}

// Factory class
class ShapeFactory {
    public static Shape getShape(String type) {
        if ("circle".equalsIgnoreCase(type)) {
            return new Circle();
        } else if ("square".equalsIgnoreCase(type)) {
            return new Square();
        }
        throw new IllegalArgumentException("Unknown shape type: " + type);
    }
}

// Client code
public class FactoryDemo {
    public static void main(String[] args) {
        Shape s1 = ShapeFactory.getShape("circle");  // input decides object
        s1.draw();

        Shape s2 = ShapeFactory.getShape("square");
        s2.draw();
    }
}
```

---

✅ Here, the **data passed** (`"circle"`, `"square"`) decides which object will be created.  
✅ The client doesn’t know `new Circle()` or `new Square()` — it just asks the factory.

---

Do you want me to also show you how this differs from **Abstract Factory** (when we have _families of related objects_)?