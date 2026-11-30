---
notion_page_id: 3f5db6aa-17a8-81b1-87d8-f60597e70e32
---

Excellent. Now we are entering the part that separates an average Spring developer from someone who actually understands how Spring works internally.

Most people memorize:

> "Spring uses JDK Proxy and CGLIB."

When you ask **how**, they can't explain it.

After this chapter, you'll understand exactly what happens inside the JVM.

---

# Chapter 5 – Dynamic Proxy (How Java Creates Objects at Runtime)

Before learning Spring's implementation, we need to understand a Java feature that existed **long before Spring**.

The feature is called **Dynamic Proxy**.

Let's start with a question.

---

Imagine you have this class.

```java
public class PaymentService {

    public void transferMoney() {
        System.out.println("Money transferred");
    }
}
```

Normally you create it like this.

```java
PaymentService service = new PaymentService();
```

Now ask yourself:

> **Who created this object?**

The JVM allocated memory, called the constructor, and returned the reference.

Simple.

Now suppose I ask another question.

> Can Java automatically create another object that intercepts every method call before reaching `PaymentService`?

For years the answer was **No**.

Because Java objects execute exactly what their methods contain.

There was no built-in interception mechanism.

---

## Imagine You Own a Call Center

Suppose customers call your bank.

Without interception,

```text
Customer

     │

Customer Service Executive
```

Every customer directly reaches the executive.

Now management says:

> Record every call.

Do we modify every employee?

No.

Instead we introduce another system.

```text
Customer

     │

Call Recording System

     │

Customer Service Executive
```

Now every call automatically gets recorded.

Notice something important.

The customer doesn't know a recorder exists.

The executive doesn't know either.

Only the system knows.

Dynamic Proxy works exactly like that.

---

# But Java Has One Limitation

Suppose we have

```java
public class PaymentService {

    public void transferMoney() {
        System.out.println("Money transferred");
    }

}
```

Can Java create a proxy for this class?

**Not using the built-in Dynamic Proxy API.**

Why?

Because Java's original Dynamic Proxy mechanism works **only with interfaces**.

Let's understand why.

---

## Programming to an Interface

Suppose we design properly.

```java
public interface PaymentService {

    void transferMoney();

}
```

Implementation

```java
public class PaymentServiceImpl implements PaymentService {

    @Override
    public void transferMoney() {

        System.out.println("Money transferred");

    }

}
```

Now the client writes

```java
PaymentService service =
        new PaymentServiceImpl();
```

Notice something.

The client depends on the **interface**, not the implementation.

This is a fundamental OOP principle called **Programming to an Interface**.

---

Now imagine something interesting.

Instead of returning

```java
new PaymentServiceImpl();
```

What if we return another object that **also implements** `PaymentService`?

The client won't even notice.

Because the client only knows about the interface.

```text
PaymentService

      ▲

      │

PaymentServiceImpl

      ▲

      │

PaymentServiceProxy
```

Both satisfy the interface contract.

This is exactly how Java Dynamic Proxy works.

---

# Building Our Own Dynamic Proxy

Let's first look at the business class.

```java
public interface PaymentService {

    void transferMoney();

}
```

Implementation

```java
public class PaymentServiceImpl
        implements PaymentService {

    @Override
    public void transferMoney() {

        System.out.println("Business Logic");

    }

}
```

Nothing special.

Now comes the magic.

Instead of creating

```java
new PaymentServiceImpl();
```

Java can create something like this at runtime.

```java
class GeneratedProxy
        implements PaymentService {

    PaymentService target;

    public void transferMoney() {

        System.out.println("Before");

        target.transferMoney();

        System.out.println("After");

    }

}
```

Did we write this class?

No.

Java generated something equivalent while the program was running.

That's why it's called a **Dynamic Proxy**.

---

## But How Does Java Know What to Execute?

This is where the **InvocationHandler** comes in.

Think of it as the brain of the proxy.

Every intercepted method is sent to one place.

```java
public class LoggingHandler
        implements InvocationHandler {

    private final Object target;

    public LoggingHandler(Object target) {
        this.target = target;
    }

    @Override
    public Object invoke(Object proxy,
                         Method method,
                         Object[] args)
            throws Throwable {

        System.out.println("Before Method");

        Object result = method.invoke(target, args);

        System.out.println("After Method");

        return result;
    }

}
```

Don't worry about every line yet.

Focus on the flow.

Whenever any method is called on the proxy, Java **does not** execute the target immediately.

Instead, it calls

```java
invoke(...)
```

Every single time.

This is the interception point.

---

## What Does `invoke()` Receive?

Suppose the client calls

```java
service.transferMoney();
```

Java internally behaves almost like this.

```java
invoke(proxy,
       transferMoneyMethod,
       null);
```

Suppose later the client calls

```java
service.checkBalance(1001);
```

Java internally does

```java
invoke(proxy,
       checkBalanceMethod,
       new Object[]{1001});
```

Notice something fascinating.

No matter which method is called, Java routes everything through **one method**:

```java
invoke(...)
```

That means one place can implement:

- Logging
    
- Security
    
- Transactions
    
- Metrics
    
- Retry
    
- Auditing
    

for **every method**.

This is a huge improvement over manually writing proxy classes.

---

# Creating the Proxy

Now comes the famous API.

```java
PaymentService proxy =
        (PaymentService) Proxy.newProxyInstance(

                PaymentService.class.getClassLoader(),

                new Class[]{
                        PaymentService.class
                },

                new LoggingHandler(
                        new PaymentServiceImpl()
                )
        );
```

This line scares beginners.

Let's break it down.

Think of it as telling Java:

> "Please generate a new class at runtime that implements `PaymentService`, and whenever someone calls a method on it, delegate that call to `LoggingHandler`."

Java creates a class somewhat like this behind the scenes.

```java
class $Proxy0 implements PaymentService {

    LoggingHandler handler;

    @Override
    public void transferMoney() {

        handler.invoke(...);

    }

}
```

Notice the generated class name.

```
$Proxy0
```

You never wrote it.

The JVM generated it.

---

# Complete Execution Flow

Now imagine this line executes.

```java
proxy.transferMoney();
```

The execution sequence looks like this.

```text
Client

   │

Generated Proxy ($Proxy0)

   │

invoke()

   │

Before Method

   │

PaymentServiceImpl.transferMoney()

   │

After Method

   │

Return
```

Read that diagram several times.

This is the heart of proxy-based AOP.

---

# Why Doesn't the Client Know?

Because the client writes

```java
PaymentService service = proxy;
```

The client only knows the interface.

Whether the object is

```java
PaymentServiceImpl
```

or

```java
$Proxy0
```

doesn't matter.

Polymorphism makes this possible.

---

# Where Spring Uses This

Suppose you write

```java
@Service
public class PaymentServiceImpl
        implements PaymentService {

    @Transactional
    public void transferMoney() {

        ...

    }

}
```

Spring does **not** inject

```java
PaymentServiceImpl
```

into your controller.

Instead it injects something like

```text
$Proxy42
```

The proxy intercepts the call, starts a transaction, invokes the real method, commits or rolls back the transaction, and finally returns the result.

That's why `@Transactional` appears to work like magic—it isn't modifying your class at all. The proxy is doing the extra work.

---

# But There's a Big Problem...

Imagine your class doesn't implement any interface.

```java
@Service
public class PaymentService {

    public void transferMoney() {

    }

}
```

Java's Dynamic Proxy API cannot create a proxy for this class because it only knows how to generate implementations of interfaces.

So how does Spring support such classes?

That question led to another technology called **CGLIB**, which generates a **subclass** of your class instead of implementing an interface.

Understanding CGLIB is crucial because modern Spring applications often rely on it automatically.

In the next chapter, we'll compare **JDK Dynamic Proxy vs CGLIB** by looking at the actual generated classes, method calls, performance characteristics, and why Spring chooses one over the other. Once you understand that, the internal mechanics of Spring AOP will be much less mysterious.