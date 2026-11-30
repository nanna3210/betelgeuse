---
notion_page_id: 3f5db6aa-17a8-81dc-b2fa-f5f3c61876b5
---
Yes! ✅ **Java enums can have abstract methods**, and each enum constant must **override** that method individually.

This is a powerful feature of Java enums — they can behave like classes with per-constant logic!

---

### 🔥 Example: Enum with an abstract method

Let’s say we’re modeling operations like ADD, SUBTRACT, etc.

---

#### ✅ Step-by-step Example

```java
public enum Operation {
    ADD {
        @Override
        public int apply(int a, int b) {
            return a + b;
        }
    },
    SUBTRACT {
        @Override
        public int apply(int a, int b) {
            return a - b;
        }
    },
    MULTIPLY {
        @Override
        public int apply(int a, int b) {
            return a * b;
        }
    },
    DIVIDE {
        @Override
        public int apply(int a, int b) {
            if (b == 0) throw new ArithmeticException("Division by zero");
            return a / b;
        }
    };

    // 👇 Abstract method to be implemented by all constants
    public abstract int apply(int a, int b);
}
```

---

#### ✅ Usage Example

```java
public class Main {
    public static void main(String[] args) {
        int a = 10, b = 5;
        System.out.println("Add: " + Operation.ADD.apply(a, b));
        System.out.println("Sub: " + Operation.SUBTRACT.apply(a, b));
        System.out.println("Mul: " + Operation.MULTIPLY.apply(a, b));
        System.out.println("Div: " + Operation.DIVIDE.apply(a, b));
    }
}
```

---

### 🧾 Output:

```
Add: 15  
Sub: 5  
Mul: 50  
Div: 2  
```

---

### ✅ Summary

|Concept|Supported in Enums?|
|---|---|
|Abstract methods|✅ Yes|
|Override per constant|✅ Yes|
|Shared logic with switch/case|✅ Also possible|

---

Let me know if you want to combine **abstract methods + fields** in the same enum for advanced logic!