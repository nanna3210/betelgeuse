---
notion_page_id: 3f5db6aa-17a8-81b7-823f-ef609f89995a
---
Excellent! Now we're finally going to write **real Spring AOP code**.

Up to this point, we learned **how Spring works internally**. Starting now, we'll connect those internal concepts with the annotations you use every day.

This is exactly how I teach new developers on my team.

---

# Chapter 8 - Writing Our First Aspect

Let's build a small banking application.

```
Client
   │
   ▼
Controller
   │
   ▼
PaymentService
   │
   ▼
Database
```

Our requirement is simple.

Whenever someone transfers money, we want to log

- Which method was called
    
- What time it started
    
- What time it finished
    

Should we write logging inside every service?

No.

This is exactly why AOP exists.

---

# Step 1 - Normal Spring Application

Suppose we have a service.

```java
@Service
public class PaymentService {

    public void transferMoney(long fromAccount,
                              long toAccount,
                              double amount) {

        System.out.println("Business Logic Executed");

    }

}
```

Nothing special.

Now suppose our controller calls it.

```java
@RestController
public class PaymentController {

    @Autowired
    private PaymentService paymentService;

    @PostMapping("/transfer")
    public void transfer() {

        paymentService.transferMoney(1001,2002,5000);

    }

}
```

Execution flow

```
Controller

      │

PaymentService

      │

Business Logic
```

Very simple.

---

# New Requirement

The security team says

> Log every service method.

A beginner writes

```java
public void transferMoney(...) {

    System.out.println("Started");

    System.out.println("Business Logic");

    System.out.println("Completed");

}
```

Works.

But imagine

```
200 Services

1500 Methods
```

Every method contains logging.

Not good.

---

# Spring's Solution

Instead of modifying PaymentService,

create another class.

```
PaymentService

LoggingAspect
```

Notice something.

These two classes are completely unrelated.

Yet somehow Spring will connect them.

How?

Using

```
@Aspect
```

---

# Step 2 - Creating an Aspect

```java
@Aspect
@Component
public class LoggingAspect {

}
```

The first question everyone asks is

> Why two annotations?

Let's understand each one.

---

## Why @Component?

Remember IOC?

Spring only manages beans.

If LoggingAspect isn't a Spring Bean,

Spring cannot use it.

So

```java
@Component
```

means

> Please create an object of this class and put it inside the IOC Container.

Nothing more.

---

## Why @Aspect?

This annotation tells Spring

> This bean contains AOP instructions.

Without it,

Spring treats the class like any ordinary bean.

With it,

Spring starts looking for

- Before Advice
    
- After Advice
    
- Around Advice
    

inside the class.

Think of

```java
@Component
```

as saying

> Create this object.

and

```java
@Aspect
```

as saying

> Also inspect this object for AOP behavior.

---

# Step 3 - Before Advice

Now we write

```java
@Before("execution(* com.bank.service.PaymentService.transferMoney(..))")
public void beforeTransfer() {

    System.out.println("Transfer Started");

}
```

This looks scary.

Let's ignore the expression for now.

Read it like English.

```
Before

↓

PaymentService.transferMoney()

↓

execute beforeTransfer()
```

That's literally what it means.

---

# What Happens Internally?

Suppose the controller executes

```java
paymentService.transferMoney();
```

Remember,

paymentService is actually

```
PaymentServiceProxy
```

The proxy checks

> "Is there any Advice applicable to this method?"

It finds

```java
@Before(...)
```

So the execution becomes

```
Controller

      │

Proxy

      │

beforeTransfer()

      │

Real transferMoney()

      │

Return
```

Notice something beautiful.

Our business class never changed.

---

# Output

Suppose

```java
transferMoney();
```

prints

```
Business Logic Executed
```

Now output becomes

```
Transfer Started

Business Logic Executed
```

We never modified PaymentService.

That's AOP.

---

# Let's Add Another Service

```java
@Service
public class LoanService {

    public void approveLoan() {

        System.out.println("Loan Approved");

    }

}
```

Question

Will logging happen?

No.

Why?

Because our pointcut says

```java
PaymentService.transferMoney()
```

Only that method.

Nothing else.

---

# How Does Spring Know Which Method?

Remember Pointcut?

This is it.

```
execution(* com.bank.service.PaymentService.transferMoney(..))
```

Read it like English.

```
execution

↓

any return type

↓

PaymentService

↓

transferMoney

↓

any parameters
```

Spring evaluates this expression every time a proxied method is called.

If it matches,

execute the advice.

If it doesn't,

invoke the target method directly.

---

# Let's Make It More Interesting

Suppose PaymentService has

```java
public void transferMoney() {}
```

```java
public void withdraw() {}
```

```java
public void deposit() {}
```

Current Pointcut

```java
execution(* PaymentService.transferMoney(..))
```

Only

```
transferMoney()
```

gets intercepted.

Execution

```
transferMoney()

↓

Before Advice

↓

Business Logic
```

But

```
withdraw()

↓

Business Logic
```

No logging.

---

# What If We Want Every Method?

Instead of selecting one method,

we can use a wildcard.

```java
@Before("execution(* com.bank.service.PaymentService.*(..))")
```

Now

```
transferMoney()
withdraw()
deposit()
```

all receive the advice.

Visualize it

```
PaymentService

   │

 ┌─┴───────────────┐
 │                 │
transfer()     withdraw()

 │                 │
Before          Before

 │                 │
Business        Business
```

---

# Why Doesn't PaymentService Know?

Let's ask a strange question.

Open PaymentService.

```java
@Service
public class PaymentService {

    public void transferMoney() {

        System.out.println("Business Logic");

    }

}
```

Can you see

```java
LoggingAspect
```

anywhere?

No.

Does PaymentService know someone is logging?

No.

This is called **Loose Coupling**.

PaymentService has one responsibility.

Transfer money.

Nothing else.

Tomorrow you can completely delete LoggingAspect.

PaymentService still compiles.

Still works.

This separation of concerns is one of the strongest design principles in enterprise applications.

---

# Let's Think Like Spring

Imagine Spring Boot starts.

First,

it scans classes.

```
PaymentService

LoggingAspect

CustomerService
```

Spring notices

```
@Aspect
```

Then it reads

```java
@Before(...)
```

It stores something like

```
If

PaymentService.transferMoney()

↓

Execute beforeTransfer()
```

Now,

every time someone calls

```java
paymentService.transferMoney();
```

the proxy consults this mapping before invoking the target method.

Think of it like a routing table.

---

# Interview Question

**Interviewer:**

> Does `@Before` modify my original class?

Answer:

No.

It never changes your source code.

It executes through the Spring-generated proxy before delegating to the original method.

---

# Another Interview Question

**Interviewer:**

> Why must an Aspect be a Spring Bean?

Because Spring AOP only works with objects managed by the IOC container.

If LoggingAspect isn't a bean,

Spring has nothing to weave into the proxy.

---

# Important Observation

Look at these two classes.

```java
@Service
public class PaymentService {

}
```

```java
@Aspect
@Component
public class LoggingAspect {

}
```

Neither class references the other.

Yet,

they work together.

Who connects them?

The answer is

```
Spring AOP Infrastructure
```

This automatic wiring of cross-cutting behavior is what makes AOP so powerful.

---

# Summary

Today we wrote our first real aspect and, more importantly, understood **how Spring uses it**.

- `@Component` makes the aspect a Spring-managed bean.
    
- `@Aspect` tells Spring that the bean contains AOP advice.
    
- `@Before` defines code that should run before selected methods.
    
- The pointcut expression determines **which methods** receive that advice.
    
- The proxy checks the pointcut, invokes the advice if it matches, and then calls the real business method.
    

Notice how we didn't have to touch `PaymentService` at all. That's the hallmark of AOP.

---

# Next Chapter (One of the Most Important)

We're now ready to tackle **pointcut expressions**, which many developers find intimidating.

We'll learn them from first principles by answering questions like:

- Why does `execution(* *(..))` look so strange?
    
- What does every symbol (`*`, `..`, package names, method names, parameter patterns) actually mean?
    
- How does Spring parse and evaluate these expressions?
    
- How do you target an entire package, all services, methods with specific arguments, or methods annotated with a custom annotation?
    

By the end of that chapter, you'll be able to read and write complex pointcut expressions without memorizing them. It's one of the most valuable skills for writing production-quality aspects.