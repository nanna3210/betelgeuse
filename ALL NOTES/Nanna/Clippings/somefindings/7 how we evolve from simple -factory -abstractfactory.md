---
notion_page_id: 3f5db6aa-17a8-811c-a6be-da0aa92105d6
---
Absolutely. Let's build this **as if we're developing the payment system step by step**, and let the requirements become more complex.

The important thing is to understand **why Abstract Factory appears later**. You don't start with Abstract Factory. You start with a simple problem, solve it with Factory, and then a **new requirement exposes a limitation**.

---

# Step 1 — Original code: no Factory

Suppose initially our application only supports UPI and Card.

We have:

```java
public interface Payment {
    void pay(double amount);
}
```

Two implementations:

```java
public class UpiPayment implements Payment {

    @Override
    public void pay(double amount) {
        System.out.println("Paying ₹" + amount + " using UPI");
    }
}
```

```java
public class CardPayment implements Payment {

    @Override
    public void pay(double amount) {
        System.out.println("Paying ₹" + amount + " using Card");
    }
}
```

Now our service directly creates them.

```java
public class OrderService {

    public void checkout(String paymentType, double amount) {

        Payment payment;

        if (paymentType.equals("UPI")) {
            payment = new UpiPayment();
        } else if (paymentType.equals("CARD")) {
            payment = new CardPayment();
        } else {
            throw new IllegalArgumentException("Unsupported payment type");
        }

        payment.pay(amount);
    }
}
```

### What's wrong?

`OrderService` knows about:

```java
new UpiPayment()
new CardPayment()
```

So:

```text
OrderService
    |
    +----> UpiPayment
    |
    +----> CardPayment
```

The business service is coupled to concrete implementations.

---

# Step 2 — We introduce Factory

We say:

> "Object creation shouldn't be OrderService's responsibility."

So we create:

```java
public class PaymentFactory {

    public static Payment createPayment(String type) {

        if (type.equals("UPI")) {
            return new UpiPayment();
        }

        if (type.equals("CARD")) {
            return new CardPayment();
        }

        throw new IllegalArgumentException("Unsupported payment type");
    }
}
```

Now `OrderService` becomes:

```java
public class OrderService {

    public void checkout(String paymentType, double amount) {

        Payment payment =
                PaymentFactory.createPayment(paymentType);

        payment.pay(amount);
    }
}
```

Now:

```text
                   PaymentFactory
                  /       |       \
                 ↓        ↓        ↓
             UpiPayment CardPayment ...
                  ↑
                  |
             OrderService
```

`OrderService` no longer knows how the concrete payment object is created.

### Great!

For this requirement, **Factory is exactly what we need**.

---

# Step 3 — New requirement arrives

Now the business says:

> "We don't want to support only payment. We also need refunds."

So we create:

```java
public interface Refund {
    void refund(String transactionId);
}
```

Razorpay might have:

```java
public class RazorpayRefund implements Refund {

    @Override
    public void refund(String transactionId) {
        System.out.println(
            "Refunding transaction through Razorpay"
        );
    }
}
```

Stripe might have:

```java
public class StripeRefund implements Refund {

    @Override
    public void refund(String transactionId) {
        System.out.println(
            "Refunding transaction through Stripe"
        );
    }
}
```

And now the business says:

> "We support Razorpay and Stripe."

So payment implementations become:

```text
RazorpayPayment
StripePayment
```

and refunds:

```text
RazorpayRefund
StripeRefund
```

Our classes now look like:

```text
Payment
 ├── RazorpayPayment
 └── StripePayment


Refund
 ├── RazorpayRefund
 └── StripeRefund
```

---

# Step 4 — Our original PaymentFactory is no longer enough

Our old Factory was:

```java
public class PaymentFactory {

    public static Payment createPayment(String type) {

        if (type.equals("UPI")) {
            return new UpiPayment();
        }

        if (type.equals("CARD")) {
            return new CardPayment();
        }

        ...
    }
}
```

But now we need:

```text
Payment
+
Refund
```

We could create another factory:

```java
RefundFactory
```

So we end up with:

```java
Payment payment =
    PaymentFactory.createPayment("RAZORPAY");

Refund refund =
    RefundFactory.createRefund("RAZORPAY");
```

This works.

But now look at the problem.

---

# Step 5 — The client has to coordinate the factories

Our service now does this:

```java
public class OrderService {

    public void checkout(String provider) {

        Payment payment =
            PaymentFactory.createPayment(provider);

        Refund refund =
            RefundFactory.createRefund(provider);
    }
}
```

The client is responsible for saying:

```text
PaymentFactory → RAZORPAY
RefundFactory  → RAZORPAY
```

But someone can accidentally write:

```java
Payment payment =
    PaymentFactory.createPayment("RAZORPAY");

Refund refund =
    RefundFactory.createRefund("STRIPE");
```

Now:

```text
Razorpay Payment
       +
Stripe Refund
```

That's potentially an invalid combination.

---

# Step 6 — Business gives us another requirement

The business now says:

> "When we select a payment provider, all payment-related components must belong to that provider."

For example:

### Razorpay

```text
Razorpay
   ├── Payment
   ├── Refund
   └── Receipt
```

### Stripe

```text
Stripe
   ├── Payment
   ├── Refund
   └── Receipt
```

We want to say:

```java
PaymentFactory factory =
        new RazorpayFactory();
```

And then:

```java
Payment payment = factory.createPayment();
Refund refund = factory.createRefund();
Receipt receipt = factory.createReceipt();
```

All three should automatically be Razorpay implementations.

**This is the point where Abstract Factory becomes useful.**

---

# Step 7 — First create the product interfaces

We have three kinds of products.

### Product 1 — Payment

```java
public interface Payment {

    void pay(double amount);
}
```

### Product 2 — Refund

```java
public interface Refund {

    void refund(String transactionId);
}
```

### Product 3 — Receipt

```java
public interface Receipt {

    void generate(String transactionId);
}
```

These are our **abstract products**.

---

# Step 8 — Create Razorpay implementations

### RazorpayPayment

```java
public class RazorpayPayment implements Payment {

    @Override
    public void pay(double amount) {
        System.out.println(
            "Payment through Razorpay: ₹" + amount
        );
    }
}
```

### RazorpayRefund

```java
public class RazorpayRefund implements Refund {

    @Override
    public void refund(String transactionId) {
        System.out.println(
            "Refund through Razorpay: " + transactionId
        );
    }
}
```

### RazorpayReceipt

```java
public class RazorpayReceipt implements Receipt {

    @Override
    public void generate(String transactionId) {
        System.out.println(
            "Razorpay receipt: " + transactionId
        );
    }
}
```

So:

```text
Razorpay family

RazorpayPayment
RazorpayRefund
RazorpayReceipt
```

---

# Step 9 — Create Stripe implementations

### StripePayment

```java
public class StripePayment implements Payment {

    @Override
    public void pay(double amount) {
        System.out.println(
            "Payment through Stripe: ₹" + amount
        );
    }
}
```

### StripeRefund

```java
public class StripeRefund implements Refund {

    @Override
    public void refund(String transactionId) {
        System.out.println(
            "Refund through Stripe: " + transactionId
        );
    }
}
```

### StripeReceipt

```java
public class StripeReceipt implements Receipt {

    @Override
    public void generate(String transactionId) {
        System.out.println(
            "Stripe receipt: " + transactionId
        );
    }
}
```

Now:

```text
Stripe family

StripePayment
StripeRefund
StripeReceipt
```

---

# Step 10 — Now create the Abstract Factory

This is the most important class.

```java
public interface PaymentProviderFactory {

    Payment createPayment();

    Refund createRefund();

    Receipt createReceipt();
}
```

Notice what this interface says.

It says:

> Any payment provider factory must be capable of creating the complete set of payment-related objects.

It doesn't create anything itself.

It defines the **family of products**.

---

# Step 11 — Razorpay Factory

```java
public class RazorpayFactory
        implements PaymentProviderFactory {

    @Override
    public Payment createPayment() {
        return new RazorpayPayment();
    }

    @Override
    public Refund createRefund() {
        return new RazorpayRefund();
    }

    @Override
    public Receipt createReceipt() {
        return new RazorpayReceipt();
    }
}
```

Notice what this guarantees.

If you have:

```java
PaymentProviderFactory factory =
        new RazorpayFactory();
```

then:

```java
factory.createPayment();
```

returns:

```text
RazorpayPayment
```

and:

```java
factory.createRefund();
```

returns:

```text
RazorpayRefund
```

and:

```java
factory.createReceipt();
```

returns:

```text
RazorpayReceipt
```

Everything belongs to the same family.

---

# Step 12 — Stripe Factory

```java
public class StripeFactory
        implements PaymentProviderFactory {

    @Override
    public Payment createPayment() {
        return new StripePayment();
    }

    @Override
    public Refund createRefund() {
        return new StripeRefund();
    }

    @Override
    public Receipt createReceipt() {
        return new StripeReceipt();
    }
}
```

Now we have:

```text
PaymentProviderFactory
        ↑
        |
   ┌────┴─────┐
   |          |
   ↓          ↓
Razorpay    Stripe
Factory     Factory
```

Each factory creates its own family.

---

# Step 13 — The complete class diagram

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

    class Receipt {
        <<interface>>
        +generate(transactionId)
    }

    class PaymentProviderFactory {
        <<interface>>
        +createPayment() Payment
        +createRefund() Refund
        +createReceipt() Receipt
    }

    class RazorpayFactory {
        +createPayment() Payment
        +createRefund() Refund
        +createReceipt() Receipt
    }

    class StripeFactory {
        +createPayment() Payment
        +createRefund() Refund
        +createReceipt() Receipt
    }

    class RazorpayPayment {
        +pay(amount)
    }

    class RazorpayRefund {
        +refund(transactionId)
    }

    class RazorpayReceipt {
        +generate(transactionId)
    }

    class StripePayment {
        +pay(amount)
    }

    class StripeRefund {
        +refund(transactionId)
    }

    class StripeReceipt {
        +generate(transactionId)
    }

    Payment <|.. RazorpayPayment
    Payment <|.. StripePayment

    Refund <|.. RazorpayRefund
    Refund <|.. StripeRefund

    Receipt <|.. RazorpayReceipt
    Receipt <|.. StripeReceipt

    PaymentProviderFactory <|.. RazorpayFactory
    PaymentProviderFactory <|.. StripeFactory

    RazorpayFactory ..> RazorpayPayment : creates
    RazorpayFactory ..> RazorpayRefund : creates
    RazorpayFactory ..> RazorpayReceipt : creates

    StripeFactory ..> StripePayment : creates
    StripeFactory ..> StripeRefund : creates
    StripeFactory ..> StripeReceipt : creates
```

---

# Step 14 — Now look at the client

This is the beautiful part.


Our `OrderService` doesn't know:

```text
RazorpayPayment
StripePayment
RazorpayRefund
StripeRefund
RazorpayReceipt
StripeReceipt
```

It only knows:

```java
PaymentProviderFactory
```

Code:

```java
public class OrderService {

    private final PaymentProviderFactory factory;

    public OrderService(PaymentProviderFactory factory) {
        this.factory = factory;
    }

    public void checkout(double amount) {

        Payment payment = factory.createPayment();

        Refund refund = factory.createRefund();

        Receipt receipt = factory.createReceipt();

        payment.pay(amount);

        receipt.generate("TXN123");
    }
}
```

---

# Step 15 — Using Razorpay

```java
PaymentProviderFactory factory =
        new RazorpayFactory();

OrderService service =
        new OrderService(factory);

service.checkout(1000);
```

The objects created are:

```text
RazorpayFactory
      |
      ├── createPayment()
      │       ↓
      │   RazorpayPayment
      │
      ├── createRefund()
      │       ↓
      │   RazorpayRefund
      │
      └── createReceipt()
              ↓
          RazorpayReceipt
```

---

# Step 16 — Switching to Stripe

Nothing in `OrderService` changes.

Just change:

```java
PaymentProviderFactory factory =
        new StripeFactory();
```

Now:

```text
StripeFactory
      |
      ├── StripePayment
      ├── StripeRefund
      └── StripeReceipt
```

That's the power.

---

# The evolution is what you should remember

## Version 1 — Direct creation

```text
OrderService
     |
     ├── new UpiPayment()
     └── new CardPayment()
```

Problem:

> Client knows concrete classes.

---

## Version 2 — Factory

```text
OrderService
     |
     ↓
PaymentFactory
     |
     ├── UpiPayment
     └── CardPayment
```

Problem solved:

> Creation of **one product type** is centralized.

---

## Version 3 — New requirement

Now we have:

```text
Payment
Refund
Receipt
```

and each has:

```text
Razorpay implementation
Stripe implementation
```

Now we have **families**.

```text
Razorpay                    Stripe
   |                          |
   ├── Payment                ├── Payment
   ├── Refund                 ├── Refund
   └── Receipt                └── Receipt
```

We need to select a **family**, not just one object.

---

## Version 4 — Abstract Factory

```text
                    PaymentProviderFactory
                         /            \
                        /              \
                       ↓                ↓
               RazorpayFactory     StripeFactory
                   /   |   \          /  |   \
                  ↓    ↓    ↓        ↓   ↓    ↓
              Payment Refund Receipt Payment Refund Receipt
```

Now the client makes **one decision**:

```java
new RazorpayFactory()
```

And that decision determines the entire family.

---

# 🔥 The key insight

Don't think:

> "Why do I need another Factory?"

Think:

### Factory

```text
I need ONE product.

"Give me a Payment."

       ↓

PaymentFactory

       ↓

RazorpayPayment
```

### Abstract Factory

```text
I need a RELATED SET of products.

"Give me the Razorpay payment ecosystem."

       ↓

RazorpayFactory

       ↓        ↓        ↓
   Payment    Refund   Receipt
```

So **Abstract Factory is useful when your problem changes from:**

> **"Which object should I create?"**

to:

> **"Which family of related objects should I use?"**

And that's why you don't necessarily introduce Abstract Factory at the beginning. **The original Factory solves the original problem. The Abstract Factory becomes valuable when the system gains multiple related product types that must remain consistent with one another.**