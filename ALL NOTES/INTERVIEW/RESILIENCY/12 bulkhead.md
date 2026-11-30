---
notion_page_id: 3f5db6aa-17a8-816d-a0af-cf0ea2c5ced4
---
Excellent.

This is one of the most practical resilience patterns because it solves a problem that **Timeout, Retry, and Circuit Breaker cannot solve**.

Many developers think:

> **"I already have Circuit Breaker, so why do I need Bulkhead?"**

That's one of the most common interview questions.

After this chapter, you'll clearly understand the difference.

---

# Chapter 10 — Bulkhead Pattern

> **Goal:** Prevent one slow or failing dependency from consuming all of your application's resources.

---

# A Real Banking Scenario

Suppose we have a Payment Service.

```text
                 Payment Service

                       |
        ---------------------------------

        |               |              |

        ▼               ▼              ▼

 Customer API      Fraud API     Notification API
```

Customers are performing:

- Money Transfer
    
- Balance Check
    
- Bill Payment
    
- UPI Payment
    
- Credit Card Payment
    

Everything works perfectly.

---

## Suddenly...

Notification Service becomes slow.

Normally

```text
Notification

↓

200 ms
```

Today

```text
Notification

↓

30 Seconds
```

---

Question:

Should Money Transfer stop working?

**Absolutely NOT.**

But many applications are written in a way that it does.

---

# Why?

Suppose Tomcat has

```text
200 Threads
```

Every notification request does this.

```text
Thread

↓

Call Notification Service

↓

Wait...

↓

Wait...

↓

Wait...
```

After a while

```text
200 Threads

↓

Busy
```

Now

Money Transfer arrives.

```text
Need Thread

↓

None Available
```

Even though

Payment Database

Fraud Service

Customer Service

are all healthy.

Only Notification was slow.

---

This is exactly what the Bulkhead Pattern solves.

---

# Why Is It Called Bulkhead?

The name comes from ships.

Imagine a ship.

```
 ________________________

|                        |

|   Cargo     Engine     |

|________________________|

```

The ship is divided into compartments.

These compartments are called

```text
Bulkheads
```

If water enters one compartment

```
 ________________________

|~~~~~~~|               |

| Water |    Engine     |

|_______|_______________|

```

Only that compartment floods.

The ship still floats.

Without bulkheads

```
 ________________________

|~~~~~~~~~~~~~~~~~~~~~~~~|

|~~~~~~~~~~~~~~~~~~~~~~~~|

|~~~~~~~~~~~~~~~~~~~~~~~~|

```

Entire ship sinks.

---

Exactly the same idea in software.

Instead of isolating water,

we isolate

- Threads
    
- CPU
    
- Memory
    
- Connection Pools
    

---

# Without Bulkhead

Suppose

```text
Payment Service

200 Threads
```

Requests

```
Transfer

↓

Thread
```

Notification

↓

Thread

Report Generation

↓

Thread

Everything uses

```text
Same Thread Pool
```

If one dependency becomes slow

```text
Notification

↓

Consumes

↓

All Threads
```

Entire application becomes unavailable.

---

# With Bulkhead

Instead

```
Payment Service

Transfer Threads

50

----------------

Notification Threads

20

----------------

Reporting Threads

10

----------------

General Threads

120
```

Now

Notification becomes slow.

```
Notification

↓

20 Threads Busy
```

Transfer

```
50 Threads

↓

Still Available
```

Customers can still transfer money.

Exactly what we wanted.

---

# Bulkhead Definition

Bulkhead means

> **Reserve resources for different operations so that failure in one area cannot consume resources needed by another area.**

---

# Types of Bulkhead

Resilience4j supports two implementations.

```
Semaphore Bulkhead

ThreadPool Bulkhead
```

These are extremely different.

Let's understand both.

---

# 1. Semaphore Bulkhead

This is the simplest one.

Imagine

```text
Maximum Concurrent Calls

5
```

Timeline

```
Request 1

↓

Allowed
```

Request 2

↓

Allowed

...

Request 5

↓

Allowed

Request 6

↓

Rejected

````

Only five requests can execute simultaneously.

The sixth request immediately fails.

No waiting.

No queue.

---

Think of it like a restaurant.

Restaurant has

```text
5 Tables
````

Customer 1

↓

Seat Available

Customer 2

↓

Seat Available

Customer 6

↓

No Table

↓

Come Later

````

Very simple.

---

# Spring Boot Implementation

## application.yml

```yaml
resilience4j:

  bulkhead:

    instances:

      fraudService:

        maxConcurrentCalls: 5

        maxWaitDuration: 0
````

Meaning

Only

```text
5 Requests
```

can execute.

The sixth request immediately gets rejected.

---

## Service

```java
@Service
public class PaymentService {

    @Bulkhead(
            name="fraudService",
            type=Bulkhead.Type.SEMAPHORE,
            fallbackMethod="fallback")
    public String validateFraud(){

        return restClient.get()

                .uri("/fraud")

                .retrieve()

                .body(String.class);

    }

}
```

Simple.

---

# Internally

Semaphore

```
Available

5
```

Request

↓

Acquire Permit

↓

Permit Available?

```
Yes

↓

Execute
```

Else

↓

Throw

```text
BulkheadFullException
```

---

# 2. Thread Pool Bulkhead

Now let's see something much more interesting.

Instead of

limiting

calls,

we create

a dedicated thread pool.

Example

```
Notification

↓

Own Thread Pool

↓

20 Threads
```

Fraud

↓

Own Thread Pool

↓

30 Threads

Transfer

↓

Own Thread Pool

↓

100 Threads

---

Now

Notification

↓

30 Seconds

↓

20 Threads Busy

```

Transfer

```

100 Threads

↓

Still Free

````

Perfect.

---

# Spring Boot Configuration

```yaml
resilience4j:

 thread-pool-bulkhead:

   instances:

     notificationService:

       coreThreadPoolSize: 5

       maxThreadPoolSize: 10

       queueCapacity: 20
````

---

Service

```java
@Bulkhead(
    name="notificationService",
    type=Bulkhead.Type.THREADPOOL)
public CompletableFuture<String> sendNotification(){

}
```

Notice

ThreadPool Bulkhead

requires

```java
CompletableFuture
```

because it executes asynchronously.

---

# Difference

|Semaphore|ThreadPool|
|---|---|
|Limits concurrent calls|Uses separate thread pool|
|No queue|Queue supported|
|Very lightweight|More resources|
|Synchronous|Asynchronous|
|Faster|Slightly slower|
|No thread switching|Thread switching|

---

# Banking Example

Suppose

Payment Service

calls

```text
Fraud

Notification

Statement

Audit
```

Should Statement Generation

consume all Payment threads?

No.

Statement generation might take

```text
30 seconds
```

Money Transfer should finish within

```text
500 ms
```

ThreadPool Bulkhead isolates

Statement Service

from

Payment Service.

---

# Internal Architecture

Without Bulkhead

```
             200 Threads

                    |

    -------------------------------

    |      |      |      |      |

 Fraud Notify Audit Report Payment
```

Everything competes for the same pool.

---

With Bulkhead

```
Fraud Pool

40 Threads

------------------

Notification Pool

20 Threads

------------------

Payment Pool

100 Threads

------------------

Reporting Pool

20 Threads
```

One pool cannot starve another.

---

# Which One Should I Use?

Excellent interview question.

### Semaphore Bulkhead

Use when

- Method is synchronous
    
- Fast execution
    
- CPU-bound work
    
- You only need concurrency limits
    

Example

```
Balance Inquiry

Customer Lookup

Account Validation
```

---

### ThreadPool Bulkhead

Use when

- External HTTP calls
    
- Slow I/O
    
- Long-running tasks
    
- Remote services
    

Example

```
Notification

Statement Generation

PDF Creation

Email

External APIs
```

---

# Common Mistakes

### Mistake 1

Very small pool

```text
2 Threads
```

Everything gets rejected.

---

### Mistake 2

Huge pool

```text
500 Threads
```

No isolation.

High memory usage.

---

### Mistake 3

Using ThreadPool everywhere

Semaphore is much lighter.

Use ThreadPool only when you actually need asynchronous isolation.

---

### Mistake 4

No fallback

If the bulkhead is full,

always consider what the business should do next.

---

# Interview Question

### Why do we need Bulkhead if we already have Circuit Breaker?

Excellent answer:

> Circuit Breaker protects a service from repeatedly calling an unhealthy dependency. Bulkhead protects the caller by preventing one dependency from consuming all available resources. They solve different problems and are often used together.

---

# Interview Question

### Difference between Semaphore and ThreadPool Bulkhead?

A strong answer:

- **Semaphore Bulkhead** limits the number of concurrent executions using permits. It is lightweight and ideal for synchronous operations.
    
- **ThreadPool Bulkhead** isolates work by executing it in a dedicated thread pool with its own queue. It is suitable for asynchronous and I/O-bound operations.
    

---

# Complete Enterprise Resilience Pipeline

Now our architecture looks like this:

```
Client
    │
    ▼
HTTP Timeout
    │
    ▼
Retry
    │
    ▼
Exponential Backoff
    │
    ▼
Jitter
    │
    ▼
Circuit Breaker
    │
    ▼
Bulkhead
    │
    ▼
Fallback
    │
    ▼
Business Logic
```

Each layer addresses a different failure mode.

---

# ⭐ One Important Enterprise Discussion

The examples above use annotations because they're easy to understand. In **real enterprise Spring Boot applications**, Bulkheads are often configured **programmatically** so different downstream services can have different limits based on traffic, SLAs, and hardware.

For example:

- Fraud Service → 50 concurrent calls
    
- Notification Service → 20 concurrent calls
    
- Statement Service → 5 concurrent calls
    
- Credit Bureau API → 10 concurrent calls
    

These values are chosen after **load testing**, not by guesswork.

---

# Next Chapter — Rate Limiter

This is another pattern that is frequently confused with Bulkhead.

Many developers think:

> "Both Rate Limiter and Bulkhead reject requests. Aren't they the same?"

The answer is **no**.

We'll explore:

- Rate Limiter vs Bulkhead (the biggest confusion in interviews)
    
- Token Bucket algorithm
    
- Fixed Window
    
- Sliding Window
    
- Leaky Bucket
    
- Resilience4j implementation
    
- Protecting APIs from abuse
    
- Banking and fintech use cases
    
- Production tuning and best practices
    

This chapter will also include complete Spring Boot implementations and a comparison of the algorithms used by cloud providers and API gateways.