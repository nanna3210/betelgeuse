---
notion_page_id: 3f5db6aa-17a8-8174-813c-f71fcb3c28a4
---
Perfect. 🔥 Now we're entering what I consider **the most important chapter in Spring AOP**.

If someone asks me:

> **"If I can learn only one advice type, which one should I learn?"**

My answer is always:

> **`@Around` Advice**

Why?

Because **every other advice (`@Before`, `@After`, `@AfterReturning`, `@AfterThrowing`) can be simulated using `@Around`, but `@Around` cannot be fully simulated by them.**

Let's understand why.

---

# Chapter 11 - @Around Advice & ProceedingJoinPoint

Imagine you're the manager of a bank.

A customer comes to withdraw ₹50,000.

A normal security guard can only observe.

```text
Customer Arrives

↓

Check Identity

↓

Customer Enters
```

The guard cannot stop the banking system.

Now imagine you're the branch manager.

You can decide:

```text
Customer Arrives

↓

Reject Request

OR

Approve Request

OR

Ask for OTP

OR

Execute Twice

OR

Delay Execution

OR

Return Different Result
```

The manager **controls** the flow.

That is exactly what `ProceedingJoinPoint` does.

---

# The Limitation of @Before

Suppose we have

```java
@Before(...)
public void log(JoinPoint jp){

    System.out.println("Before");

}
```

Question.

Can we stop the method?

No.

Suppose we want

> Don't allow transfers after 10 PM.

Can `@Before` stop execution?

No.

It simply runs before the method.

Execution still continues.

---

`@After`

Same thing.

```java
@After(...)
```

Runs after.

Cannot change anything.

---

`@AfterReturning`

Can read the returned value.

Cannot decide whether the method executes.

---

`@AfterThrowing`

Can observe exceptions.

Cannot retry automatically.

---

So Spring introduced one advice that sits **around** the method.

Hence the name

```text
Around
```


## 🔑 Advice Types in Spring AOP

- **Before advice** Runs _before_ the target method executes. 👉 Can log, validate, or prepare data. ❌ Cannot stop the method — execution always continues.
    
- **After advice** Runs _after_ the method finishes (whether success or exception). 👉 Good for cleanup or logging. ❌ Cannot prevent execution.
    
- **AfterReturning advice** Runs _after_ the method successfully returns. 👉 Can read or modify the returned value. ❌ Cannot stop the method from running.
    
- **AfterThrowing advice** Runs if the method throws an exception. 👉 Useful for error logging or wrapping exceptions. ❌ Cannot prevent execution.
    
- **Around advice** This is the **powerful one**. 👉 Wraps the method call. You decide whether to:
    
    - Proceed with execution (`proceed()`).
        
    - Skip execution entirely.
        
    - Modify arguments or return values. ✅ This is how you’d enforce “Don’t allow transfers after 10 PM” — by checking the condition and either calling `proceed()` or blocking.
        

## 📌 Example: Blocking Transfers After 10 PM

java

```java
@Around("execution(* com.bank.TransferService.transfer(..))")
public Object checkTime(ProceedingJoinPoint pjp) throws Throwable {
    LocalTime now = LocalTime.now();
    if (now.isAfter(LocalTime.of(22, 0))) {
        throw new IllegalStateException("Transfers not allowed after 10 PM");
    }
    return pjp.proceed(); // continue normally
}
```

Here:

- `@Around` advice intercepts the call.
    
- You decide whether the method runs.
    
- This is something `@Before` or `@After` cannot do.
    

## 🧠 Analogy

Think of advice types as **different checkpoints**:

- `@Before` → a **note before the race starts** (but the race still happens).
    
- `@After` → a **note after the race ends**.
    
- `@AfterReturning` → a **note about the winner**.
    
- `@Around` → the **referee** who can stop the race, restart it, or change the rules.
    

So the answer to your question:

- **No,** `@Before` **cannot stop execution.**
    
- **Only** `@Around` **advice can control whether the method executes.**
    

Would you like me to sketch a **visual diagram of the advice types around a method call** (showing where each runs relative to the method execution)? That makes the difference between `@Before`, `@After`, and `@Around` instantly clear.


---

# Think Like the Proxy

Until now the proxy behaved like this.

```text
Client

↓

Before Advice

↓

Business Method

↓

After Advice

↓

Return
```

With `@Around`, the proxy pauses before calling the business method.

Instead of immediately invoking it,

Spring hands control to **your code**.

Visualize it.

```text
Client

↓

Spring Proxy

↓

Around Advice

↓

???

↓

Business Method
```

Notice the question marks.

The proxy is waiting.

It doesn't know whether the business method should execute.

**You decide.**

---

# Our First Around Advice

```java
@Around("execution(* com.bank.service.*.*(..))")
public Object monitor(
        ProceedingJoinPoint pjp)
        throws Throwable {

    return pjp.proceed();

}
```

People memorize this.

Don't.

Let's understand every line.

---

## What Is ProceedingJoinPoint?

Remember Chapter 10.

`JoinPoint`

contained information.

```text
Method

Arguments

Target

Proxy
```

`ProceedingJoinPoint`

contains all of that

**plus one extra superpower.**

```java
proceed()
```

That single method is what makes it different.

---

Imagine Spring internally created something like

```java
class ProceedingJoinPoint
        extends JoinPoint {

    Object proceed();

}
```

This isn't the real implementation,

but it is the perfect mental model.

---

# The Magic Method

```java
pjp.proceed();
```

Read it like English.

> **Continue execution.**

Suppose you remove this line.

```java
@Around(...)
public Object monitor(
        ProceedingJoinPoint pjp){

    System.out.println("Blocked");

    return null;

}
```

Question.

Will the business method execute?

No.

Because nobody called

```java
proceed();
```

---

Think carefully.

Until now,

Spring automatically invoked

```java
transferMoney();
```

Now Spring waits.

It says

> "I'm giving you control."

Only when you execute

```java
proceed();
```

does Spring invoke the business method.

---

# Execution Flow

Suppose

```java
paymentService.transferMoney();
```

Normal execution

```text
Client

↓

Proxy

↓

Business Method
```

With Around Advice

```text
Client

↓

Proxy

↓

Around Advice

↓

proceed()

↓

Business Method
```

Notice something.

The business method is no longer directly connected to the proxy.

The Around Advice sits in the middle.

---

# Measuring Execution Time

This is probably the most common real-world use of `@Around`.

```java
@Around("execution(* com.bank.service.*.*(..))")
public Object timer(
        ProceedingJoinPoint pjp)
        throws Throwable {

    long start = System.currentTimeMillis();

    Object result = pjp.proceed();

    long end = System.currentTimeMillis();

    System.out.println(
            "Execution Time = "
                    + (end-start));

    return result;

}
```

Let's execute

```java
transferMoney();
```

Execution

```text
Start Timer

↓

Business Method

↓

Stop Timer

↓

Print Time
```

Could `@Before` do this?

No.

It doesn't know when the method finishes.

Could `@After`?

Not easily.

It doesn't know when the timer started.

`@Around` can see **both sides**.

---

# Understanding `proceed()`

This is the biggest "aha!" moment.

Suppose

```java
Object result =
        pjp.proceed();
```

Question.

What is returned?

Exactly what the business method returns.

Suppose

```java
public String transferMoney(){

    return "SUCCESS";

}
```

Then

```java
Object result =
        pjp.proceed();
```

contains

```text
SUCCESS
```

So `proceed()` is really just

```java
return transferMoney();
```

executed through the proxy.

---

# Changing the Return Value

Suppose the method returns

```java
SUCCESS
```

Can we change it?

Absolutely.

```java
@Around(...)
public Object around(
        ProceedingJoinPoint pjp)
        throws Throwable {

    Object result =
            pjp.proceed();

    return "TRANSACTION COMPLETED";

}
```

Business method

```java
return "SUCCESS";
```

Client receives

```text
TRANSACTION COMPLETED
```

The service never changed.

Only the aspect.

---

# Blocking Execution

Imagine your bank closes after 10 PM.

```java
@Around(...)
public Object around(
        ProceedingJoinPoint pjp)
        throws Throwable {

    if(LocalTime.now().isAfter(
            LocalTime.of(22,0))){

        return "Bank Closed";

    }

    return pjp.proceed();

}
```

Notice.

If the condition is true,

the business method never executes.

---

Visualize it.

```text
Customer

↓

Bank Closed?

↓

YES

↓

Return Immediately
```

Business logic skipped.

---

# Retry Logic

Suppose your payment gateway fails occasionally.

```java
public String pay(){

}
```

Instead of modifying the service,

the aspect can retry.

```java
@Around(...)
public Object retry(
        ProceedingJoinPoint pjp)
        throws Throwable {

    for(int i=1;i<=3;i++){

        try{

            return pjp.proceed();

        }

        catch(Exception ex){

            System.out.println(
                    "Retry " + i);

        }

    }

    throw new RuntimeException();

}
```

This is almost exactly how retry frameworks work.

---

# Distributed Lock

Imagine two customers try to transfer money from the same account.

Without locking

```text
Customer A

↓

Transfer
```

```text
Customer B

↓

Transfer
```

Race condition.

With Around Advice

```text
Acquire Lock

↓

Business Method

↓

Release Lock
```

Exactly how many distributed lock libraries work.

** distributed lock ** is a mechanism to ensure that in a **clustered or multi‑node system**, only one process/thread can execute a critical section at a time — even if multiple servers are trying to act on the same resource.

## 🔑 Why It’s Needed

Imagine your example:

- Two customers try to **transfer money from the same account** at the same time.
    
- Without locking → both transfers run concurrently → race condition → inconsistent balance.
    
- With a lock → only one transfer runs at a time → consistency guaranteed.
    

## ⚙️ How Distributed Locks Work

- **Acquire Lock**: Before executing the business logic, the system tries to obtain a lock on the resource (e.g., account ID).
    
- **Business Method**: If lock is acquired, execute the transfer safely.
    
- **Release Lock**: After execution, release the lock so others can proceed.
    

This is exactly what your **Around Advice analogy** shows:

Code

```
Acquire Lock
   ↓
Business Method
   ↓
Release Lock
```

## 📌 Common Implementations

- **Redis-based locks** → Use `SETNX` or Redisson library to acquire/release locks.
    
- **ZooKeeper locks** → Use ephemeral znodes to coordinate locks across nodes.
    
- **Database locks** → Use a DB row as a lock record.
    
- **Etcd locks** → Popular in Kubernetes ecosystems.
    

## 🧠 Analogy

Think of a **shared bathroom key in a hostel**:

- Without a key system → two people might walk in at the same time.
    
- With a key (lock) → only one person can enter, others must wait until the key is returned.
    

## 🚨 Considerations

- **Fairness**: Ensure locks don’t starve some requests.
    
- **Timeouts**: Locks must expire if a process crashes.
    
- **Performance**: Distributed locks add overhead, so use them only for critical consistency.
    

---

# Logging Framework

```java
@Around(...)
public Object log(
        ProceedingJoinPoint pjp)
        throws Throwable {

    System.out.println(
            "Started");

    Object result =
            pjp.proceed();

    System.out.println(
            "Completed");

    return result;

}
```

Notice.

One advice replaces

```java
@Before
```

and

```java
@After
```

together.

---

# Exception Handling

```java
@Around(...)
public Object around(
        ProceedingJoinPoint pjp){

    try{

        return pjp.proceed();

    }

    catch(Exception ex){

        System.out.println(
                "Rollback");

        return "FAILED";

    }

}
```

Now the client never receives the exception.

The aspect transformed it.

---

# Spring Transaction Internals

Many people ask

> How does `@Transactional` work?

Mentally,

Spring creates something very close to this.

```java
@Around(...)
public Object transaction(
        ProceedingJoinPoint pjp)
        throws Throwable {

    beginTransaction();

    try{

        Object result =
                pjp.proceed();

        commit();

        return result;

    }

    catch(Exception ex){

        rollback();

        throw ex;

    }

}
```

Notice how naturally `@Around` fits the transaction lifecycle:

```text
Begin Transaction

↓

Business Method

↓

Commit

OR

Rollback
```

A `@Before` advice could start a transaction, but it could not decide whether to commit or roll back based on the outcome. `@Around` has complete visibility.

---

# The Mental Model

I want you to remember one picture forever.

```text
Client

      │

Spring Proxy

      │

Around Advice

      │

┌──────────────────────────────┐
│                              │
│   proceed() ?                │
│                              │
│      YES                     │
│       │                      │
│       ▼                      │
│  Business Method             │
│       │                      │
│       ▼                      │
│  Return Value                │
│                              │
│      NO                      │
│       │                      │
│       ▼                      │
│  Business Method Skipped     │
└──────────────────────────────┘
```

Everything revolves around one question:

> **Will `proceed()` be called?**

If yes, the target method executes.

If no, it never runs.

---

# Enterprise Example

Imagine you're building a banking notification platform.

Every notification passes through the same pipeline.

```text
Client

↓

Authentication

↓

Consent Check

↓

Rate Limiting

↓

Template Rendering

↓

Send SMS

↓

Audit

↓

Metrics
```

Almost every step can be implemented using `@Around` because each one may decide to continue or stop the flow.

For example:

- Authentication fails → don't call `proceed()`.
    
- Customer opted out → don't call `proceed()`.
    
- Rate limit exceeded → don't call `proceed()`.
    
- Everything valid → call `proceed()`.
    

This is why many enterprise frameworks rely heavily on around-style interception.

---

## Summary

You now understand why `@Around` is considered the most powerful advice in Spring AOP:

- `ProceedingJoinPoint` extends the capabilities of `JoinPoint` by allowing you to **continue** the invocation with `proceed()`.
    
- Code before `proceed()` runs **before** the target method.
    
- Code after `proceed()` runs **after** the target method completes.
    
- You can prevent execution by never calling `proceed()`.
    
- You can inspect or transform the return value.
    
- You can catch exceptions, retry operations, or implement transaction-like behavior.
    

---

# Next Chapter (One of the Most Practical)

So far we've used simple pointcuts like:

```java
execution(* com.bank.service.*.*(..))
```

But enterprise applications rarely rely only on package names.

Instead, they often use custom annotations like:

```java
@Audit
@LogExecution
@FraudCheck
@RequireConsent
@TrackPerformance
```

In the next chapter, we'll build our own custom annotations and use pointcuts like `@annotation(...)` to apply aspects only where they're explicitly requested. This is one of the cleanest and most maintainable AOP techniques used in large Spring applications.