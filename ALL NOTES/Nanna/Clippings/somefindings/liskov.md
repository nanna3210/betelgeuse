---
notion_page_id: 3f5db6aa-17a8-819b-9d0b-ed3a64b9ac97
---
Alright Nav, let’s break down the **Liskov Substitution Principle (LSP)** problem and resolve it with a **payment example**.

---

## 🔑 What is LSP?

The **Liskov Substitution Principle** (the “L” in SOLID) says:

> _Objects of a superclass should be replaceable with objects of its subclasses without breaking the application._

In other words, if you have a base class `Payment`, any subclass (`CreditCardPayment`, `UPIPayment`, `PayPalPayment`) should behave consistently when used in place of `Payment`.  
If a subclass changes expected behavior or throws errors in normal usage, it **violates LSP**.

---

## ⚠️ Example of LSP Violation

```java
class Payment {
    public void pay(double amount) {
        System.out.println("Processing payment of " + amount);
    }
}

class CreditCardPayment extends Payment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " via Credit Card");
    }
}

class CashPayment extends Payment {
    @Override
    public void pay(double amount) {
        throw new UnsupportedOperationException("Cash payment not supported online!");
    }
}
```

### Problem:

- `CashPayment` inherits from `Payment`, but calling `pay()` throws an exception.
- This breaks the expectation that **all `Payment` subclasses can process a payment**.
- If client code uses `Payment` polymorphically, substituting `CashPayment` causes runtime errors → **LSP violation**.

---

## ✅ Correct LSP-Compliant Design

### Step 1: Define a proper abstraction

```java
interface Payment {
    void pay(double amount);
}
```

### Step 2: Implement valid subclasses

```java
class CreditCardPayment implements Payment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " via Credit Card");
    }
}

class UPIPayment implements Payment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " via UPI");
    }
}
```

### Step 3: Handle unsupported cases separately

Instead of forcing `CashPayment` into the hierarchy, treat it differently:

```java
class CashPayment {
    public void payOffline(double amount) {
        System.out.println("Paid " + amount + " in cash at store");
    }
}
```

---

## 🧠 Key Insight

- **Bad design**: Forcing all payment types into one hierarchy, even if some don’t support the same operations.
- **Good design**: Only include subclasses that truly satisfy the contract of the base class/interface.
- **Result**: Any `Payment` subclass can be substituted without breaking client code.

---

## 📊 Payment Example in Action

```java
public class PaymentProcessor {
    public void process(Payment payment, double amount) {
        payment.pay(amount); // Works for CreditCardPayment, UPIPayment, PayPalPayment
    }
}

public static void main(String[] args) {
    PaymentProcessor processor = new PaymentProcessor();
    processor.process(new CreditCardPayment(), 500);
    processor.process(new UPIPayment(), 300);
}
```

Output:

```
Paid 500 via Credit Card
Paid 300 via UPI
```

No surprises, no exceptions → **LSP respected**.

---

✅ **In short:**  
The Liskov Substitution Principle ensures subclasses don’t break the expectations of their parent. In a payment system, only include payment types that can genuinely process payments in the `Payment` hierarchy. Unsupported types (like cash in an online system) should be modeled separately.

---

Would you like me to also show you a **diagram comparing the “bad” vs “good” payment hierarchy** so you can visualize how LSP violation vs compliance looks?