---
notion_page_id: 3f5db6aa-17a8-811b-8df8-e5ad2fa7cbd9
---


---

# Chapter 4 - Proxies (The Heart of Spring AOP)

If you remember only **one concept** from Spring AOP, let it be this:

> **Spring AOP is nothing but proxy-based method interception.**

Everything you've ever used in Spring—

- `@Transactional`
    
- `@Cacheable`
    
- `@Async`
    
- `@Retryable`
    
- Method Security
    
- Logging Aspects
    

—all work because Spring does **not** call your object directly. It places another object in front of your object.

That "another object" is called a **Proxy**.

---

## Let's Forget Spring for Five Minutes

Imagine you're the owner of a bank.

One day a customer comes to transfer ₹5,00,000.

Does the customer directly meet the banking server?

No.

The request goes through many checkpoints.

```
Customer

     │

Reception

     │

Security

     │

Token Verification

     │

Manager Approval

     │

Core Banking System
```

The Core Banking System never directly interacts with customers.

Someone always stands in front of it.

That middle layer is acting as a **proxy**.

A proxy simply means:

> **An object that controls access to another object.**

---

## Another Real-Life Example

Suppose you're a famous actor.

Do people call you directly?

No.

```
Producer

     │

Personal Manager

     │

Actor
```

The producer calls your manager.

Your manager decides

- Should this call be accepted?
    
- Should it be rejected?
    
- Should it be recorded?
    
- Should the schedule be checked?
    

Only then does the manager allow access.

The manager is a proxy.

Notice something interesting.

The producer thinks he is talking to the actor.

In reality, he is talking to the manager.

Exactly the same thing happens in Spring.

---

# Without a Proxy

Let's write the simplest Java class.

```java
public class PaymentService {

    public void transferMoney() {
        System.out.println("Money transferred");
    }
}
```

Now another class uses it.

```java
public class Main {

    public static void main(String[] args) {

        PaymentService service = new PaymentService();

        service.transferMoney();

    }
}
```

The execution flow is straightforward.

```
Main

   │

PaymentService

   │

transferMoney()
```

Nothing happens before the method.

Nothing happens after the method.

Java simply invokes the method.

---

Now suppose your manager says:

> Before every transfer, verify that the user is logged in.

A beginner usually writes this.

```java
public void transferMoney() {

    checkAuthentication();

    System.out.println("Money transferred");

}
```

It works.

The problem appears six months later.

---

Suppose your application grows.

Now you have

```java
AccountService
```

```java
LoanService
```

```java
CardService
```

```java
NotificationService
```

```java
CustomerService
```

Every service has 30 methods.

Every method begins with

```java
checkAuthentication();
```

Then another requirement arrives.

> Log every API call.

Now every method becomes

```java
checkAuthentication();

log();

businessLogic();
```

Then another requirement.

> Measure execution time.

Now every method becomes

```java
startTimer();

checkAuthentication();

log();

businessLogic();

stopTimer();
```

You have again created the scattering and tangling problem we discussed earlier.

---

## A Better Idea

Instead of modifying the business class, what if we create another class that sits in front of it?

Imagine this.

```java
public class PaymentService {

    public void transferMoney() {

        System.out.println("Money transferred");

    }

}
```

Instead of calling it directly,

we call another object.

```
Main

   │

PaymentServiceProxy

   │

PaymentService
```

Now the proxy decides what should happen.

---

## Writing Our First Proxy

Let's create one manually.

```java
public class PaymentServiceProxy {

    private PaymentService paymentService =
            new PaymentService();

    public void transferMoney() {

        System.out.println("Authentication");

        paymentService.transferMoney();

        System.out.println("Audit");

    }

}
```

Notice something carefully.

The original class never changed.

It still contains only business logic.

```java
public class PaymentService {

    public void transferMoney() {

        System.out.println("Money transferred");

    }

}
```

All the extra work is inside the proxy.

---

Now our main class becomes

```java
public class Main {

    public static void main(String[] args) {

        PaymentServiceProxy proxy =
                new PaymentServiceProxy();

        proxy.transferMoney();

    }

}
```

Output

```
Authentication

Money transferred

Audit
```

Did `PaymentService` know authentication happened?

No.

Did it know auditing happened?

No.

The business class remained completely unaware.

This is one of the most beautiful design ideas in software engineering.

---

## Let's Think Like the JVM

When Java executes

```java
proxy.transferMoney();
```

The JVM doesn't jump directly to the business method.

It executes the proxy first.

```
Caller

      │

Proxy.transferMoney()

      │

Authentication

      │

Logging

      │

Timer Start

      │

PaymentService.transferMoney()

      │

Timer Stop

      │

Audit

      │

Return
```

Now compare this with our earlier code where we mixed everything inside `PaymentService`.

The execution order is the same.

The difference is **where the code lives**.

Before AOP, all concerns lived inside the service.

With a proxy, the concerns live outside the service.

---

## Why Is This Better?

Suppose tomorrow your security team changes the authentication mechanism.

Without a proxy, you modify hundreds of methods.

With a proxy, you modify one place.

Every service immediately starts using the new authentication.

This is one of the main reasons frameworks love proxies.

---

## But There Is a Problem...

Imagine your application has **500 services**.

Are we going to write

```java
CustomerServiceProxy
```

```java
LoanServiceProxy
```

```java
PaymentServiceProxy
```

```java
NotificationServiceProxy
```

```java
FraudServiceProxy
```

manually?

Of course not.

That would be just another form of duplication.

This leads to the next major question:

> **Can Java generate proxy classes automatically at runtime?**

The answer is **yes**.

This is where **Dynamic Proxies** come into the picture, and that's exactly what Spring builds upon.

---

## What You've Learned So Far

At this point, you should have a mental model like this:

```
Your Code

        │

Spring Proxy

        │

Logging

Authentication

Transaction

Caching

Retry

Monitoring

        │

Actual Service Class

        │

Business Logic
```

Notice that the business class has no idea it's being wrapped. It simply executes its own code. The proxy is responsible for deciding what happens before and after each method call.

This idea—**wrapping an object to transparently add behavior without modifying its source code**—is the foundation of Spring AOP.

---

### In the next chapter, we'll answer one of the most common interview questions:

> **If Java objects are created using `new`, how can Spring secretly replace your object with a proxy?**

We'll build our own **Dynamic Proxy** using Java's `InvocationHandler` and `Proxy.newProxyInstance()`. Once you see that in action, the internal working of Spring AOP, `@Transactional`, and many other Spring features will become much clearer.