---
notion_page_id: 3f5db6aa-17a8-815b-85de-e9681b13ae75
---
I'm glad you're excited 😄. This chapter is one of those **"aha!" moments** in Spring. Once you understand it, you'll never forget it, and you'll be able to answer one of the most common Spring interview questions with confidence.

---

# Chapter 7 – The Self Invocation Problem (`@Transactional` Doesn't Work!)

This chapter explains **why Spring AOP sometimes appears to "fail"**, even though nothing is wrong with Spring.

Many developers spend hours debugging this issue.

Let's start with a real banking example.

---

## The Requirement

Suppose you're developing a banking application.

When a customer transfers money, you want the entire operation to happen within a database transaction.

So you write:

```java
@Service
public class PaymentService {

    @Transactional
    public void transferMoney() {

        debitAccount();

        creditAccount();

    }

}
```

Looks perfect.

You know Spring will

1. Start a transaction.
    
2. Execute `transferMoney()`.
    
3. Commit if everything succeeds.
    
4. Roll back if an exception occurs.
    

Simple.

Now let's understand **how** Spring actually makes that happen.

---

# What Spring Actually Creates

Remember from the previous chapter:

Spring **does not** put your original object into the IOC container.

Instead, it creates something similar to this.

```text
                    IOC Container

                         │

         PaymentService$$SpringProxy

                         │

                 PaymentService
```

Whenever someone asks Spring for `PaymentService`, they receive the **proxy**.

Not the real object.

---

Imagine the proxy looks like this.

```java
class PaymentServiceProxy extends PaymentService {

    @Override
    public void transferMoney() {

        beginTransaction();

        super.transferMoney();

        commitTransaction();

    }

}
```

Again...

You never wrote this class.

Spring generated something equivalent.

---

# External Call

Now imagine a controller.

```java
@RestController
public class PaymentController {

    @Autowired
    private PaymentService paymentService;

    @PostMapping("/transfer")
    public void transfer() {

        paymentService.transferMoney();

    }

}
```

Question:

Who is `paymentService`?

Not your original object.

It is actually

```text
PaymentServiceProxy
```

Let's follow the execution.

```text
Client

   │

Controller

   │

PaymentServiceProxy

   │

beginTransaction()

   │

PaymentService.transferMoney()

   │

commitTransaction()
```

Everything works beautifully.

---

# Now Let's Make the Code More Realistic

In enterprise applications, methods often call other methods.

Suppose your service grows.

```java
@Service
public class PaymentService {

    public void processPayment() {

        transferMoney();

    }

    @Transactional
    public void transferMoney() {

        System.out.println("Business Logic");

    }

}
```

Looks innocent.

Now the controller calls

```java
paymentService.processPayment();
```

Most developers expect

```
processPayment()

↓

transferMoney()

↓

Transaction Starts
```

But that is **not** what happens.

---

# Let's Trace Every Object

The controller still holds

```text
PaymentServiceProxy
```

So the first call is

```text
Controller

      │

PaymentServiceProxy.processPayment()
```

Now here's the important part.

The proxy doesn't override `processPayment()` because it isn't transactional.

So it simply forwards the call.

```text
Controller

      │

Proxy

      │

Real PaymentService.processPayment()
```

Now we are **inside the real object**.

---

Inside the real object we execute

```java
transferMoney();
```

Ask yourself a question.

Who receives this call?

The proxy?

Or the current object?

The answer is:

**The current object.**

In Java,

```java
transferMoney();
```

is equivalent to

```java
this.transferMoney();
```

This is a core Java concept—not a Spring concept.

---

Let's prove it.

Suppose we write

```java
public class Calculator {

    public void add() {

        multiply();

    }

    public void multiply() {

        System.out.println("Multiply");

    }

}
```

The JVM treats

```java
multiply();
```

exactly as

```java
this.multiply();
```

The keyword `this` is simply implied.

---

Now go back to our service.

```java
public void processPayment() {

    transferMoney();

}
```

The JVM internally sees

```java
public void processPayment() {

    this.transferMoney();

}
```

Who is `this`?

The **real PaymentService object**.

Not the proxy.

This is the entire reason the problem exists.

---

# The Complete Call Flow

Read this slowly.

```text
Controller

      │

Spring Proxy

      │

Real PaymentService.processPayment()

      │

this.transferMoney()

      │

Real PaymentService.transferMoney()

      │

Business Logic
```

Did the execution pass through the proxy a second time?

No.

Therefore

```text
beginTransaction()
```

was never called.

The transaction advice never had a chance to execute.

---

# This Is the Most Important Diagram in Spring AOP

### Case 1 — External Call

```text
Controller

     │

Spring Proxy

     │

Transaction Begins

     │

Real Method

     │

Commit
```

Everything works.

---

### Case 2 — Internal Call

```text
Controller

     │

Spring Proxy

     │

Real processPayment()

     │

this.transferMoney()

     │

Real transferMoney()

     │

Business Logic
```

Notice something missing?

The proxy.

It disappeared.

---

# Why Doesn't Spring Intercept `this`?

Because Spring AOP is **proxy-based**.

It can only intercept calls that go **through the proxy**.

Once execution has entered the real object, Spring is no longer involved.

Think of it like airport security.

When you enter the airport, you pass through security.

```text
Passenger

↓

Security Check

↓

Airport
```

Once you're already inside the airport,

walking from Gate A to Gate B does **not** require passing security again.

Similarly,

once execution has entered the real object,

calling another method on `this` never goes back through the proxy.

---

# Let's See It Visually

Imagine two objects.

```text
+---------------------------+
| PaymentServiceProxy       |
+---------------------------+

            |

            v

+---------------------------+
| PaymentService            |
+---------------------------+
```

External calls go here:

```text
Client

↓

Proxy

↓

Real Object
```

Internal calls stay here:

```text
Real Object

↓

this.otherMethod()

↓

Real Object
```

The proxy is bypassed completely.

---

# Common Interview Question

**Interviewer:**

> Why doesn't `@Transactional` work during self-invocation?

A strong answer is:

> Spring implements `@Transactional` using proxies. Only method calls that pass through the proxy are intercepted. During self-invocation, one method calls another using `this`, which invokes the target object directly instead of the proxy. Since the proxy is bypassed, the transaction advice is never executed.

Notice that this explanation is rooted in **Java object references**, not just Spring annotations.

---

# How Do We Solve It?

There are several approaches, each with trade-offs.

### Solution 1 — Move the Transactional Method to Another Bean (Recommended)

Instead of

```java
PaymentService
```

doing everything,

split the responsibilities.

```text
PaymentController

       │

PaymentService

       │

TransferService
```

`PaymentService`

```java
@Service
public class PaymentService {

    @Autowired
    private TransferService transferService;

    public void processPayment() {

        transferService.transferMoney();

    }

}
```

`TransferService`

```java
@Service
public class TransferService {

    @Transactional
    public void transferMoney() {

        System.out.println("Business Logic");

    }

}
```

Now the call is

```text
Controller

↓

PaymentService

↓

Spring Proxy (TransferService)

↓

Real TransferService
```

The proxy is involved again, so transactions work correctly.

This is the approach you'll see most often in well-designed enterprise applications because it also improves separation of responsibilities.

---

### Solution 2 — Inject the Proxy into Itself

Spring can inject the proxied bean back into the class.

```java
@Service
public class PaymentService {

    @Autowired
    private PaymentService self;

    public void processPayment() {

        self.transferMoney();

    }

    @Transactional
    public void transferMoney() {

    }

}
```

Now the call goes through the proxy.

This works, but many teams avoid it because it creates a self-dependency and can make the design less intuitive.

---

### Solution 3 — Use `AopContext.currentProxy()`

Spring can expose the current proxy.

```java
((PaymentService) AopContext.currentProxy())
        .transferMoney();
```

This also routes the call through the proxy.

However, it tightly couples your business code to Spring AOP infrastructure, so it's generally reserved for special cases.

---

### Solution 4 — Use AspectJ Weaving

Remember our earlier discussion?

Spring AOP is **proxy-based**.

AspectJ can weave advice directly into the bytecode.

Because AspectJ modifies the method execution itself, even self-invocation can be intercepted.

This is one reason AspectJ is more powerful than Spring AOP, though it comes with added complexity.

---

# The Big Picture

Everything you've learned so far now fits together:

- **Proxy**: The object Spring exposes instead of your original bean.
    
- **Advice**: The extra logic (transaction, logging, security, etc.).
    
- **Pointcut**: Decides which methods should receive that advice.
    
- **Self-invocation**: Skips the proxy because the call stays inside the target object.
    

Once you internalize that **"the proxy only sees calls that pass through it"**, many Spring behaviors become easy to explain.

---

## Next Chapter (One of My Favorites)

Now that you understand proxies and self-invocation, we're finally ready to build **real Spring AOP**.

We'll create our own aspect from scratch and learn:

- What `@Aspect` actually does internally.
    
- How `@Before`, `@After`, `@AfterReturning`, `@AfterThrowing`, and `@Around` are executed.
    
- The exact execution order when multiple advices are applied.
    
- What `JoinPoint` and `ProceedingJoinPoint` really contain at runtime.
    
- How to inspect method names, arguments, return values, and exceptions dynamically.
    

This is where you'll start writing production-grade aspects like logging, auditing, performance monitoring, and security checks.