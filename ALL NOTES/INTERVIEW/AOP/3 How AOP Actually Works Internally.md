---
notion_page_id: 3f5db6aa-17a8-8111-82e7-e6b20f283c43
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

Imagine you call

```java
paymentService.transferMoney();
```

You think Java executes

```java
transferMoney();
```

But Spring actually does something like this:

```text
Caller

   |

Spring Proxy

   |

Logging

   |

Security

   |

Transaction Begin

   |

Actual Method

   |

Transaction Commit

   |

Return Result
```

The important question is:

> **Who inserted Logging and Transaction?**

Answer:

**Spring Proxy**.

We'll learn proxies in detail in the next chapter, but for now just remember:

> **Spring never modifies your original class. It creates another object (a proxy) that stands in front of your class.**

---

# Let's Learn AOP Terminologies

There are only **6 important terms**.

```text
Aspect

Advice

Join Point

Pointcut

Weaving

Target Object
```

Everything else in AOP builds on these.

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

---

Visual

```text
LoggingAspect

|

|----- beforeLog()

|

|----- afterLog()

|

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

**Easy way to remember:**

- **Join Point = Every possible place**
    
- **Pointcut = The selected places**
    

---

# Another Memory Trick

Imagine a movie theater.

```text
Seats

1

2

3

4

5

6

7

8
```

All seats

↓

Join Points

Reserved seats

↓

Pointcut

People sitting

↓

Advice

The theater

↓

Target Object

---

# Summary Table

|Term|Meaning|
|---|---|
|**Target Object**|Your original service class containing business logic|
|**Aspect**|A class containing cross-cutting logic|
|**Advice**|The action executed (before, after, around, etc.)|
|**Join Point**|A point where Spring can apply Advice (in Spring AOP, method execution)|
|**Pointcut**|An expression that selects which Join Points should receive Advice|
|**Weaving**|The process of connecting the Aspect to the Target Object, typically by creating a proxy|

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