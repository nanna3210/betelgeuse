---
notion_page_id: 3f5db6aa-17a8-8116-8eef-f003c3369d7c
---
Excellent. 🔥 Now we're going to build something that you would actually see in an enterprise banking application.

This chapter is less about Spring AOP syntax and more about **good software design**.

One thing I want you to remember throughout your career is this:

> **Good AOP is invisible.**

If another developer opens your service class, they should immediately understand what the business logic does. They shouldn't have to scroll through logging code, audit code, timing code, security code, or metrics code.

Instead, they should see something like this:

```java
@Audit
@TrackExecution
@RequireConsent
public void transferMoney() {

    debit();

    credit();

}
```

That's it.

No logging.

No audit code.

No timers.

Everything happens automatically.

This is how many enterprise applications are written.

---

# Our Project

Let's build a small banking application.

```
banking-app

    controller

    service

    aspect

    annotation

    repository

    config
```

We'll implement:

```
Customer transfers money

↓

Audit automatically

↓

Log automatically

↓

Measure execution time automatically

↓

Business method executes
```

---

# Step 1 — Business Service

Forget AOP for a moment.

Our service looks like this.

```java
@Service
public class PaymentService {

    public String transferMoney(long from,
                                long to,
                                double amount) {

        System.out.println("Money transferred.");

        return "SUCCESS";
    }

}
```

Very clean.

No logging.

No audit.

No timer.

---

## New Requirement

The compliance team says:

> Every financial transaction must be audited.

A beginner writes:

```java
public String transferMoney(...) {

    auditRepository.save(...);

    System.out.println("Money transferred");

}
```

Then six months later:

> Every loan approval must also be audited.

Now:

```java
LoanService
```

gets

```java
auditRepository.save(...)
```

Then

```
CardService

UPIService

NEFTService

RTGSService
```

Soon you have audit code everywhere.

We've already seen this problem.

So instead,

we'll let developers simply write

```java
@Audit
```

---

# Step 2 — Creating Our Own Annotation

Create a package

```
annotation
```

Inside it

```java
@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface Audit {

}
```

Don't worry if these annotations look unfamiliar.

Let's understand them.

---

## What is @interface?

Normally we write

```java
class Customer {

}
```

Interfaces

```java
interface Payment {

}
```

Annotations

```java
@interface Audit {

}
```

This creates a completely new annotation.

Now Java understands

```java
@Audit
```

just like it understands

```java
@Override
```

or

```java
@Service
```

Because those are also annotations.

---

# Retention Policy

Question.

Suppose Java compiles your code.

Should this annotation disappear?

Or should it remain available while the application is running?

Spring AOP executes at runtime.

Therefore

```java
@Retention(RetentionPolicy.RUNTIME)
```

means

> Keep this annotation available while the JVM is running.

Without this,

Spring cannot see the annotation.

This is one of the most common mistakes beginners make.

---

# Target

We wrote

```java
@Target(ElementType.METHOD)
```

Meaning

Only methods may use

```java
@Audit
```

Now this is valid.

```java
@Audit
public void transferMoney() {

}
```

This is not.

```java
@Audit
private String customerName;
```

Java immediately gives a compilation error.

---

# Step 3 — Use the Annotation

Now our service becomes

```java
@Service
public class PaymentService {

    @Audit
    public String transferMoney(long from,
                                long to,
                                double amount) {

        System.out.println("Business Logic");

        return "SUCCESS";

    }

}
```

Notice something beautiful.

There is still no audit code.

Only the annotation.

---

# Question

How does Spring know what

```java
@Audit
```

means?

Right now,

it doesn't.

It's just metadata.

We need an Aspect.

---

# Step 4 — Build the Aspect

Create

```java
@Aspect
@Component
public class AuditAspect {

}
```

Now instead of

```java
execution(...)
```

we'll use something much cleaner.

```java
@Before("@annotation(com.bank.annotation.Audit)")
public void audit(JoinPoint jp) {

}
```

Read this like English.

> Before every method having the `@Audit` annotation, execute this advice.

That's all.

---

# Visual Understanding

Spring scans every bean.

```
PaymentService
```

Finds

```java
@Audit
```

Immediately registers

```
PaymentService.transferMoney()

↓

AuditAspect
```

No package matching.

No method matching.

No wildcards.

Just the annotation.

---

# Step 5 — Read the Method

Now let's print which method was audited.

```java
@Before("@annotation(com.bank.annotation.Audit)")
public void audit(JoinPoint jp) {

    System.out.println(

            jp.getSignature().getName()

    );

}
```

Suppose we execute

```java
transferMoney();
```

Output

```
transferMoney
```

Now another developer writes

```java
@Audit
public void withdraw() {

}
```

Without changing anything,

output becomes

```
withdraw
```

The aspect automatically works.

---

# Step 6 — Read Arguments

Suppose

```java
transferMoney(

1001,

2002,

5000
)
```

Aspect

```java
@Before("@annotation(com.bank.annotation.Audit)")
public void audit(
        JoinPoint jp){

    Object[] args =
            jp.getArgs();

    System.out.println(
            Arrays.toString(args));

}
```

Output

```
[1001,2002,5000]
```

Notice.

The service never logged anything.

The aspect extracted everything.

---

# Step 7 — Enterprise Audit Record

Instead of printing,

an enterprise banking application would create something like

```java
AuditLog log =
        new AuditLog();

log.setMethod(
        jp.getSignature().getName());

log.setArguments(
        Arrays.toString(jp.getArgs()));

log.setTimestamp(
        Instant.now());

auditRepository.save(log);
```

The service doesn't know any of this happened.

Yet every audited operation is permanently stored.

---

# Let's Improve the Annotation

Real enterprise applications rarely use empty annotations.

Instead,

they carry metadata.

Let's redesign it.

```java
@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface Audit {

    String action();

}
```

Now Java requires

```java
@Audit(action = "TRANSFER")
```

instead of

```java
@Audit
```

---

Our service

```java
@Service
public class PaymentService {

    @Audit(action = "TRANSFER")
    public String transferMoney() {

        return "SUCCESS";

    }

}
```

Another

```java
@Audit(action = "WITHDRAW")
public void withdraw() {

}
```

Another

```java
@Audit(action = "DEPOSIT")
public void deposit() {

}
```

The annotation now contains business information.

---

# Reading Annotation Values

Many developers don't know this part.

Spring lets us read the annotation itself.

```java
@Before("@annotation(audit)")
public void audit(
        JoinPoint jp,
        Audit audit){

    System.out.println(

            audit.action()

    );

}
```

Notice something incredible.

Spring injected the annotation instance.

Suppose

```java
@Audit(action="TRANSFER")
```

Output

```
TRANSFER
```

Suppose

```java
@Audit(action="DEPOSIT")
```

Output

```
DEPOSIT
```

We never parsed anything manually.

Spring did it.

---

# Enterprise Banking Example

Imagine this service.

```java
@Service
public class BankingService {

    @Audit(action="TRANSFER")
    public void transfer(){}

    @Audit(action="WITHDRAW")
    public void withdraw(){}

    @Audit(action="ACCOUNT_CLOSE")
    public void closeAccount(){}

    @Audit(action="LOAN_APPROVAL")
    public void approveLoan(){}

}
```

One aspect

```java
@Before("@annotation(audit)")
public void audit(
        JoinPoint jp,
        Audit audit){

    auditRepository.save(

            audit.action(),

            jp.getSignature().getName(),

            Arrays.toString(jp.getArgs())

    );

}
```

Think about how powerful this is.

Every audited operation automatically produces a structured audit record.

If tomorrow another developer adds:

```java
@Audit(action="CHANGE_PIN")
public void changePin() {

}
```

the audit system starts working immediately.

No changes to the aspect.

No duplicate code.

---

# Why Large Companies Prefer Annotation-Based AOP

Imagine you originally used:

```java
execution(* com.bank.service.*.*(..))
```

That means **every** service method is audited.

But what if your `NotificationService.sendEmail()` method doesn't require auditing?

Now you're forced to create more complex pointcut expressions or exceptions.

With annotations, the intent is explicit:

```java
@Audit(action = "TRANSFER")
public void transferMoney() { ... }
```

versus

```java
public void sendMarketingEmail() { ... }
```

No annotation means no auditing.

The decision lives right beside the business method, making the codebase much easier to understand.

---

# Mental Model

When Spring starts, think of it doing something like this:

```text
Scan Beans

        │

Find @Audit

        │

Create Mapping

        │

Method → AuditAspect
```

Then at runtime:

```text
Client

    │

Spring Proxy

    │

Is @Audit Present?

    │

YES

    │

Execute AuditAspect

    │

Business Method
```

The business method remains completely focused on business logic.

---

# What We Built

We just implemented the same architectural pattern used in many enterprise systems:

- **Business code** expresses intent with `@Audit`.
    
- **Annotation** carries metadata like `action = "TRANSFER"`.
    
- **Aspect** reads that metadata and performs cross-cutting work.
    
- **Business logic** stays clean and independent of the auditing infrastructure.
    

This pattern is used not only for auditing, but also for authorization, rate limiting, idempotency, feature flags, metrics, compliance checks, and many other cross-cutting concerns.

---

## Next Chapter (One of the Best Real-World Examples)

Now that you know how to create custom annotations, we'll build a **production-grade logging framework** similar to what large organizations use.

Instead of simple `System.out.println()`, we'll create an aspect that automatically logs:

- Method name
    
- Class name
    
- Parameters
    
- Execution time
    
- Return value
    
- Exception details
    
- Correlation ID
    
- Thread name
    

using **SLF4J**, **Logback**, and `@Around` advice.

This is the kind of logging framework you'll commonly encounter in enterprise Spring Boot applications.