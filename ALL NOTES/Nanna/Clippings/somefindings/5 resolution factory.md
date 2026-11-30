---
notion_page_id: 3f5db6aa-17a8-8115-91f9-c94590bdde59
---
Perfect — let’s now look at the **Factory Pattern version of the payment system** so you can see how it solves the problems we discussed.

---

## 🧩 Payment System With Factory Pattern

### 1. Base Interface

```java
public interface Payment {
    void pay(double amount);
}
```

### 2. Concrete Classes

```java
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

### 3. Factory Class

```java
public class PaymentFactory {
    public static Payment getPayment(String type) {
        switch (type.toLowerCase()) {
            case "credit":
                return new CreditCardPayment();
            case "upi":
                return new UPIPayment();
            case "paypal":
                return new PayPalPayment();
            default:
                throw new IllegalArgumentException("Unknown payment type: " + type);
        }
    }
}
```

---

### 4. Client Code (After Factory)

```java
public class PaymentProcessor {
    public void process(String type, double amount) {
        Payment payment = PaymentFactory.getPayment(type);
        payment.pay(amount);
    }
}
```

---

## ✅ How This Solves the Problems

- **Decoupling**: `PaymentProcessor` no longer knows about concrete classes — it only depends on the factory and the `Payment` interface.
- **Centralized object creation**: All `new` logic is inside `PaymentFactory`.
- **Open/Closed Principle**: Adding a new payment type only requires updating the factory, not the client code.
- **Flexibility**: You can later make the factory read from config, database, or user input to decide which payment to instantiate at runtime.

---

## 🧠 In short

With the Factory Pattern, the **client code is simplified and decoupled**. Instead of scattering `new` statements everywhere, you centralize creation in the factory, making the system easier to extend and maintain.

---

Would you like me to also create a **Mermaid diagram** showing the flow: `PaymentProcessor → PaymentFactory → Concrete Payment → pay()` so you can visualize how the factory mediates object creation?

```mermaid
sequenceDiagram
    participant Client
    participant PaymentProcessor
    participant PaymentFactory
    participant Payment

    Client->>PaymentProcessor: process("credit", 500)
    PaymentProcessor->>PaymentFactory: getPayment("credit")
    PaymentFactory-->>PaymentProcessor: new CreditCardPayment()
    PaymentProcessor->>Payment: pay(500)
    Payment-->>Client: "Paid 500 via Credit Card"



```

class diagram 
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

    %% Factory Class
    class PaymentFactory {
        +getPayment(String type) Payment
    }

    %% Processor Class
    class PaymentProcessor {
        +process(String type, double amount)
    }

    %% Relationships
    Payment <|.. CreditCardPayment
    Payment <|.. UPIPayment
    Payment <|.. PayPalPayment

    PaymentFactory --> Payment : creates
    PaymentProcessor --> PaymentFactory : uses
    PaymentProcessor --> Payment : depends on abstraction

```


Here’s the **Mermaid class diagram** showing the static structure of the Factory Pattern setup in the payment system — including the `Payment` interface, concrete classes, the `PaymentFactory`, and the `PaymentProcessor`:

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

    %% Factory Class
    class PaymentFactory {
        +getPayment(String type) Payment
    }

    %% Processor Class
    class PaymentProcessor {
        +process(String type, double amount)
    }

    %% Relationships
    Payment <|.. CreditCardPayment
    Payment <|.. UPIPayment
    Payment <|.. PayPalPayment

    PaymentFactory --> Payment : creates
    PaymentProcessor --> PaymentFactory : uses
    PaymentProcessor --> Payment : depends on abstraction
```

---

## 🧠 How to Read This

- **Payment** → base interface with `pay()`.
- **Concrete classes** (`CreditCardPayment`, `UPIPayment`, `PayPalPayment`) implement `Payment`.
- **PaymentFactory** → centralizes object creation, returning the right `Payment` implementation.
- **PaymentProcessor** → depends only on the factory and the `Payment` abstraction, not on concrete classes.

---

Exactly. The easiest way to understand this is to compare **object creation without Factory** vs **with Factory**.

Let's use a simple example: a payment system with `UPI`, `CARD`, and `PAYPAL`.

---

# 1. Without Factory Pattern

Suppose we have:

```java
interface Payment {
    void pay();
}
```

Concrete implementations:

```java
class UpiPayment implements Payment {
    public void pay() {
        System.out.println("Pay using UPI");
    }
}

class CardPayment implements Payment {
    public void pay() {
        System.out.println("Pay using Card");
    }
}

class PaypalPayment implements Payment {
    public void pay() {
        System.out.println("Pay using PayPal");
    }
}
```

Now imagine several places need to create these objects.

### OrderService

```java
class OrderService {

    public void process(String paymentType) {

        Payment payment;

        if (paymentType.equals("UPI")) {
            payment = new UpiPayment();
        } else if (paymentType.equals("CARD")) {
            payment = new CardPayment();
        } else if (paymentType.equals("PAYPAL")) {
            payment = new PaypalPayment();
        }

        payment.pay();
    }
}
```

### SubscriptionService

```java
class SubscriptionService {

    public void subscribe(String paymentType) {

        Payment payment;

        if (paymentType.equals("UPI")) {
            payment = new UpiPayment();
        } else if (paymentType.equals("CARD")) {
            payment = new CardPayment();
        } else if (paymentType.equals("PAYPAL")) {
            payment = new PaypalPayment();
        }

        payment.pay();
    }
}
```

### RefundService

```java
class RefundService {

    public void refund(String paymentType) {

        Payment payment;

        if (paymentType.equals("UPI")) {
            payment = new UpiPayment();
        } else if (paymentType.equals("CARD")) {
            payment = new CardPayment();
        } else if (paymentType.equals("PAYPAL")) {
            payment = new PaypalPayment();
        }

        payment.pay();
    }
}
```

Now we can see the problems.

---

# 2. "Scattered" object creation

The creation logic is spread everywhere:

```text
OrderService
    |
    +-- new UpiPayment()
    +-- new CardPayment()
    +-- new PaypalPayment()


SubscriptionService
    |
    +-- new UpiPayment()
    +-- new CardPayment()
    +-- new PaypalPayment()


RefundService
    |
    +-- new UpiPayment()
    +-- new CardPayment()
    +-- new PaypalPayment()
```

Every client knows **how to create** the payment.

That's duplication.

If creation logic changes, you potentially have to modify many places.

---

# 3. "Tightly coupled"

Look at this:

```java
payment = new UpiPayment();
```

`OrderService` directly depends on:

```text
OrderService
      |
      ↓
UpiPayment
```

And:

```java
payment = new CardPayment();
```

means:

```text
OrderService
      |
      ↓
CardPayment
```

The client knows the **concrete implementation**.

Ideally, the client should only care about:

```java
Payment payment;
```

not:

```java
new UpiPayment()
new CardPayment()
new PaypalPayment()
```

So we want:

```text
Client
   |
   ↓
Payment
```

rather than:

```text
Client
   |
   +------> UpiPayment
   +------> CardPayment
   +------> PaypalPayment
```

---

# 4. "Hard to extend"

Now imagine tomorrow we add:

```java
class ApplePayPayment implements Payment {
    public void pay() {
        System.out.println("Pay using Apple Pay");
    }
}
```

Without Factory, every client needs to be modified.

For example:

```java
if (paymentType.equals("UPI")) {
    payment = new UpiPayment();
} else if (paymentType.equals("CARD")) {
    payment = new CardPayment();
} else if (paymentType.equals("PAYPAL")) {
    payment = new PaypalPayment();
} else if (paymentType.equals("APPLE_PAY")) {
    payment = new ApplePayPayment();
}
```

And you have to repeat this in:

```text
OrderService       → modify
SubscriptionService → modify
RefundService      → modify
CheckoutService    → modify
...
```

So adding **one new type** causes modifications across many clients.

That's what:

> **Hard to extend**

means.

---

# 5. "Rigid — no runtime flexibility"

Suppose the application receives:

```text
paymentType = "UPI"
```

from an API request.

The client has to contain the decision:

```java
if (paymentType.equals("UPI")) {
    payment = new UpiPayment();
}
```

The client is responsible for both:

1. **Deciding which object is needed**
    
2. **Creating that object**
    

That's rigid.

We can move this responsibility somewhere else.

---

# 6. Factory Pattern

Create a dedicated Factory:

```java
class PaymentFactory {

    public static Payment createPayment(String type) {

        if (type.equals("UPI")) {
            return new UpiPayment();
        }

        if (type.equals("CARD")) {
            return new CardPayment();
        }

        if (type.equals("PAYPAL")) {
            return new PaypalPayment();
        }

        throw new IllegalArgumentException("Unknown payment type");
    }
}
```

Now the client becomes:

```java
class OrderService {

    public void process(String paymentType) {

        Payment payment =
            PaymentFactory.createPayment(paymentType);

        payment.pay();
    }
}
```

Notice what disappeared:

```java
new UpiPayment()
new CardPayment()
new PaypalPayment()
```

from the client.

---

# 7. Now the architecture is cleaner

Before:

```text
                    ┌──> UpiPayment
                    │
OrderService ───────┼──> CardPayment
                    │
                    └──> PaypalPayment
```

After Factory:

```text
                    PaymentFactory
                         |
             ┌───────────┼───────────┐
             ↓           ↓           ↓
        UpiPayment   CardPayment  PaypalPayment


OrderService
      |
      ↓
PaymentFactory
      |
      ↓
   Payment
```

The client only says:

```java
Payment payment =
    PaymentFactory.createPayment(type);
```

It doesn't care which concrete class is created.

---

# 8. What exactly did Factory solve?

|Problem|Without Factory|With Factory|
|---|---|---|
|**Scattered**|`new` everywhere|Creation centralized|
|**Tightly coupled**|Client knows concrete classes|Client depends mainly on abstraction|
|**Hard to extend**|Modify many clients|Usually modify factory only|
|**Rigid**|Client decides + creates|Creation decision centralized|

---

## The key idea

The Factory Pattern is **not primarily about avoiding `new`**.

It's about **moving object-creation responsibility away from the client**.

Without Factory:

```text
Client
 ├── decides what to create
 └── creates it
```

With Factory:

```text
Client
 └── asks Factory for what it needs

Factory
 ├── decides what to create
 └── creates it
```

So the important separation is:

```text
                CREATION RESPONSIBILITY
                         ↓
Client ───────────> Factory ───────────> Concrete Object
   │
   │
   └────────────── uses ───────────────> Interface
```

### Interview one-liner

> **Factory Pattern encapsulates object creation so clients depend on abstractions rather than concrete classes, reducing coupling and centralizing creation logic.**