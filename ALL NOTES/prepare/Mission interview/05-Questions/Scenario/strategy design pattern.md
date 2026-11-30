---
notion_page_id: 3f5db6aa-17a8-812f-bf8d-ddc51a72dbd4
---
Got it 👍 Let’s go step by step:

---

## 🌐 What is Strategy Design Pattern?

The **Strategy Pattern** is a **behavioral design pattern** that allows you to define a family of algorithms, put each of them in a separate class, and make them interchangeable at runtime.

Instead of embedding many algorithms inside a single class (using if/else or switch), the strategy pattern delegates the algorithm to a separate **strategy object**.

---

## 🔑 Key Concepts

1. **Context** → The class that uses a Strategy.
    
2. **Strategy Interface** → Declares a common interface for all supported algorithms.
    
3. **Concrete Strategies** → Implement different variations of the algorithm.
    

---

## ✅ Example: Payment System

Imagine an **e-commerce system** where a user can pay using different payment methods: **Credit Card**, **PayPal**, **UPI**.

Without strategy, the `PaymentService` class would be full of `if-else` checks. With strategy, each payment method is its own strategy.

---

### 1. Strategy Interface

```java
// Strategy
public interface PaymentStrategy {
    void pay(int amount);
}
```

### 2. Concrete Strategies

```java
public class CreditCardPayment implements PaymentStrategy {
    @Override
    public void pay(int amount) {
        System.out.println("Paid " + amount + " using Credit Card.");
    }
}

public class PayPalPayment implements PaymentStrategy {
    @Override
    public void pay(int amount) {
        System.out.println("Paid " + amount + " using PayPal.");
    }
}

public class UpiPayment implements PaymentStrategy {
    @Override
    public void pay(int amount) {
        System.out.println("Paid " + amount + " using UPI.");
    }
}
```

### 3. Context

```java
public class PaymentContext {
    private PaymentStrategy paymentStrategy;

    // Allow strategy to be set at runtime
    public void setPaymentStrategy(PaymentStrategy paymentStrategy) {
        this.paymentStrategy = paymentStrategy;
    }

    public void payAmount(int amount) {
        paymentStrategy.pay(amount);
    }
}
```

### 4. Usage

```java
public class Main {
    public static void main(String[] args) {
        PaymentContext context = new PaymentContext();

        context.setPaymentStrategy(new CreditCardPayment());
        context.payAmount(1000);

        context.setPaymentStrategy(new PayPalPayment());
        context.payAmount(2000);

        context.setPaymentStrategy(new UpiPayment());
        context.payAmount(500);
    }
}
```

---

## 🖼️ Mermaid Diagram

```mermaid
classDiagram
    class PaymentStrategy {
        <<interface>>
        +pay(amount: int)
    }

    class CreditCardPayment {
        +pay(amount: int)
    }

    class PayPalPayment {
        +pay(amount: int)
    }

    class UpiPayment {
        +pay(amount: int)
    }

    class PaymentContext {
        -PaymentStrategy strategy
        +setPaymentStrategy(strategy: PaymentStrategy)
        +payAmount(amount: int)
    }

    PaymentStrategy <|.. CreditCardPayment
    PaymentStrategy <|.. PayPalPayment
    PaymentStrategy <|.. UpiPayment
    PaymentContext --> PaymentStrategy
```

---

## 🎯 Why use Strategy Pattern?

- **Avoids conditional logic** (no big if-else blocks).
    
- **Open/Closed Principle** → You can add new strategies without changing existing code.
    
- **Runtime flexibility** → Choose algorithms dynamically.
    

---

Would you like me to also show you a **real-world analogy** (like choosing travel mode: bus, train, flight) alongside the code example to make it even more intuitive?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

