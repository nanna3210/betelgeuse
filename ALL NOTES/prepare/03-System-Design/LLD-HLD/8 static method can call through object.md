---
notion_page_id: 3f5db6aa-17a8-81d8-90fa-e5d9db2a6f64
---
Yes ✅, you **can** technically call a `static` method using an object reference, but it’s **not the correct practice**.

Example:

```java
class Demo {
    static void show() {
        System.out.println("Static method called");
    }
}

public class Test {
    public static void main(String[] args) {
        Demo d = new Demo();

        // Calling static method using object
        d.show();  // ✅ Works, but not recommended

        // Proper way
        Demo.show();  // ✅ Preferred
    }
}
```

### Why it works?

- Static methods belong to the **class**, not to any object.
    
- When you call a static method with an object (`d.show()`), Java **resolves it at compile time** to `Demo.show()`.
    

### Why not recommended?

- It misleads readers of code into thinking the method depends on the instance state.
    
- IDEs like IntelliJ/Eclipse often give a warning: _"Static method should be accessed in a static way."_
    

👉 In short:

- **Yes, you can call static methods through objects.**
    
- **But best practice = call them with the class name.**
    

Do you want me to also show you a case where calling a static method through an object **can be dangerous or confusing**?