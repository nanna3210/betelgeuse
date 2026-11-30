---
notion_page_id: 3f5db6aa-17a8-815e-a705-f85a1bb5039f
---
Excellent! Now we have reached what many developers consider the **hardest part of Spring AOP**.

The funny thing is—it only looks complicated because of the syntax.

Once you understand **how Spring reads an `execution()` expression**, you'll never need to memorize it again.

Today we'll go much deeper than interview preparation. We'll think like the Spring Framework itself.

---

# Chapter 9 - Pointcut Expressions (`execution()`)

Let's start with a question.

Suppose your application has these services.

```java
@Service
public class PaymentService {

    public void transferMoney() {}

    public void withdraw() {}

    public void deposit() {}

}
```

Another service

```java
@Service
public class LoanService {

    public void approveLoan() {}

    public void rejectLoan() {}

}
```

Another

```java
@Service
public class NotificationService {

    public void sendSMS() {}

    public void sendEmail() {}

}
```

Now your manager says

> I want logging only for **transferMoney()**.

Spring immediately asks one question.

> **Which method exactly?**

Because your application may contain

```text
500 Beans

7000 Methods

25000 Method Calls
```

Spring needs a precise way to identify methods.

That language is called a **Pointcut Expression**.

---

# Think Like Google Maps

Imagine you're using Google Maps.

You don't say

> Take me somewhere.

You specify an exact address.

Example:

```text
Country

↓

State

↓

City

↓

Street

↓

House Number
```

Only then can Google find your destination.

Spring does the same thing.

A pointcut expression is simply an **address** of a method.

---

# The Most Famous Expression

You have probably seen this.

```java
@Before("execution(* com.bank.service.PaymentService.transferMoney(..))")
```

Most beginners panic.

Let's remove the fear.

Spring reads this expression **from left to right**.

---

## Part 1 – `execution`

The first word is

```java
execution
```

Read it as

> "I want to intercept **method execution**."

Remember Chapter 3?

Spring AOP only supports **method execution join points**.

That's why almost every Spring AOP expression starts with

```java
execution(...)
```

Think of it as telling Spring:

> "We're talking about methods."

---

## Part 2 – `*`

Now we have

```java
execution(* ...)
```

The first `*` represents the **return type**.

Suppose we have

```java
public void transferMoney()
```

Return type

```text
void
```

Another method

```java
public String customerName()
```

Return type

```text
String
```

Another

```java
public int balance()
```

Return type

```text
int
```

Suppose you don't care about the return type.

Then write

```java
*
```

which means

> Match **any return type**.

Spring interprets

```java
execution(* ...)
```

as

```text
void

OR

String

OR

double

OR

Customer

OR

List<Customer>

Everything.
```

---

# Let's See Spring Thinking

Suppose Spring scans

```java
public void transfer()
```

It asks

> Does `void` match `*`?

Yes.

Next

```java
public Customer getCustomer()
```

Does `Customer` match `*`?

Yes.

Everything matches.

---

# Part 3 – Fully Qualified Class Name

Next

```java
com.bank.service.PaymentService
```

This is simply the class.

Nothing magical.

Spring checks

```text
Current Method

↓

Which class owns this method?
```

Suppose

```java
PaymentService.transferMoney()
```

Match?

Yes.

Suppose

```java
LoanService.approveLoan()
```

Match?

No.

Spring ignores it.

---

# Part 4 – Method Name

Now

```java
transferMoney
```

Suppose the class contains

```java
transferMoney()
```

```java
withdraw()
```

```java
deposit()
```

Spring asks

> Is the method name `transferMoney`?

Only one method matches.

---

Execution becomes

```text
PaymentService

|

transferMoney()   ✓

withdraw()        ✗

deposit()         ✗
```

---

# Part 5 – Parameters

Now we reach

```java
(..)
```

This is one of the most misunderstood parts.

Suppose

```java
transferMoney()
```

No parameters.

Another

```java
transferMoney(long id)
```

One parameter.

Another

```java
transferMoney(long from,
              long to,
              double amount)
```

Three parameters.

What if we don't care?

Write

```java
(..)
```

which means

> Any number of parameters.

Spring accepts

```text
()

(long)

(long,double)

(String,int,long)

Everything
```

---

# Putting It Together

Now read the complete expression.

```java
execution(* com.bank.service.PaymentService.transferMoney(..))
```

Like an English sentence.

> Execute this advice before **any return type**, inside **PaymentService**, method name **transferMoney**, with **any parameters**.

Suddenly it isn't scary anymore.

---

# Visual Understanding

Imagine Spring scans your project.

```text
PaymentService

|

transferMoney()   ✓

withdraw()        ✗

deposit()         ✗

-------------------

LoanService

|

approveLoan()     ✗

rejectLoan()      ✗

-------------------

CustomerService

|

createCustomer()  ✗
```

Only one method matches.

Only that method gets advice.

---

# Wildcards

Now suppose your manager changes the requirement.

> Log every method inside PaymentService.

Instead of

```java
transferMoney
```

write

```java
*
```

Expression

```java
execution(* com.bank.service.PaymentService.*(..))
```

Read it as

> Every method.

Now

```text
transferMoney()

withdraw()

deposit()

update()

delete()

checkBalance()
```

All match.

---

# Another Example

Suppose you have

```java
public void transferMoney()
```

```java
public void transferAmount()
```

```java
public void transferLoan()
```

```java
public void transferSalary()
```

Instead of

```java
*
```

write

```java
transfer*
```

Expression

```java
execution(* PaymentService.transfer*(..))
```

Now Spring matches

```text
transferMoney()

transferAmount()

transferLoan()

transferSalary()
```

Very useful in enterprise applications.

---

# Package Wildcards

Suppose your project looks like this.

```text
com.bank

|

service

    |

    PaymentService

    LoanService

    CustomerService

repository

controller

config
```

Requirement

> Log every service.

Expression

```java
execution(* com.bank.service.*.*(..))
```

Let's decode it.

First `*`

↓

Any class.

Second `*`

↓

Any method.

So Spring reads it as

```text
Package

↓

Any Class

↓

Any Method

↓

Any Parameters
```

---

Matches

```text
PaymentService.transfer()

LoanService.approve()

CustomerService.save()

NotificationService.send()
```

Everything inside the package.

---

# Recursive Packages

Suppose

```text
service

|

payment

loan

customer

notification

admin
```

If we write

```java
service.*
```

Spring only searches

```text
service
```

not

```text
service.payment
```

To include subpackages,

write

```java
service..
```

Notice the **double dot**.

Expression

```java
execution(* com.bank.service..*.*(..))
```

The `..` means

> Search recursively through all child packages.

This is heavily used in enterprise projects.

---

# Parameter Matching

Suppose

```java
public void transfer(long id)
```

You can write

```java
execution(* *(long))
```

Meaning

> Methods having exactly one `long` parameter.

Suppose

```java
public void transfer(String name)
```

Does it match?

No.

Suppose

```java
public void transfer(long id,double amount)
```

Match?

No.

Exactly one long parameter.

---

Now

```java
execution(* *(..))
```

means

Everything.

---

# Spring's Internal Matching

Imagine Spring startup.

It scans

```text
PaymentService.transfer()

↓

Does package match?

Yes

↓

Does class match?

Yes

↓

Does method match?

Yes

↓

Do parameters match?

Yes

↓

Register Advice
```

Later

```text
LoanService.approve()

↓

Package?

Yes

↓

Class?

No

↓

Ignore
```

Spring literally evaluates the expression piece by piece.

---

# A Practical Banking Example

Imagine your application contains these methods:

```java
public void transferMoney(long from, long to, double amount)
```

```java
public void withdraw(long accountId)
```

```java
public void deposit(long accountId)
```

```java
public void generateStatement(long accountId)
```

If the business requirement is:

> Every financial operation must be audited.

Instead of annotating every method manually, you can use a pointcut such as:

```java
execution(* com.bank.service.PaymentService.*(..))
```

Now every current and future method in `PaymentService` is automatically intercepted by the audit aspect. If another developer adds:

```java
public void reverseTransaction(long transactionId)
```

it is immediately covered without changing the aspect.

This is one of the biggest maintenance benefits of AOP.

---

# The Mental Model I Want You to Remember

Whenever you see an `execution()` expression, don't think of it as strange syntax.

Think of it as a **method search query**.

It's similar to searching files in your operating system.

When you write:

```text
*.java
```

you're saying:

> Find every Java file.

Likewise, when you write:

```java
execution(* com.bank.service.*.*(..))
```

you're saying:

> Find every method in every class inside the `service` package.

Spring simply evaluates that search query and applies advice to the matching methods.

---

# Summary

By now, you should be able to read the following without memorization:

```java
execution(* com.bank.service.PaymentService.transferMoney(..))
```

as:

> Match any return type, the `transferMoney` method in `PaymentService`, regardless of its parameters.

And:

```java
execution(* com.bank.service.*.*(..))
```

as:

> Match every method of every class inside the `service` package.

---

# Next Chapter (Where AOP Becomes Really Powerful)

So far, our advice simply runs before a method.

But what if you want to:

- Know **which method** is being executed?
    
- Read the **actual parameter values** (`fromAccount`, `amount`, etc.)?
    
- Log the **return value**?
    
- Measure execution time precisely?
    
- Modify the arguments before the method runs?
    
- Even prevent the method from executing?
    

To do that, we need two extremely important Spring AOP APIs:

- `JoinPoint`
    
- `ProceedingJoinPoint`
    

These objects expose everything about the intercepted method at runtime, and they're the foundation of production-grade logging, auditing, metrics, and security aspects. This is where AOP becomes truly dynamic rather than just declarative.