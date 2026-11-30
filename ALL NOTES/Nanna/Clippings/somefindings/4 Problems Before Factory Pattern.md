---
notion_page_id: 3f5db6aa-17a8-8176-ad1d-fea47c9bc307
---
Alright Nav, let’s first talk about the **problems that led to the Factory Pattern** being introduced. We’ll hold off on how the pattern solves them until you ask — for now, just the pain points.

---

## ⚠️ Problems Before Factory Pattern

### 1. **Tight Coupling to Concrete Classes**

```java
Payment p = new CreditCardPayment();
```

- Client code directly depends on `CreditCardPayment`.
- If tomorrow you want to switch to `UPIPayment`, you must change the client code everywhere.
- This breaks **Open/Closed Principle** (code isn’t open for extension, closed for modification).

---

### 2. **Scattered Object Creation Logic**

- Each time you need a `Payment`, you write `new CreditCardPayment()` or `new UPIPayment()`.
- Object creation logic is duplicated across the system.
- If construction becomes complex (extra parameters, configuration), you repeat it everywhere.

---

### 3. **Hard to Manage Variants**

- Suppose you add `PayPalPayment`, `WalletPayment`, `CryptoPayment`.
- Every client must know how to instantiate each one.
- This leads to **code bloat** and makes maintenance harder.

---

### 4. **Violation of Dependency Inversion**

- High‑level modules (like `PaymentProcessor`) depend on low‑level concrete classes.
- Ideally, they should depend on abstractions (`Payment` interface).
- Without a factory, you end up wiring concrete classes directly.

---

### 5. **Reduced Flexibility**

- You can’t easily switch implementations at runtime (e.g., based on config, user choice, or environment).
- You’re locked into whatever `new` statement you wrote in the code.

---

## 🧠 In short

Before the Factory Pattern, object creation was:

- **Scattered** (duplicated everywhere)
- **Tightly coupled** (clients tied to concrete classes)
- **Hard to extend** (adding new types required modifying client code)
- **Rigid** (no runtime flexibility)

---

Would you like me to now show **how the Factory Pattern solves these problems with a Payment example** (so you can see the contrast)?
Before the Factory Pattern, the **payment system code** looked very direct and tightly coupled — every client had to know which concrete class to instantiate and how. Let me show you what that looks like:

---

## 🧩 Example: Payment System Without Factory Pattern

```java
// Base interface
public interface Payment {
    void pay(double amount);
}

// Concrete classes
public class CreditCardPayment implements Payment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " via Credit Card");
    }
}

public class UPIPayment implements Payment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " via UPI");
    }
}

public class PayPalPayment implements Payment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " via PayPal");
    }
}
```

---

### Client Code (Before Factory)

```java
public class PaymentProcessor {
    public void process(String type, double amount) {
        Payment payment;

        if (type.equals("credit")) {
            payment = new CreditCardPayment();   // direct instantiation
        } else if (type.equals("upi")) {
            payment = new UPIPayment();
        } else if (type.equals("paypal")) {
            payment = new PayPalPayment();
        } else {
            throw new IllegalArgumentException("Unknown payment type");
        }

        payment.pay(amount);
    }
}
```

---

## ⚠️ Problems Here

- **Tight coupling**: `PaymentProcessor` knows all concrete classes.
- **Scattered logic**: Every time you add a new payment type, you must modify this method.
- **Violation of Open/Closed Principle**: Adding new types requires changing existing code.
- **Rigid**: No runtime flexibility (e.g., config‑based instantiation).

---

✅ **In short:**  
Before the Factory Pattern, the client (`PaymentProcessor`) directly instantiated concrete classes using `new`. This made the system hard to extend, tightly coupled, and error‑prone.

---

Would you like me to now show the **Factory Pattern version of this same payment system** so you can see how it solves these problems?

Got it — let’s visualize the **same payment system code without using the Factory Pattern**. This will highlight how the client (`PaymentProcessor`) directly instantiates concrete classes, leading to tight coupling.

---

## 🧩 Class Diagram (Without Factory)

```mermaid
classDiagram
    %% Base Interface
    class Payment {
        +pay(double amount)
    }

    %% Concrete Classes
    class CreditCardPayment {
        +pay(double amount)
    }
    class UPIPayment {
        +pay(double amount)
    }
    class PayPalPayment {
        +pay(double amount)
    }

    %% Processor Class
    class PaymentProcessor {
        +process(String type, double amount)
    }

    %% Relationships
    Payment <|.. CreditCardPayment
    Payment <|.. UPIPayment
    Payment <|.. PayPalPayment

    PaymentProcessor --> CreditCardPayment : directly instantiates
    PaymentProcessor --> UPIPayment : directly instantiates
    PaymentProcessor --> PayPalPayment : directly instantiates
```

---

## 🧠 How to Read This

- **Payment** → base interface.
- **Concrete classes** implement `Payment`.
- **PaymentProcessor** → instead of depending on abstraction, it directly creates `new CreditCardPayment()`, `new UPIPayment()`, etc.
- This means the processor is tightly coupled to all concrete classes.

---

## 📊 Sequence Diagram (Without Factory)

```mermaid
sequenceDiagram
    participant Client
    participant PaymentProcessor
    participant CreditCardPayment
    participant UPIPayment
    participant PayPalPayment

    Client->>PaymentProcessor: process("credit", 500)
    PaymentProcessor->>CreditCardPayment: new CreditCardPayment()
    PaymentProcessor->>CreditCardPayment: pay(500)
    CreditCardPayment-->>Client: "Paid 500 via Credit Card"

    Client->>PaymentProcessor: process("upi", 300)
    PaymentProcessor->>UPIPayment: new UPIPayment()
    PaymentProcessor->>UPIPayment: pay(300)
    UPIPayment-->>Client: "Paid 300 via UPI"
```

---

## ⚠️ Key Problem Illustrated

- **Direct instantiation** → `PaymentProcessor` must know every concrete class.
- **No centralization** → object creation logic is scattered.
- **Hard to extend** → adding a new payment type requires modifying `PaymentProcessor`.

---

✅ **In short:**  
Without the Factory Pattern, the client (`PaymentProcessor`) directly instantiates concrete classes, leading to tight coupling and poor extensibility. The diagrams show why introducing a factory makes the design cleaner and more maintainable.

---

Would you like me to now **place the “before factory” and “after factory” diagrams side by side** so you can visually compare the difference in structure and flow?


