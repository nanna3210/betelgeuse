---
notion_page_id: 3f5db6aa-17a8-815b-b294-ee1e698b5ea7
---
Great question 👍 Let’s carefully go through the **Strategy Design Pattern** step by step.

---

## 🔹 The Problem Strategy Pattern Solves

When you have **multiple algorithms (or behaviors)** for a particular task, and you want to **choose one dynamically at runtime**, a naïve approach often leads to:

- **Lots of if-else / switch statements** in the code.
    
- **Hard to maintain and extend** when new behaviors are added.
    
- **Violation of Open-Closed Principle (OCP)** – every time you add a new strategy, you modify existing code.
    

👉 **Strategy Pattern** solves this by **encapsulating algorithms** in separate classes and making them interchangeable at runtime.

---

## 🔹 Strategy Pattern Core Idea

- Define a **family of algorithms** (strategies).
    
- Encapsulate each algorithm in its own class.
    
- Make them interchangeable without changing the client code.
    
- Achieved via **composition**, not inheritance.
    

---

## 🔹 Banking Example

Let’s imagine a banking system where a customer can make **payments**. The payment can be done via:

- **Credit Card**
    
- **Debit Card**
    
- **UPI**
    
- **Net Banking**
    

Without Strategy Pattern ❌:

```java
public class PaymentService {
    public void pay(String method) {
        if (method.equals("CREDIT")) {
            System.out.println("Paying via Credit Card");
        } else if (method.equals("DEBIT")) {
            System.out.println("Paying via Debit Card");
        } else if (method.equals("UPI")) {
            System.out.println("Paying via UPI");
        } else {
            System.out.println("Invalid payment method");
        }
    }
}
```

⚠️ Problem:

- Every time a new payment method (like PayPal) is introduced, you must modify this class.
    
- Too many `if-else` statements.
    

---

With Strategy Pattern ✅:

### Step 1: Define Strategy Interface

```java
public interface PaymentStrategy {
    void pay(double amount);
}
```

### Step 2: Implement Concrete Strategies

```java
public class CreditCardPayment implements PaymentStrategy {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " using Credit Card");
    }
}

public class DebitCardPayment implements PaymentStrategy {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " using Debit Card");
    }
}

public class UpiPayment implements PaymentStrategy {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " using UPI");
    }
}
```

### Step 3: Context Class (Bank Payment Service)

```java
public class PaymentService {
    private PaymentStrategy paymentStrategy;

    // Inject strategy dynamically (constructor / setter)
    public void setPaymentStrategy(PaymentStrategy paymentStrategy) {
        this.paymentStrategy = paymentStrategy;
    }

    public void pay(double amount) {
        paymentStrategy.pay(amount);
    }
}
```

### Step 4: Client Code

```java
public class BankingApp {
    public static void main(String[] args) {
        PaymentService service = new PaymentService();

        // Pay with Credit Card
        service.setPaymentStrategy(new CreditCardPayment());
        service.pay(1000);

        // Pay with Debit Card
        service.setPaymentStrategy(new DebitCardPayment());
        service.pay(2000);

        // Pay with UPI
        service.setPaymentStrategy(new UpiPayment());
        service.pay(500);
    }
}
```

---

## 🔹 Benefits

✅ Removes `if-else` clutter.  
✅ Easier to add new payment methods (just add a new class, no modification needed).  
✅ Client code doesn’t care about the algorithm details, only interacts with the interface.  
✅ Follows **Open/Closed Principle**.

---

👉 So in short:  
**The Strategy Design Pattern allows you to define multiple algorithms (strategies), encapsulate them, and swap them dynamically at runtime without modifying client code.**

---

Would you like me to also compare **Strategy vs Factory Pattern** with this same banking example? That’s a common confusion.