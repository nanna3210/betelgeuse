---
notion_page_id: 3f5db6aa-17a8-81fb-8cae-fdcca72e0b1b
---
I'm really enjoying this because now we're reaching the **core of professional AOP**.

Everything until now was about **"when should my advice execute?"**

Now we're asking a much more interesting question:

> **"When my advice executes... how does it know everything about the intercepted method?"**

This is where **JoinPoint** enters.

This chapter is one of the most misunderstood topics in Spring AOP, so we'll understand it from the JVM's point of view instead of just reading the API.

---

# Chapter 10 - JoinPoint (The Window Into the Method)

Imagine you work in a bank.

A customer comes to withdraw money.

The security guard stops the customer.

The guard already knows many things.

He knows

- Who entered
    
- At what time
    
- Which counter they're going to
    
- Which ID card they showed
    
- Whether they have permission
    

Question:

**How does the security guard know all this?**

Because the customer carries information with them.

Spring does exactly the same thing.

Whenever a proxied method is called, Spring creates an object that contains information about that method call.

That object is called the **JoinPoint**.

---

# Let's Build a Banking Example

Suppose we have

```java
@Service
public class PaymentService {

    public String transferMoney(long fromAccount,
                                long toAccount,
                                double amount) {

        System.out.println("Business Logic Running");

        return "SUCCESS";
    }

}
```

Now we write an aspect.

```java
@Aspect
@Component
public class LoggingAspect {

    @Before("execution(* com.bank.service.PaymentService.*(..))")
    public void log() {

        System.out.println("Logging");

    }

}
```

Works.

But now the manager asks:

> Which method was called?

Hmm...

Our advice doesn't know.

It only prints

```text
Logging
```

Not useful.

---

# Spring's Solution

Spring simply passes another object.

```java
@Before("execution(* com.bank.service.PaymentService.*(..))")
public void log(JoinPoint joinPoint) {

}
```

Question:

Who creates `JoinPoint`?

You?

No.

Spring creates it for **every intercepted method call**.

Think of it like this.

```text
Client

      │

Spring Proxy

      │

Creates JoinPoint

      │

Calls Advice

      │

Calls Target Method
```

Every time.

---

# What Is Inside JoinPoint?

Think of JoinPoint as a **snapshot** of the current method invocation.

Imagine Spring secretly creates something similar to this.

```java
class JoinPoint {

    Method currentMethod;

    Object target;

    Object proxy;

    Object[] arguments;

}
```

This is **not** the actual implementation.

It's just a mental model.

The real implementation contains more information.

---

# Let's Follow One Request

Suppose the client executes

```java
paymentService.transferMoney(
        1001,
        2002,
        5000
);
```

Before calling the real method,

Spring internally prepares information.

Something like

```text
Method

↓

transferMoney
```

Arguments

```text
1001

2002

5000
```

Target Object

```text
PaymentService
```

Proxy

```text
PaymentService$$SpringProxy
```

Spring bundles all this into the JoinPoint.

---

Visualize it.

```text
JoinPoint

+--------------------------------+

Method

transferMoney()

---------------------------------

Arguments

1001

2002

5000

---------------------------------

Target

PaymentService

---------------------------------

Proxy

PaymentServiceProxy

+--------------------------------+
```

This object is handed to your advice.

---

# Reading the Method Name

The simplest method is

```java
joinPoint.getSignature().getName();
```

Let's understand this.

Many people memorize it.

Don't.

Think about Java.

Suppose I ask you:

> "What's the name of the currently executing method?"

Spring stores metadata about the method.

That metadata is called the **Signature**.

Visualize it.

```text
JoinPoint

      │

Signature

      │

Method Name
```

So

```java
joinPoint.getSignature().getName();
```

returns

```text
transferMoney
```

---

Complete example

```java
@Before("execution(* com.bank.service.PaymentService.*(..))")
public void log(JoinPoint joinPoint) {

    System.out.println(
            joinPoint.getSignature().getName());

}
```

Output

```text
transferMoney
```

If later someone calls

```java
withdraw();
```

Output

```text
withdraw
```

Notice.

Same advice.

Different output.

The advice became dynamic.

---

# Reading Arguments

Suppose

```java
transferMoney(
    1001,
    2002,
    5000
)
```

Question

Can we read these values?

Yes.

```java
Object[] args =
        joinPoint.getArgs();
```

Spring returns

```text
args[0]

↓

1001
```

```text
args[1]

↓

2002
```

```text
args[2]

↓

5000
```

Now we can print them.

```java
@Before("execution(* com.bank.service.PaymentService.*(..))")
public void log(JoinPoint jp) {

    for(Object obj : jp.getArgs()){

        System.out.println(obj);

    }

}
```

Output

```text
1001

2002

5000
```

Now imagine your bank's audit requirement.

Every transfer should log

- From account
    
- To account
    
- Amount
    

You don't need to modify the service.

The aspect can extract all of it.

---

# Reading the Target Object

Sometimes we want to know

> Which object is actually executing?

Spring provides

```java
joinPoint.getTarget();
```

Suppose

```java
PaymentService
```

executed.

Output

```text
PaymentService@34af23
```

This is the actual business object.

---

# Reading the Proxy

Another method

```java
joinPoint.getThis();
```

This confuses many developers.

Remember.

There are two objects.

```text
Proxy

↓

Real Object
```

`getTarget()`

returns

```text
Real Object
```

`getThis()`

returns

```text
Proxy
```

This distinction is very important.

---

Imagine

```text
PaymentServiceProxy

↓

PaymentService
```

Then

```java
joinPoint.getThis()
```

returns

```text
PaymentServiceProxy
```

while

```java
joinPoint.getTarget()
```

returns

```text
PaymentService
```

Many interviewers love this question because it reveals whether you truly understand proxy-based AOP.

---

# Reading the Entire Method Signature

Instead of only

```java
getName()
```

we can print

```java
joinPoint.getSignature();
```

Output

```text
String transferMoney(
long,
long,
double)
```

Much more information.

---

# Enterprise Logging Example

Imagine an internet banking application.

A customer transfers money.

Instead of writing logging inside every service,

the aspect can do this.

```java
@Before("execution(* com.bank.service.*.*(..))")
public void audit(JoinPoint jp){

    System.out.println(
            "Method : "
            + jp.getSignature().getName());

    System.out.println(
            "Arguments : "
            + Arrays.toString(jp.getArgs()));

}
```

Suppose

```java
transferMoney(
1001,
2002,
5000
);
```

Output

```text
Method : transferMoney

Arguments :

[1001,2002,5000]
```

Tomorrow another developer adds

```java
approveLoan(
9001,
750000
);
```

Without changing the aspect,

output becomes

```text
Method : approveLoan

Arguments :

[9001,750000]
```

One aspect.

Hundreds of methods.

No duplicate logging.

This is why enterprise teams love AOP.

---

# What JoinPoint Cannot Do

Many beginners think

> Since JoinPoint knows everything, it can also stop the method.

No.

A normal `JoinPoint` is **read-only**.

It lets you inspect the invocation, but it cannot:

- skip the method,
    
- change the arguments,
    
- change the return value,
    
- execute the method multiple times.
    

Why?

Because `@Before`, `@After`, and similar advices are observational. They are not responsible for controlling the method execution.

To control the execution, Spring provides something much more powerful.

```text
ProceedingJoinPoint
```

We'll learn it in the next chapter.

---

# JoinPoint vs ProceedingJoinPoint

Think of a security guard.

A normal guard can observe.

```text
Customer

↓

Name

↓

ID

↓

Bag

↓

Passport
```

He records information.

But he cannot decide whether the plane takes off.

Now imagine the airport manager.

He can say

```text
Stop

Continue

Repeat

Cancel
```

That is exactly what `ProceedingJoinPoint` does.

It doesn't just observe.

It controls the method invocation.

---

# Summary

By now, your mental model should look like this:

```text
Client

    │

Spring Proxy

    │

Creates JoinPoint

    │

Calls Advice

    │

JoinPoint contains

    • Method name
    • Parameters
    • Target object
    • Proxy object
    • Method signature

    │

Business Method
```

Notice something remarkable.

The advice is completely generic. It doesn't know whether it's logging a payment, approving a loan, or sending a notification. It simply inspects the `JoinPoint` and adapts to whatever method is currently being intercepted.

---

# What's Coming Next (One of the Most Powerful Chapters in AOP)

Everything we've done so far has been passive—we observed method calls.

Now we're going to become **active participants**.

We'll learn **`@Around` Advice** and **`ProceedingJoinPoint`**, which allow you to:

- Execute code **before and after** a method in one place.
    
- Decide **whether the method should execute at all**.
    
- Modify method arguments before passing them to the target.
    
- Change the return value.
    
- Catch exceptions and return fallback responses.
    
- Retry a method multiple times.
    
- Measure execution time accurately (how frameworks implement performance monitoring).
    
- Understand why `@Around` is considered the **most powerful advice type** in Spring AOP.
    

This is the advice type used in many production features such as custom caching, retry logic, metrics collection, distributed locking, and sophisticated logging frameworks. It is where AOP evolves from observation into complete control over method execution.