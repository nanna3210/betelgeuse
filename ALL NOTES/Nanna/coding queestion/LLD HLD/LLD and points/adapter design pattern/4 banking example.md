---
notion_page_id: 3f5db6aa-17a8-81a9-907a-e0f51ddb3a06
---
The **Adapter Design Pattern** allows **two incompatible interfaces to work together**. It is commonly used in banking when integrating **legacy systems**, **third-party payment gateways**, or **different bank APIs** without changing existing code.

---

# Real Banking Example

Suppose your banking application supports transferring money using your own bank's API.

## Existing Interface

```java
interface BankTransfer {
    void transfer(double amount);
}
```

Your application uses this interface everywhere.

---

## Existing Bank Implementation

```java
class HDFCBank implements BankTransfer {

    @Override
    public void transfer(double amount) {
        System.out.println("Transferred $" + amount + " using HDFC Bank");
    }
}
```

Client code:

```java
BankTransfer bank = new HDFCBank();
bank.transfer(1000);
```

Output:

```
Transferred $1000.0 using HDFC Bank
```

---

# Problem

Now your bank wants to integrate a third-party payment service like PayPal.

Their API looks like this:

```java
class PayPalService {

    public void sendPayment(double amount) {
        System.out.println("Transferred $" + amount + " using PayPal");
    }
}
```

Notice:

Your application expects

```java
transfer()
```

but PayPal provides

```java
sendPayment()
```

The interfaces don't match.

---

# Solution: Adapter

Create an adapter that converts one interface into another.

```java
class PayPalAdapter implements BankTransfer {

    private PayPalService payPalService;

    public PayPalAdapter(PayPalService payPalService) {
        this.payPalService = payPalService;
    }

    @Override
    public void transfer(double amount) {
        payPalService.sendPayment(amount);
    }
}
```

---

# Client Code

```java
public class Main {

    public static void main(String[] args) {

        BankTransfer hdfc = new HDFCBank();
        hdfc.transfer(500);

        BankTransfer paypal =
                new PayPalAdapter(new PayPalService());

        paypal.transfer(1200);
    }
}
```

Output

```
Transferred $500.0 using HDFC Bank
Transferred $1200.0 using PayPal
```

The client only knows about `BankTransfer`; it doesn't care whether the money goes through HDFC or PayPal.

---

# Banking Example with UPI

Imagine your banking application supports this interface:

```java
interface PaymentGateway {
    void pay(double amount);
}
```

Google Pay SDK provides

```java
class GooglePay {

    public void makePayment(double amount) {
        System.out.println("Google Pay : $" + amount);
    }
}
```

Adapter

```java
class GooglePayAdapter implements PaymentGateway {

    private GooglePay googlePay;

    public GooglePayAdapter(GooglePay googlePay) {
        this.googlePay = googlePay;
    }

    @Override
    public void pay(double amount) {
        googlePay.makePayment(amount);
    }
}
```

Now your banking application can use Google Pay without changing any existing code.

---

# UML Diagram

```text
                    Client
                      |
                      v
              +----------------+
              | BankTransfer   |  <-- Target Interface
              +----------------+
                      ^
                      |
          -------------------------
          |                       |
          |                       |
+----------------+      +----------------------+
| HDFCBank       |      | PayPalAdapter        |
+----------------+      +----------------------+
                               |
                               |
                               v
                      +------------------+
                      | PayPalService    |
                      +------------------+
```

---

# Where is Adapter used in Banking?

- Integrating **Visa**, **Mastercard**, or **RuPay** APIs.
    
- Supporting multiple **UPI providers** (Google Pay, PhonePe, BHIM).
    
- Connecting to **legacy core banking systems** with different interfaces.
    
- Integrating payment gateways like **Stripe** or **PayPal**.
    
- Wrapping third-party fraud detection or KYC services so the rest of the application uses a common interface.
    

---

# Difference Between Adapter and Facade

|Adapter|Facade|
|---|---|
|Makes incompatible interfaces work together|Simplifies a complex subsystem|
|Focuses on compatibility|Focuses on ease of use|
|Converts one interface into another|Provides a single entry point to many classes|

---

## Interview Answer (30 seconds)

> The Adapter Pattern is a structural design pattern that allows classes with incompatible interfaces to work together by introducing an adapter class. In banking, it is commonly used when integrating third-party payment gateways or legacy banking systems. The application continues to use its standard interface, while the adapter translates those calls into the third-party API's methods. This enables integration without modifying existing business logic, adhering to the Open/Closed Principle.