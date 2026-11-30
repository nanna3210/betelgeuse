---
notion_page_id: 3f5db6aa-17a8-816a-8a64-cf670680158b
---
Excellent — let’s put the **“before factory”** and **“after factory”** class diagrams side by side so you can clearly see the difference in structure.

---

## 📊 Class Diagram: Before Factory Pattern

```mermaid
classDiagram
    class Payment {
        +pay(double amount)
    }

    class CreditCardPayment {
        +pay(double amount)
    }
    class UPIPayment {
        +pay(double amount)
    }
    class PayPalPayment {
        +pay(double amount)
    }

    class PaymentProcessor {
        +process(String type, double amount)
    }

    Payment <|.. CreditCardPayment
    Payment <|.. UPIPayment
    Payment <|.. PayPalPayment

    PaymentProcessor --> CreditCardPayment : directly instantiates
    PaymentProcessor --> UPIPayment : directly instantiates
    PaymentProcessor --> PayPalPayment : directly instantiates
```

---

## 📊 Class Diagram: After Factory Pattern

```mermaid
classDiagram
    class Payment {
        +pay(double amount)
    }

    class CreditCardPayment {
        +pay(double amount)
    }
    class UPIPayment {
        +pay(double amount)
    }
    class PayPalPayment {
        +pay(double amount)
    }

    class PaymentFactory {
        +getPayment(String type) Payment
    }

    class PaymentProcessor {
        +process(String type, double amount)
    }

    Payment <|.. CreditCardPayment
    Payment <|.. UPIPayment
    Payment <|.. PayPalPayment

    PaymentFactory --> Payment : creates
    PaymentProcessor --> PaymentFactory : uses
    PaymentProcessor --> Payment : depends on abstraction
```

---

## 🧠 Key Contrast

- **Before Factory** → `PaymentProcessor` directly instantiates concrete classes (`new CreditCardPayment()`, `new UPIPayment()`, etc.).
- **After Factory** → `PaymentProcessor` delegates creation to `PaymentFactory`, depending only on the `Payment` abstraction.
- This shift centralizes object creation, reduces coupling, and makes the system extensible.

---

Sure. Using the same **Payment** example, here is the comparison.

## 1. Before Factory Pattern

The client classes directly create concrete payment implementations.

```mermaid
classDiagram

    class Payment {
        <<interface>>
        +pay()
    }

    class UpiPayment {
        +pay()
    }

    class CardPayment {
        +pay()
    }

    class PaypalPayment {
        +pay()
    }

    class OrderService {
        +process(type)
    }

    class SubscriptionService {
        +subscribe(type)
    }

    class RefundService {
        +refund(type)
    }

    Payment <|.. UpiPayment
    Payment <|.. CardPayment
    Payment <|.. PaypalPayment

    OrderService ..> UpiPayment : creates
    OrderService ..> CardPayment : creates
    OrderService ..> PaypalPayment : creates

    SubscriptionService ..> UpiPayment : creates
    SubscriptionService ..> CardPayment : creates
    SubscriptionService ..> PaypalPayment : creates

    RefundService ..> UpiPayment : creates
    RefundService ..> CardPayment : creates
    RefundService ..> PaypalPayment : creates
```

### The important part

```text
OrderService
     |
     +----> UpiPayment
     |
     +----> CardPayment
     |
     +----> PaypalPayment
```

Every client knows about the **concrete classes**.

That's the tight coupling.

---

# 2. After Factory Pattern

Now object creation is moved into `PaymentFactory`.

```mermaid
classDiagram

    class Payment {
        <<interface>>
        +pay()
    }

    class UpiPayment {
        +pay()
    }

    class CardPayment {
        +pay()
    }

    class PaypalPayment {
        +pay()
    }

    class PaymentFactory {
        +createPayment(type) Payment
    }

    class OrderService {
        +process(type)
    }

    class SubscriptionService {
        +subscribe(type)
    }

    class RefundService {
        +refund(type)
    }

    Payment <|.. UpiPayment
    Payment <|.. CardPayment
    Payment <|.. PaypalPayment

    PaymentFactory ..> Payment : returns
    PaymentFactory ..> UpiPayment : creates
    PaymentFactory ..> CardPayment : creates
    PaymentFactory ..> PaypalPayment : creates

    OrderService ..> PaymentFactory : uses
    SubscriptionService ..> PaymentFactory : uses
    RefundService ..> PaymentFactory : uses
```

Now the dependency looks like:

```text
OrderService
      |
      ↓
PaymentFactory
      |
      +----> UpiPayment
      |
      +----> CardPayment
      |
      +----> PaypalPayment
```

The key difference is:

### ❌ Before

```text
Client ────────> Concrete Class
```

### ✅ After

```text
Client ────────> Factory ────────> Concrete Class
```

So the **creation knowledge** is centralized inside the Factory.

> **Factory Pattern doesn't eliminate dependency on concrete classes completely — it moves that dependency from the business/client code into the creation component.**