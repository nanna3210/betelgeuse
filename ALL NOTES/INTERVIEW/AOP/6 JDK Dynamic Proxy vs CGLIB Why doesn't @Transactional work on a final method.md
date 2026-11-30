---
notion_page_id: 3f5db6aa-17a8-81ed-8fff-ea8e1c45a004
---
Perfect. Now we're entering one of the most important chapters of the entire Spring framework.

If you understand this chapter, you'll understand not only AOP, but also why `@Transactional`, `@Async`, `@Cacheable`, and many Spring Boot features behave the way they do.

Today we'll go much deeper than "JDK proxy vs CGLIB." We'll understand **why CGLIB was invented**, how it works internally, and how Spring decides which one to use.

---

# Chapter 6 – JDK Dynamic Proxy vs CGLIB

Let's start with a practical problem.

Suppose you're developing a banking application.

You write a service like this:

```java
public interface PaymentService {

    void transferMoney();

    void withdraw();

}
```

and an implementation:

```java
@Service
public class PaymentServiceImpl implements PaymentService {

    @Override
    public void transferMoney() {
        System.out.println("Money transferred");
    }

    @Override
    public void withdraw() {
        System.out.println("Money withdrawn");
    }
}
```

Everything looks normal.

Spring scans your application and finds a bean named `PaymentServiceImpl`.

Now imagine you also put `@Transactional` on `transferMoney()`.

At this point, Spring realizes something:

> "I cannot return the original object anymore because I need to execute transaction logic before and after the method."

So Spring creates another object.

---

## What Object Does Spring Actually Return?

You think Spring returns this:

```java
PaymentServiceImpl service =
        new PaymentServiceImpl();
```

It doesn't.

Instead it creates something similar to:

```java
class $Proxy0 implements PaymentService {

    private PaymentService target;

    @Override
    public void transferMoney() {

        beginTransaction();

        target.transferMoney();

        commitTransaction();

    }

}
```

Then Spring registers **this proxy** inside the IOC container.

So when your controller asks for

```java
@Autowired
private PaymentService paymentService;
```

it actually receives

```text
$Proxy0
```

not

```text
PaymentServiceImpl
```

That surprises many developers the first time they debug a Spring application.

---

# Let's Verify It

Imagine this code.

```java
@RestController
public class PaymentController {

    @Autowired
    private PaymentService paymentService;

    @GetMapping("/test")
    public void test() {

        System.out.println(paymentService.getClass());

    }

}
```

Many beginners expect

```text
class PaymentServiceImpl
```

Instead they'll see something similar to

```text
class com.sun.proxy.$Proxy85
```

or

```text
class jdk.proxy2.$Proxy42
```

depending on the JDK version.

That means the injected object is **not** your implementation.

It's the proxy.

---

# Why Does This Work?

Because of polymorphism.

Remember this line?

```java
PaymentService service =
        new PaymentServiceImpl();
```

Java allows this because

```java
PaymentServiceImpl
```

implements

```java
PaymentService
```

Now imagine

```java
class $Proxy0 implements PaymentService
```

Since it also implements the same interface,

this is still valid:

```java
PaymentService service =
        new $Proxy0();
```

The caller cannot distinguish between the real object and the proxy.

This is exactly what Spring exploits.

---

# But What If There Is No Interface?

Now suppose a developer writes this.

```java
@Service
public class PaymentService {

    @Transactional
    public void transferMoney() {

        System.out.println("Transfer");

    }

}
```

Notice something.

There is **no interface**.

Can JDK Dynamic Proxy generate

```java
implements PaymentService
```

?

No.

Because

`PaymentService`

is not an interface.

So Java's Dynamic Proxy API simply cannot help.

For many years this was a huge limitation.

---

# Enter CGLIB

Instead of implementing an interface,

CGLIB generates a **subclass**.

Imagine your original class.

```java
public class PaymentService {

    public void transferMoney() {

        System.out.println("Business Logic");

    }

}
```

CGLIB secretly generates something like this.

```java
class PaymentService$$EnhancerBySpringCGLIB
        extends PaymentService {

    @Override
    public void transferMoney() {

        beginTransaction();

        super.transferMoney();

        commitTransaction();

    }

}
```

Look carefully.

Instead of

```java
implements
```

it uses

```java
extends
```

This is the biggest difference between JDK Proxy and CGLIB.

---

# Visual Comparison

### JDK Dynamic Proxy

```text
                PaymentService (Interface)
                        ▲
                        │
          ┌─────────────┴─────────────┐
          │                           │
PaymentServiceImpl              $Proxy0
```

The proxy implements the interface.

---

### CGLIB

```text
PaymentService

      ▲

      │

PaymentService$$EnhancerBySpringCGLIB
```

The proxy extends the class.

---

# Let's Think Like the JVM

Suppose this line executes.

```java
paymentService.transferMoney();
```

If it's a JDK Proxy

Execution becomes

```text
Client

    │

$Proxy0

    │

InvocationHandler

    │

PaymentServiceImpl

    │

Business Logic
```

If it's CGLIB

Execution becomes

```text
Client

    │

Enhanced Subclass

    │

beginTransaction()

    │

super.transferMoney()

    │

commitTransaction()
```

Notice the difference.

JDK Proxy forwards the call.

CGLIB overrides the method.

---

# Let's See It in Code

Original class

```java
public class Calculator {

    public int add(int a, int b) {

        return a + b;

    }

}
```

Imagine CGLIB creates

```java
public class CalculatorProxy
        extends Calculator {

    @Override
    public int add(int a, int b) {

        System.out.println("Before");

        int result = super.add(a, b);

        System.out.println("After");

        return result;

    }

}
```

Now whenever someone calls

```java
calculator.add(5,10);
```

the overridden method executes first.

Exactly like inheritance.

---

# Why Can't CGLIB Override Every Method?

Consider this class.

```java
public class PaymentService {

    public final void transferMoney() {

    }

}
```

Can a subclass override

```java
final
```

methods?

No.

Java doesn't allow it.

Therefore CGLIB cannot intercept

```java
final
```

methods.

---

Similarly,

```java
private
```

methods are also impossible to override.

Which means

```java
private void validate()
```

cannot be intercepted either.

This is an extremely common interview question.

---

# What About Constructors?

Suppose

```java
public class PaymentService {

    public PaymentService() {

        System.out.println("Constructor");

    }

}
```

Can CGLIB override constructors?

No.

Constructors are never inherited.

So constructor interception is not possible using Spring AOP.

---

# How Does Spring Decide?

Suppose your bean implements an interface.

```java
public class PaymentServiceImpl
        implements PaymentService
```

Spring can use

```text
JDK Dynamic Proxy
```

or

```text
CGLIB
```

Both are technically possible.

If there is **no interface**, Spring has only one option:

```text
CGLIB
```

because JDK proxies require interfaces.

In modern Spring Boot applications, CGLIB is commonly used by default in many proxying scenarios, even when interfaces exist, because it provides a more consistent proxy model.

---

# Performance

Many developers ask,

> Which one is faster?

Years ago,

JDK Proxy and CGLIB had noticeable differences.

Today,

the difference is extremely small.

In almost every enterprise application,

network calls,

database queries,

Kafka,

Redis,

or REST APIs

take far more time than proxy creation or method interception.

Choosing one based on performance is rarely justified.

---

# Interview Questions

One of the most common questions is:

> **Why doesn't `@Transactional` work on a `final` method?**

Because Spring needs to intercept the method.

If a CGLIB proxy cannot override the method, there is no place to insert transaction logic.

---

Another common question is:

> **Can Spring AOP intercept a private method?**

No.

Private methods are not visible to subclasses, so CGLIB cannot override them. JDK proxies also work only with interface methods. Therefore Spring AOP cannot advise private methods.

---

# Summary

By now you should visualize the proxy mechanisms like this:

### JDK Dynamic Proxy

```text
Interface
    ▲
    │
Real Class

Interface
    ▲
    │
Generated Proxy
```

The proxy implements the interface and delegates to the target through an `InvocationHandler`.

### CGLIB

```text
Original Class
      ▲
      │
Generated Subclass
```

The proxy is a subclass that overrides interceptable methods and surrounds them with additional behavior before calling `super`.

---

## Before We Continue...

Now that you understand proxies, you're finally ready to understand the question that almost every Spring interview includes:

> **Why does `@Transactional` fail when one method in a class calls another `@Transactional` method in the same class?**

This is known as the **self-invocation problem**, and it's impossible to understand without first understanding proxies. In the next chapter, we'll trace the exact call stack with diagrams and code to see why the proxy is bypassed and how experienced Spring developers solve it.