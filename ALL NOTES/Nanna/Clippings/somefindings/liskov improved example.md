---
notion_page_id: 3f5db6aa-17a8-813c-837b-cc9e62f176ff
---
Exactly — introducing an **interface layer hierarchy** is a clean way to respect LSP while modeling different payment capabilities. Let’s sketch how that looks:

---

## 🧩 Layered Interface Design

### 1. Base Interface

```java
public interface Payment {
    void pay(double amount);
}
```

This defines the **common contract**: any valid payment must be able to process `pay()`.

---

### 2. Specialized Interfaces

Instead of forcing all payment types into one interface, split them:

```java
public interface OnlinePayment extends Payment {
    void authenticate();
}

public interface OfflinePayment extends Payment {
    void generateReceipt();
}
```

- **OnlinePayment** → for credit cards, UPI, PayPal, etc.
- **OfflinePayment** → for cash, cheque, POS transactions.

---

### 3. Concrete Classes

```java
public class CreditCardPayment implements OnlinePayment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " via Credit Card");
    }
    @Override
    public void authenticate() {
        System.out.println("Authenticating credit card...");
    }
}

public class UPIPayment implements OnlinePayment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " via UPI");
    }
    @Override
    public void authenticate() {
        System.out.println("Authenticating UPI...");
    }
}

public class CashPayment implements OfflinePayment {
    @Override
    public void pay(double amount) {
        System.out.println("Paid " + amount + " in cash at store");
    }
    @Override
    public void generateReceipt() {
        System.out.println("Receipt generated for cash payment");
    }
}
```

---

## 🧠 Why This Fixes LSP

- Each subclass **only promises what it can actually do**.
- No subclass throws “unsupported” exceptions.
- Client code can safely substitute any `OnlinePayment` where online payments are expected, and any `OfflinePayment` where offline payments are expected.
- The hierarchy is **clear, extensible, and respects contracts**.

---

## 📊 Example Usage

```java
public class PaymentProcessor {
    public void processOnline(OnlinePayment payment, double amount) {
        payment.authenticate();
        payment.pay(amount);
    }

    public void processOffline(OfflinePayment payment, double amount) {
        payment.pay(amount);
        payment.generateReceipt();
    }
}
```

---

✅ **In short:**  
By introducing **specialized interfaces**, you avoid mixing incompatible behaviors in one hierarchy. Online and offline payments are modeled separately, so substitution works naturally without breaking expectations.

---

Would you like me to **draw a diagram of this layered interface hierarchy** (Payment → OnlinePayment/OfflinePayment → concrete classes) so you can visualize the structure clearly?

```mermaid 
classDiagram
    %% Base Interface
    class Payment {
        +pay(double amount)
    }

    %% Specialized Interfaces
    class OnlinePayment {
        +authenticate()
    }
    class OfflinePayment {
        +generateReceipt()
    }

    %% Relationships
    Payment <|-- OnlinePayment
    Payment <|-- OfflinePayment

    %% Concrete Classes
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

    %% Implementations
    OnlinePayment <|.. CreditCardPayment
    OnlinePayment <|.. UPIPayment
    OfflinePayment <|.. CashPayment

```


## next the main 



```mermaid
classDiagram
    %% Base Interfaces
    class Payment {
        +pay(double amount)
    }
    class OnlinePayment {
        +authenticate()
    }
    class OfflinePayment {
        +generateReceipt()
    }

    %% Relationships
    Payment <|-- OnlinePayment
    Payment <|-- OfflinePayment

    %% Concrete Classes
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

    %% Implementations
    OnlinePayment <|.. CreditCardPayment
    OnlinePayment <|.. UPIPayment
    OfflinePayment <|.. CashPayment

    %% PaymentProcessor Class
    class PaymentProcessor {
        +processOnline(OnlinePayment payment, double amount)
        +processOffline(OfflinePayment payment, double amount)
    }

    %% Usage Relationships
    PaymentProcessor --> OnlinePayment : uses
    PaymentProcessor --> OfflinePayment : uses

```