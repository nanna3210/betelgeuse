---
notion_page_id: 3f5db6aa-17a8-8150-93d3-efa08d543d6f
---
Great pick 🙌 The **Adapter Design Pattern** is another **structural design pattern** — very common in integration work (Spring Boot, APIs, legacy systems).

---

# 🔌 Adapter Design Pattern

## 🎯 Intent

- Allow **incompatible interfaces** to work together.
    
- Acts as a **bridge** between existing code (**Adaptee**) and expected interface (**Target**).
    

👉 You have some class/library you can’t modify, but you want to use it in your system with a different interface.

---

## ⚠️ Problem

Suppose your system expects a method:

```java
interface PaymentProcessor {
    void pay(int amount);
}
```

But you get a third-party library with this class:

```java
class RazorpayGateway {
    public void makePayment(String currency, double amt) {
        System.out.println("Paid " + amt + " " + currency + " using Razorpay.");
    }
}
```

❌ The method signatures are incompatible.  
❌ You can’t change the library code.

---

## ✅ Solution (Adapter Pattern)

You write an **Adapter** that implements `PaymentProcessor` and internally calls `RazorpayGateway.makePayment()`.

---

## 🏗️ UML Structure

```
   Client ---> Target (interface) <--- Adapter ---> Adaptee
```

- **Target**: expected interface (`PaymentProcessor`).
    
- **Adaptee**: existing incompatible class (`RazorpayGateway`).
    
- **Adapter**: bridge between them.
    

---

## 🔑 Example – Payment System

### Step 1: Target Interface

```java
public interface PaymentProcessor {
    void pay(int amount);
}
```

---

### Step 2: Adaptee (3rd party class)

```java
public class RazorpayGateway {
    public void makePayment(String currency, double amt) {
        System.out.println("Paid " + amt + " " + currency + " using Razorpay.");
    }
}
```

---

### Step 3: Adapter

```java
public class RazorpayAdapter implements PaymentProcessor {
    private RazorpayGateway razorpay = new RazorpayGateway();

    @Override
    public void pay(int amount) {
        // Adapter logic: converting int to double, INR as currency
        razorpay.makePayment("INR", (double) amount);
    }
}
```

---

### Step 4: Client Code

```java
public class AdapterPatternDemo {
    public static void main(String[] args) {
        PaymentProcessor processor = new RazorpayAdapter();
        processor.pay(500); // Client uses PaymentProcessor, unaware of Razorpay
    }
}
```

---

### 🖨️ Output

```
Paid 500.0 INR using Razorpay.
```

---

## 🔑 Key Takeaways

- Use **Adapter** when you want to **reuse existing code/library** that doesn’t fit your interface.
    
- Makes code **flexible** and **extensible**.
    
- Client talks only to the **Target interface**, not the actual library.
    

---

## 🔧 Real-World Examples

1. **Java IO Streams** – `InputStreamReader` adapts `InputStream` to `Reader`.
    
2. **Spring Boot** – `WebMvcConfigurerAdapter` adapts configuration methods.
    
3. **Legacy system integration** – new API calls old service via adapter.
    
4. **Payment gateways, messaging systems** – adapters wrap third-party SDKs.
    

---

👉 Do you want me to extend this into a **Spring Boot example** (like a service that supports multiple payment providers via adapters: Razorpay, Stripe, PayPal)?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

