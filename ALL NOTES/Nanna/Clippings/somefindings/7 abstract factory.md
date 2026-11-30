---
notion_page_id: 3f5db6aa-17a8-81ac-9072-ebdfc61591a9
---
Great progression, Nav — now we’re stepping into the **Abstract Factory Pattern**, which is essentially a “factory of factories.” Let me break it down clearly.

---

## ⚠️ Problem Before Abstract Factory

Even with the **Factory Pattern**, you still face issues when:

- You need to create **families of related objects** (e.g., multiple payment methods grouped by region, or online vs offline).
- A single factory class becomes bloated with too many `if/else` or `switch` cases.
- You want to enforce **consistency across related objects** (e.g., if you choose “OnlinePaymentFactory,” you should only get online payment types).

---

## ✅ Abstract Factory Solution

The Abstract Factory Pattern introduces:

1. **Abstract Factory Interface** → defines methods for creating families of objects.
2. **Concrete Factories** → implement the abstract factory, each producing a consistent set of related objects.
3. **Client** → depends only on the abstract factory, not on concrete factories or classes.

---

## 🧩 Example: Payment System with Abstract Factory

### 1. Payment Interfaces

```java
public interface Payment {
    void pay(double amount);
}

public interface OnlinePayment extends Payment {
    void authenticate();
}

public interface OfflinePayment extends Payment {
    void generateReceipt();
}
```

### 2. Concrete Classes

```java
public class CreditCardPayment implements OnlinePayment {
    public void pay(double amount) { ... }
    public void authenticate() { ... }
}

public class UPIPayment implements OnlinePayment {
    public void pay(double amount) { ... }
    public void authenticate() { ... }
}

public class CashPayment implements OfflinePayment {
    public void pay(double amount) { ... }
    public void generateReceipt() { ... }
}
```

### 3. Abstract Factory

```java
public interface PaymentAbstractFactory {
    OnlinePayment createOnlinePayment();
    OfflinePayment createOfflinePayment();
}
```

### 4. Concrete Factories

```java
public class IndiaPaymentFactory implements PaymentAbstractFactory {
    public OnlinePayment createOnlinePayment() {
        return new UPIPayment();
    }
    public OfflinePayment createOfflinePayment() {
        return new CashPayment();
    }
}

public class USPaymentFactory implements PaymentAbstractFactory {
    public OnlinePayment createOnlinePayment() {
        return new CreditCardPayment();
    }
    public OfflinePayment createOfflinePayment() {
        return new CashPayment(); // or CheckPayment
    }
}
```

### 5. Client Code

```java
public class PaymentProcessor {
    private PaymentAbstractFactory factory;

    public PaymentProcessor(PaymentAbstractFactory factory) {
        this.factory = factory;
    }

    public void processOnline(double amount) {
        OnlinePayment payment = factory.createOnlinePayment();
        payment.authenticate();
        payment.pay(amount);
    }

    public void processOffline(double amount) {
        OfflinePayment payment = factory.createOfflinePayment();
        payment.pay(amount);
        payment.generateReceipt();
    }
}
```

---

## 📊 Mermaid Class Diagram: Abstract Factory Pattern

```mermaid
classDiagram
    class Payment {
        +pay(double amount)
    }
    class OnlinePayment {
        +authenticate()
    }
    class OfflinePayment {
        +generateReceipt()
    }

    Payment <|-- OnlinePayment
    Payment <|-- OfflinePayment

    class CreditCardPayment {
        +pay(double amount)
        +authenticate()
    }
    class UPIPayment {
        +pay(double amount)
        +authenticate()
    }
    class CashPayment {
        +pay(double amount)
        +generateReceipt()
    }

    OnlinePayment <|.. CreditCardPayment
    OnlinePayment <|.. UPIPayment
    OfflinePayment <|.. CashPayment

    class PaymentAbstractFactory {
        +createOnlinePayment() OnlinePayment
        +createOfflinePayment() OfflinePayment
    }

    class IndiaPaymentFactory {
        +createOnlinePayment() OnlinePayment
        +createOfflinePayment() OfflinePayment
    }

    class USPaymentFactory {
        +createOnlinePayment() OnlinePayment
        +createOfflinePayment() OfflinePayment
    }

    class PaymentProcessor {
        +processOnline(double amount)
        +processOffline(double amount)
    }

    PaymentAbstractFactory <|.. IndiaPaymentFactory
    PaymentAbstractFactory <|.. USPaymentFactory
    PaymentProcessor --> PaymentAbstractFactory : uses
```

---

## 🧠 Key Takeaway

- **Factory Pattern** → centralizes creation of one type of object.
- **Abstract Factory Pattern** → centralizes creation of **families of related objects**, ensuring consistency and scalability.

---

Would you like me to also create a **sequence diagram** showing runtime flow (e.g., `PaymentProcessor → IndiaPaymentFactory → UPIPayment → pay()`) so you can see how the abstract factory mediates object creation step by step?

Yes. Payment is a good example to understand **Factory vs Abstract Factory**, especially when you introduce **payment provider + payment method** as two related product families.

---

# 1. Start with a simple Payment Factory

Suppose your system supports:

```text
UPI
Card
Net Banking
```

Each is a type of `Payment`.

```mermaid
classDiagram
    class Payment {
        <<interface>>
        +pay(amount)
    }

    class UpiPayment {
        +pay(amount)
    }

    class CardPayment {
        +pay(amount)
    }

    class NetBankingPayment {
        +pay(amount)
    }

    class PaymentFactory {
        +createPayment(type) Payment
    }

    Payment <|.. UpiPayment
    Payment <|.. CardPayment
    Payment <|.. NetBankingPayment

    PaymentFactory ..> UpiPayment : creates
    PaymentFactory ..> CardPayment : creates
    PaymentFactory ..> NetBankingPayment : creates
```

Usage:

```java
Payment payment =
        PaymentFactory.createPayment("UPI");

payment.pay(1000);
```

This is enough if the only question is:

> **Which payment method should I create?**

---

# 2. Now the requirement becomes more complex

Imagine your company uses multiple payment providers:

```text
Razorpay
Stripe
PayPal
```

And each provider supports multiple payment methods.

For example:

```text
Razorpay
 ├── RazorpayUPI
 ├── RazorpayCard
 └── RazorpayRefund

Stripe
 ├── StripeUPI
 ├── StripeCard
 └── StripeRefund
```

Now we have **two dimensions**:

### Dimension 1 — Provider

```text
Razorpay
Stripe
PayPal
```

### Dimension 2 — Product

```text
Payment
Refund
PaymentValidator
```

This is where **Abstract Factory** becomes useful.

---

# 3. Think of each provider as a product family

### Razorpay family

```text
RazorpayFactory
    |
    +── RazorpayPayment
    +── RazorpayRefund
    +── RazorpayValidator
```

### Stripe family

```text
StripeFactory
    |
    +── StripePayment
    +── StripeRefund
    +── StripeValidator
```

The important rule is:

> If I select `RazorpayFactory`, I should get **Razorpay-related objects everywhere**.

---

# 4. Abstract Factory diagram

```mermaid
classDiagram

    class Payment {
        <<interface>>
        +pay(amount)
    }

    class Refund {
        <<interface>>
        +refund(transactionId)
    }

    class PaymentValidator {
        <<interface>>
        +validate()
    }

    class PaymentFactory {
        <<interface>>
        +createPayment() Payment
        +createRefund() Refund
        +createValidator() PaymentValidator
    }

    class RazorpayFactory {
        +createPayment() Payment
        +createRefund() Refund
        +createValidator() PaymentValidator
    }

    class StripeFactory {
        +createPayment() Payment
        +createRefund() Refund
        +createValidator() PaymentValidator
    }

    class RazorpayPayment {
        +pay(amount)
    }

    class RazorpayRefund {
        +refund(transactionId)
    }

    class RazorpayValidator {
        +validate()
    }

    class StripePayment {
        +pay(amount)
    }

    class StripeRefund {
        +refund(transactionId)
    }

    class StripeValidator {
        +validate()
    }

    Payment <|.. RazorpayPayment
    Payment <|.. StripePayment

    Refund <|.. RazorpayRefund
    Refund <|.. StripeRefund

    PaymentValidator <|.. RazorpayValidator
    PaymentValidator <|.. StripeValidator

    PaymentFactory <|.. RazorpayFactory
    PaymentFactory <|.. StripeFactory

    RazorpayFactory ..> RazorpayPayment : creates
    RazorpayFactory ..> RazorpayRefund : creates
    RazorpayFactory ..> RazorpayValidator : creates

    StripeFactory ..> StripePayment : creates
    StripeFactory ..> StripeRefund : creates
    StripeFactory ..> StripeValidator : creates
```

---

# 5. How the client uses it

The client doesn't know about:

```text
RazorpayPayment
StripePayment
RazorpayRefund
StripeRefund
```

It only knows:

```java
PaymentFactory factory;
```

For Razorpay:

```java
PaymentFactory factory = new RazorpayFactory();

Payment payment = factory.createPayment();
Refund refund = factory.createRefund();
PaymentValidator validator = factory.createValidator();
```

For Stripe:

```java
PaymentFactory factory = new StripeFactory();

Payment payment = factory.createPayment();
Refund refund = factory.createRefund();
PaymentValidator validator = factory.createValidator();
```

---

# 6. The important benefit

Look at this:

```text
RazorpayFactory
      |
      +---- RazorpayPayment
      |
      +---- RazorpayRefund
      |
      +---- RazorpayValidator
```

Everything belongs to the **Razorpay family**.

And:

```text
StripeFactory
      |
      +---- StripePayment
      |
      +---- StripeRefund
      |
      +---- StripeValidator
```

Everything belongs to the **Stripe family**.

The client doesn't accidentally mix them.

---

# 7. Why not just use multiple normal factories?

You could do:

```java
Payment payment =
        PaymentFactory.create("RAZORPAY");

Refund refund =
        RefundFactory.create("STRIPE");
```

Now you've accidentally created:

```text
Razorpay Payment
       +
Stripe Refund
```

Maybe that's invalid because the transaction/refund APIs need to belong to the same provider.

With Abstract Factory:

```java
PaymentFactory factory = new RazorpayFactory();

Payment payment = factory.createPayment();
Refund refund = factory.createRefund();
```

The family is naturally consistent:

```text
             RazorpayFactory
                  |
           ┌──────┴──────┐
           ↓             ↓
   RazorpayPayment   RazorpayRefund
```

---

# 8. Full payment-system picture

```mermaid
flowchart TD

    A[CheckoutService] --> B[PaymentFactory]

    B --> C{Selected Provider}

    C -->|Razorpay| D[RazorpayFactory]
    C -->|Stripe| E[StripeFactory]

    D --> F[RazorpayPayment]
    D --> G[RazorpayRefund]
    D --> H[RazorpayValidator]

    E --> I[StripePayment]
    E --> J[StripeRefund]
    E --> K[StripeValidator]
```

The client essentially says:

```java
PaymentFactory factory = getFactory(provider);
```

Then:

```java
Payment payment = factory.createPayment();
Refund refund = factory.createRefund();
```

It doesn't care which concrete implementation it gets.

---

# 9. Factory vs Abstract Factory in this payment example

### Simple Factory

```text
                    PaymentFactory
                         |
          ┌──────────────┼──────────────┐
          ↓              ↓              ↓
        UPI            Card        NetBanking
```

Question being answered:

> **Which Payment object should I create?**

---

### Abstract Factory

```text
                    PaymentFactory
                    /             \
                   /               \
          RazorpayFactory       StripeFactory
             /       \             /       \
            ↓         ↓           ↓         ↓
       Payment     Refund      Payment     Refund
       (RZP)       (RZP)       (Stripe)    (Stripe)
```

Question being answered:

> **Which provider family am I using, and give me all the related objects from that family.**

---

## ⭐ Interview answer

If interviewer asks:

**"Why would you use Abstract Factory in a payment system?"**

You can say:

> "If I only need to create different payment types like UPI, Card, or Net Banking, a simple Factory is sufficient. But if my system supports multiple payment providers such as Razorpay and Stripe, and each provider has its own Payment, Refund, Validator, and other related implementations, I can use Abstract Factory. Each concrete factory represents a provider family and creates a consistent set of related objects, preventing the client from accidentally mixing implementations from different providers."

That's the **real reason Abstract Factory exists**.