---
notion_page_id: 3f5db6aa-17a8-81ef-9944-dad83e471fc8
---
# Spring AOP Masterclass - Chapter 3

# How AOP Actually Works Internally

Now that you know **why** AOP exists, let's understand **how it works**.

This is the chapter where most developers get confused because they hear terms like:

- Aspect
    
- Advice
    
- Join Point
    
- Pointcut
    
- Weaving
    
- Proxy
    

without understanding how they fit together.

By the end of this chapter, you'll be able to explain AOP confidently in interviews.

---

# Big Picture

## What This Is Saying

When you call `paymentService.transferMoney()`, **you are not calling your class**. You are calling a **Spring proxy** — a separate object that stands in front of your class, runs the cross-cutting logic, and then calls your real method.

### The illusion vs. the reality

**What you think happens:**

```java
paymentService.transferMoney();   // → your PaymentServiceImpl.transferMoney()
```

**What actually happens:**

```java
paymentService.transferMoney();
// → Proxy.transferMoney()
//     → logging advice
//     → security check
//     → transaction begin
//     → real PaymentServiceImpl.transferMoney()
//     → transaction commit
// → returns to caller
```

Your code says `paymentService`, but the object bound to that variable is **the proxy**, not your `PaymentServiceImpl`. Spring replaced the bean in the container with the proxy.

### Who inserted the logging and transaction?

**Spring's proxy generation.** Not you, not your class, not the JVM.

Spring scanned your beans, found the aspects (`@Aspect`) and annotations (`@Transactional`, `@Cacheable`), and **built a proxy** that wraps your real object. The proxy's methods run the advice chain, then delegate to the real object.

### The key sentence: Spring never modifies your class

This is the most important idea in the whole chapter:

> **Spring never modifies your original class. It creates another object (a proxy) that stands in front of your class.**

Your `PaymentServiceImpl` **source code is unchanged**. Its `.class` file is **unchanged**. The bytecode is **unchanged**. Nothing was edited, rewritten, or "enhanced."

What changed is **what the Spring container returns** when someone asks for `PaymentService`:

```java
// What you wrote
@Service
public class PaymentServiceImpl implements PaymentService {
    public void transferMoney() {
        // your logic — untouched
    }
}

// What Spring puts in the container (conceptually)
PaymentService bean = new PaymentService$$Proxy(new PaymentServiceImpl());
```

The proxy **holds a reference** to your real object and **forwards** calls to it, inserting advice around them.

### The flow, as a diagram

```mermaid
sequenceDiagram
    participant C as Caller
    participant P as Spring Proxy
    participant L as Logging Advice
    participant S as Security Advice
    participant T as Transaction Advice
    participant R as Real PaymentServiceImpl

    C->>P: paymentService.transferMoney()
    activate P
    P->>L: log method call
    L-->>P: done
    P->>S: check permission
    S-->>P: done
    P->>T: begin transaction
    T-->>P: done
    P->>R: target.transferMoney()
    activate R
    R-->>P: result
    deactivate R
    P->>T: commit transaction
    T-->>P: done
    P-->>C: result
    deactivate P
```

Every arrow **between** the proxy and the real method is where advice runs. The caller never sees any of it.

### Why Spring does it this way

| Approach | What it means | Why Spring chose it |
|---|---|---|
| **Modify your class** | Rewrite the bytecode of `PaymentServiceImpl` | ❌ Invasive, breaks debugging, hard to undo |
| **Proxy** | Create a separate object in front | ✅ Non-invasive, your class stays clean |
| **AspectJ weaving** | Modify bytecode at compile/load time | ❌ More powerful but requires a special compiler/agent |

The proxy approach means **your class remains a plain Java class**. You can unit-test it without Spring. You can read it without wondering where the logging came from. The cross-cutting concerns live **outside** it.

### The consequence you already know: proxy limitations

Because it's a **proxy** (not a modification of your class), all the limitations follow:

- ❌ **Private methods** — the proxy can't override them → not intercepted
- ❌ **`final` / `static` methods** → not intercepted
- ❌ **Self-invocation** (`this.method()`) → bypasses the proxy → advice doesn't run
- ✅ **Public methods called through the proxy** → advice runs

These are not bugs — they are **direct consequences** of "Spring never modifies your class; it wraps it."

### The mental model to keep

```mermaid
flowchart LR
    Caller --> Proxy["Spring Proxy<br/>(logging, security, transaction)"]
    Proxy --> Real["Your real class<br/>(business logic only)"]
    style Proxy fill:#e0f0ff,stroke:#0066cc
    style Real fill:#e0ffe0,stroke:#009900
```

- **Blue** = the proxy — Spring-generated, holds cross-cutting concerns
- **Green** = your class — untouched, holds only business logic

The caller talks to **blue**. Blue talks to **green**. Green never knows blue exists.





---

# Let's Learn AOP Terminologies

## The Six Core AOP Terms — Explained Simply

These six terms are the **complete vocabulary** of Aspect-Oriented Programming. Every AOP concept is built from them. Let me define each one, then show how they fit together.

---

### 1. Aspect — the class

**A class that holds cross-cutting logic** — code that applies to many methods but doesn't belong to any single one.

```java
@Aspect
@Component
public class LoggingAspect {
    // advice + pointcuts live here
}
```

**Analogy:** the **Security Department** — it doesn't sell products, it watches over all departments.

**One-line:** *The module that contains the cross-cutting concern.*

---

### 2. Advice — the code that runs

**The actual logic** that executes at a specific moment. It answers *"what should run, and when?"*

| Advice | When it runs |
|---|---|
| `@Before` | Before the method |
| `@After` | After the method (always) |
| `@AfterReturning` | After normal return |
| `@AfterThrowing` | After an exception |
| `@Around` | Wraps the whole method |

```java
@Before("serviceMethods()")
public void logCall(JoinPoint jp) {     // ← this method body IS the advice
    log.info("Calling {}", jp.getSignature());
}
```

**Analogy:** the **security guard's action** — "check the ID" — not just the department, but the specific thing it does.

**One-line:** *The action performed at a join point.*

---

### 3. Join Point — the actual moment

**A specific point during execution where advice *can* be applied** — in Spring AOP, this is **always a method call**.

Every time a method is called, that call is a join point. At runtime, it's represented by the `JoinPoint` object passed to advice:

```java
public void logCall(JoinPoint jp) {
    jp.getSignature();   // which method
    jp.getArgs();        // what arguments
    jp.getTarget();      // the real object
}
```

**Analogy:** **"right now, someone is walking through the door"** — a specific moment in time.

**One-line:** *A specific method execution at runtime where advice can be inserted.*

**Important:** Spring AOP supports **only method-execution join points** — not field access, not constructor calls. (AspectJ supports more.)

---

### 4. Pointcut — the rule for *which* join points

**An expression that selects which join points to advise.** It answers *"where should the advice apply?"*

```java
@Pointcut("execution(* com.example.service.*.*(..))")
public void serviceMethods() {}
```

This rule matches **every method in every class in `com.example.service`**. Only calls matching this rule become join points for the advice.

**Analogy:** the **rule posted at the door** — "check ID for everyone entering the service floor" (not for the cafeteria).

**One-line:** *A predicate that matches join points — it decides where advice applies.*

---

### 5. Weaving — the process of connecting them

**The act of linking aspects to the target objects** — inserting the advice at the matched join points. Weaving answers *"how does the advice actually get attached?"*

Spring AOP weaves **at runtime**, by **creating a proxy**:

```java
// Conceptually, Spring does this at startup:
PaymentService proxy = new PaymentService$$Proxy(new PaymentServiceImpl(), aspects);
```

The proxy **intercepts** calls, runs the advice, then delegates to the real method. That interception **is** the weaving.

| Weaving time | How | Tool |
|---|---|---|
| **Runtime** | Proxy created at startup | **Spring AOP** (default) |
| Compile time | Bytecode modified during compilation | AspectJ compiler |
| Load time | Bytecode modified when class loads | AspectJ agent |

**Analogy:** the **process of installing the guard at the door** — connecting the Security Department's rule to the actual doorway.

**One-line:** *The process of applying aspects to target objects — in Spring, by creating a proxy at runtime.*

---

### 6. Target Object — the real class

**The original object** that holds the business logic — the one being advised. It is **never modified** by Spring.

```java
@Service
public class PaymentServiceImpl implements PaymentService {   // ← target object
    public void transferMoney() {
        // pure business logic — no logging, no transaction code
    }
}
```

The target is what the proxy **wraps** and **delegates to**. The caller thinks it's talking to the target, but it's actually talking to the proxy, which forwards to the target.

**Analogy:** the **employee at the desk** — the guard stands in front of them, but the employee does the actual work.

**One-line:** *The real object being advised — the proxy wraps it and delegates to it.*

---

### How All Six Fit Together

```mermaid
flowchart TD
    A["Aspect<br/>(LoggingAspect class)"] --> B["Pointcut<br/>WHERE?<br/>execution(* com.example.service.*.*(..))"]
    A --> C["Advice<br/>WHAT + WHEN?<br/>@Before / @After / @Around"]
    B --> D["Join Point<br/>the actual method call at runtime"]
    C --> D
    D --> E["Weaving<br/>HOW? Spring creates a proxy"]
    E --> F["Target Object<br/>the real PaymentServiceImpl"]
    E --> G["Proxy<br/>stands in front of target"]
    G --> F
```

**The flow in words:**

1. **Aspect** — a class defines a cross-cutting concern.
2. Inside it, a **Pointcut** says *where* (which methods).
3. Inside it, **Advice** says *what* to run and *when*.
4. At runtime, each matching method call is a **Join Point**.
5. **Weaving** connects the advice to the join points — Spring does this by creating a **proxy**.
6. The **Target Object** is the real class the proxy wraps and delegates to.

---

### A Concrete Trace

For this call:

```java
paymentService.transferMoney();
```

| Term | What it is in this call |
|---|---|
| **Aspect** | `LoggingAspect` (the class) |
| **Pointcut** | `execution(* com.example.service.*.*(..))` — matches `transferMoney()` |
| **Join Point** | The actual `transferMoney()` call happening right now |
| **Advice** | `logCall()` — runs before the method |
| **Weaving** | Spring created `PaymentService$$Proxy` at startup |
| **Target Object** | The real `PaymentServiceImpl` instance |

**Runtime sequence:**

```
Caller → Proxy.transferMoney()
           → advice: logCall()        ← Advice at the Join Point
           → target.transferMoney()   ← Target Object
         → return to caller
```

---

### The Summary Table

| Term | Question it answers | In one line |
|---|---|---|
| **Aspect** | What is the module? | The class holding cross-cutting logic |
| **Advice** | What runs, and when? | The action performed at a join point |
| **Join Point** | Where in execution? | A specific method call at runtime |
| **Pointcut** | Which join points? | The rule that selects matching join points |
| **Weaving** | How is it attached? | Linking aspects to targets (Spring: proxy) |
| **Target Object** | Who is being advised? | The real object the proxy wraps |

### One-Sentence Summary

**An aspect is a class containing a pointcut (the rule selecting which method calls to intercept) and advice (the code that runs at those calls); each matching method call is a join point; weaving is the process of connecting them — which Spring does by creating a proxy at runtime — and the target object is the real, unmodified class the proxy wraps and delegates to.**

---

# Imagine a Bank

Suppose you have

```java
@Service
public class AccountService {
    public void transfer() {
        debit();
        credit();
    }
    public void deposit() {
    }
    public void withdraw() {
    }
}
```

Three methods.
Question:
Can Spring execute logging before **all** methods?
Yes.
Can Spring execute logging before **only transfer()**?
Yes.
How?
Using AOP concepts.

---

# 1. Target Object

The easiest one.

Your original class is called the **Target Object**.

Example

```java
@Service
public class PaymentService {

    public void transfer() {

    }

}
```

This object

```java
PaymentService
```

is the

# Target Object

because it contains the actual business logic.

---

Visual

```text
PaymentService

|

transfer()

|

Business Logic
```

Nothing magical yet.

---

# 2. Aspect

Suppose we write

```java
public class LoggingAspect {

}
```

This class contains logging logic.

Example

```java
public class LoggingAspect {

    logBefore();

    logAfter();

}
```

This entire class is called an

# Aspect

### Definition

> An Aspect is a class that contains cross-cutting concerns.

Examples

```text
LoggingAspect

AuditAspect

SecurityAspect

TransactionAspect

CachingAspect

RetryAspect
```

Each one handles one concern.

---

Think of an Aspect as a **specialized expert**.

```text
Hospital

Doctor

Reception

Billing

Pharmacy
```

Each department has one responsibility.

Similarly

```text
LoggingAspect

↓

Only Logging
```

---

# 3. Advice

Inside an Aspect,

there are methods.

Example

```java
public class LoggingAspect {

    public void beforeLog(){

    }

    public void afterLog(){

    }

}
```

Each method is called

# Advice

Definition:

> Advice is the action that Spring executes at a specific point during method execution.

---

Example

```java
@Before(...)
public void beforeLog(){

}
```

This method is one Advice.

Another

```java
@After(...)
public void afterLog(){

}
```

Another Advice.
![pasted image 20260904201244.png](.assets/obsidian-1796022676920/Nanna-Pasted-image-20260904201244.png)
| Think:

> **Pointcut = WHERE**  
> **Advice = WHAT**


---
```java
@After("execution(* com.example.service.*.*(..))")
public void afterLog() {
    System.out.println("Method finished");
}
```
- **Pointcut:** `execution(* com.example.service.*.*(..))`
- **Advice:** `afterLog()`
- **`@After`:** tells Spring this is an after advice
Visual

```text
LoggingAspect

|----- beforeLog()



|----- afterLog()



|----- exceptionLog()
```

Aspect

↓

contains

↓

Advice methods.

---

# 4. Join Point

This is the concept that confuses most developers.

Suppose we have

```java
public void transfer() {

    debit();

    credit();

}
```

Question

When can Spring execute code?

Possible locations

```text
Before transfer()

After transfer()

Exception

Method Start

Method End
```

These possible execution locations are called

# Join Points

Definition

> A Join Point is a point during program execution where additional behavior can be applied.

---

Imagine

```text
Caller

|

Before Method ← Join Point

|

transfer()

|

After Method ← Join Point

|

Return
```

Those locations are Join Points.

---

Real example

```java
public void transfer(){

}
```

Join Points

```text
↓

Before transfer()

↓

After transfer()

↓

Exception thrown

↓

Method returns
```

Spring can intercept these moments.

---

# Important Note

### In pure AspectJ

Almost everything is a Join Point.

```text
Constructor

Field Access

Method Call

Method Execution

Static Initialization

Object Creation
```

But Spring AOP is simpler.

### Spring AOP supports only **method execution** join points.

That means Spring intercepts **method execution**, not field access or constructors.

---

# 5. Pointcut

Suppose your application has

```text
CustomerService

PaymentService

LoanService

CardService

NotificationService
```

Question:

Should logging happen everywhere?

Maybe not.

Suppose we want

```text
Only PaymentService
```

How do we tell Spring?

Answer:

Pointcut.

Definition

> A Pointcut selects **which Join Points** should receive the Advice.

---

Think of Join Points as **all possible doors**.

```text
Door

Door

Door

Door

Door

Door
```

Pointcut chooses

```text
✓ Door

✗ Door

✓ Door

✗ Door
```

---

Example

```java
execution(* com.bank.service.PaymentService.*(..))
```

Means

```text
Only PaymentService methods
```

---

Another

```java
execution(* com.bank.service.*.*(..))
```

Means

```text
Every service method
```

---

So

Join Point

↓

All possible places

Pointcut

↓

Selected places

---

# Example

Suppose

```java
CustomerService

createCustomer()

deleteCustomer()

updateCustomer()
```

Suppose

```java
LoanService

approveLoan()

rejectLoan()
```

Total Join Points

```text
createCustomer()

deleteCustomer()

updateCustomer()

approveLoan()

rejectLoan()
```

Pointcut says

```text
Only approveLoan()

Only rejectLoan()
```

Now Advice executes only there.

---

# 6. Weaving

Another interview favorite.

Question

How does Advice get attached?

Spring performs

# Weaving

Definition

> Weaving is the process of connecting an Aspect with the Target Object.

---

Visual

Before

```text
PaymentService

↓

transfer()
```

Aspect

```text
LoggingAspect

↓

beforeLog()
```

After Weaving

```text
Logging

↓

PaymentService

↓

transfer()
```

Now Logging executes automatically.

---

# Complete Flow

Let's combine everything.

Suppose

Target

```java
public class PaymentService{

    public void transfer(){

    }

}
```

Aspect

```java
public class LoggingAspect{

    @Before(...)
    void beforeLog(){

    }

}
```

Execution

```text
Client

|

Proxy

|

Advice

|

Target Method

|

Return
```

---

# Relationship Between All Terms

```text
                Aspect
                  |
        -------------------
        |                 |
     Advice           Advice
        |                 |
   Before Log        After Log

                |
                |
             Pointcut
                |
                |
         Selected Join Points
                |
                |
           Target Object
                |
            transfer()
```

This is the entire AOP architecture in one picture.

---

# Real Banking Example

Suppose your bank has

```java
transferMoney();

payBill();

withdrawCash();

generateStatement();

changePIN();
```

You want

```text
Audit only

transferMoney()

withdrawCash()
```

How?

```text
Aspect

↓

Audit Advice

↓

Pointcut

↓

transfer()

withdraw()
```

Only these methods receive auditing.

---

# Real Interview Question

**Q: What is the difference between Join Point and Pointcut?**

### Join Point

All possible interception points.

Example

```text
transfer()

deposit()

withdraw()

payBill()
```

### Pointcut

The filter.

Example

```text
Only transfer()

Only withdraw()
```

Absolutely. Let's remove the confusion by using **one concrete example** and identifying each part.

## Example

Suppose you have this service:

```java
@Service
public class OrderService {

    public void createOrder() {
        System.out.println("Creating order...");
    }

    public void cancelOrder() {
        System.out.println("Cancelling order...");
    }
}
```

You want to log something **after every method in `OrderService` finishes**.

You create an aspect:

```java
@Aspect
@Component
public class LoggingAspect {

    @After("execution(* com.example.service.OrderService.*(..))")
    public void afterLog(JoinPoint joinPoint) {

        System.out.println(
            "Method completed: " +
            joinPoint.getSignature().getName()
        );
    }
}
```

Now let's identify **WHAT IS WHAT**.

---

# 1. Join Point = Actual execution

When your application executes:

```java
orderService.createOrder();
```

the **actual execution of `createOrder()`** is a **Join Point**.

Think:

> **Join Point = a place in your program where something can happen/be intercepted.**

In Spring AOP, this is primarily **method execution**.

So:

```text
createOrder() executes  ← JOIN POINT
cancelOrder() executes  ← JOIN POINT
```

They are actual execution points.

---

# 2. Pointcut = Rule that selects Join Points

Now look at:

```java
@After("execution(* com.example.service.OrderService.*(..))")
```

This part:

```java
execution(* com.example.service.OrderService.*(..))
```

is the **Pointcut expression**.

It says:

> "I want to select method executions inside `OrderService`."

So it selects:

```text
createOrder()  ← selected
cancelOrder()  ← selected
```

The pointcut is basically a **filter**.

```text
                 ALL METHOD EXECUTIONS
                         │
                         ▼
                 ┌───────────────┐
                 │   POINTCUT    │
                 │    FILTER     │
                 └───────┬───────┘
                         │
               ┌─────────┴─────────┐
               ▼                   ▼
         createOrder()        cancelOrder()
          JOIN POINT            JOIN POINT
```

---

# 3. Advice = What you want to DO

Now look at:

```java
public void afterLog(JoinPoint joinPoint) {

    System.out.println(
        "Method completed: " +
        joinPoint.getSignature().getName()
    );
}
```

This is the **Advice**.

Why?

Because this is the actual code you want Spring to execute.

In simple words:

> **Advice = the action/code you want to execute.**

Your advice is:

```java
afterLog()
```

and its job is:

```text
Print "Method completed"
```

---

# 4. `@After` = Type of Advice

This:

```java
@After(...)
```

means:

> Execute the advice **after** the matched method executes.

There are different advice types:

```java
@Before
@After
@Around
@AfterReturning
@AfterThrowing
```

So:

```java
@After
```

tells Spring **WHEN** to execute the advice.

---

# Put everything together

Look at the complete code:

```java
@Aspect
@Component
public class LoggingAspect {

    @After("execution(* com.example.service.OrderService.*(..))")
    public void afterLog(JoinPoint joinPoint) {

        System.out.println(
            "Method completed: " +
            joinPoint.getSignature().getName()
        );
    }
}
```

Now identify each:

```text
@After("execution(* com.example.service.OrderService.*(..))")
  │
  │
  └── Advice type
       "Execute after the method"


"execution(* com.example.service.OrderService.*(..))"
 │
 └── POINTCUT
      "Which methods?"



afterLog()
 │
 └── ADVICE
      "What code should I execute?"



JoinPoint joinPoint
 │
 └── JOIN POINT information
      "Which actual method execution am I currently dealing with?"
```

---

# The easiest way to remember

Think about a **security guard**.

You have 100 people entering a building.

### Join Point

Each person reaching the entrance:

```text
Person 1 reaches entrance ← Join Point
Person 2 reaches entrance ← Join Point
Person 3 reaches entrance ← Join Point
```

These are the **actual points where something can happen**.

### Pointcut

The guard says:

> "Check only people entering the VIP room."

That's the **Pointcut**.

It's the **selection rule**.

### Advice

The guard performs:

> "Check their ID."

That's the **Advice**.

It's the **action**.

---

# In one table

|AOP term|In our example|Simple meaning|
|---|---|---|
|**Join Point**|Execution of `createOrder()`|Actual execution point|
|**Pointcut**|`execution(* ...OrderService.*(..))`|Selects which executions|
|**Advice**|`afterLog()`|Code/action to execute|
|**`@After`**|`@After(...)`|Execute advice after method|
|**Aspect**|`LoggingAspect`|Combines AOP logic|

---

## One important correction to keep in mind

Don't think:

> "`JoinPoint` is the `JoinPoint` parameter."

The parameter:

```java
JoinPoint joinPoint
```

is an **object that gives your advice information about the current join point**.

For example:

```java
joinPoint.getSignature().getName()
```

can tell you:

```text
createOrder
```

So:

```text
Actual createOrder() execution
          ↓
      JOIN POINT
          ↓
JoinPoint object gives
information about it
          ↓
      afterLog()
```



---

# Important Interview Question

**Can Spring AOP intercept constructors or field access?**

**Answer:**

No.

Spring AOP is **proxy-based**, so it intercepts **method execution only**.

If you need constructor interception, field access interception, or bytecode-level weaving, you would use **AspectJ**, which is more powerful but also more complex.

---

# Coming Next: Chapter 4 — Proxies (The Heart of Spring AOP)

Everything you've learned so far depends on one mechanism: the **proxy**.

In the next chapter, we'll explore:

- Why Spring needs proxies
    
- What a proxy actually is
    
- Static Proxy vs Dynamic Proxy
    
- Why Java's `Proxy` API wasn't enough
    
- JDK Dynamic Proxy vs CGLIB
    
- Why `@Transactional`, `@Cacheable`, `@Async`, and other Spring features all rely on proxies
    
- Step-by-step diagrams showing exactly what happens when you call `paymentService.transfer()`
    

Understanding proxies is the key to understanding not only Spring AOP, but also why annotations like `@Transactional` fail during self-invocation and how Spring enhances your beans without modifying your source code.