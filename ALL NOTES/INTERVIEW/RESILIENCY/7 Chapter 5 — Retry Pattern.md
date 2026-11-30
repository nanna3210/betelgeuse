---
notion_page_id: 3f5db6aa-17a8-81d4-95e2-d5934e2d0bee
---
Excellent. Now we are entering one of the **most dangerous resilience patterns**.

Many junior developers think:

> **"Retry makes the application more reliable."**

That is only **half true**.

In reality:

> **A poorly implemented retry can take down an entire production system.**

Large companies such as Amazon, Netflix, Google, and banks are very careful about retry policies because retries can either save a system or destroy it.

---

# Chapter 5 — Retry Pattern

> **Goal:** Understand what Retry really is, when to use it, when not to use it, and how Spring Boot + Resilience4j implements it internally.

---

# 1. Why Do We Need Retry?

Let's start with a simple scenario.

```text
Payment Service
        │
        │ HTTP
        ▼
Fraud Service
```

Normally

```
Request
   │
   ▼
Fraud Service
   │
   ▼
Success
```

Life is good.

---

Now imagine this happens.

```
Request
   │
   ▼
Network Glitch
   │
   X
```

One packet was lost.

Nothing is wrong with Fraud Service.

Nothing is wrong with Payment Service.

It was just a temporary network issue.

Should we fail the payment?

Probably not.

Instead we try again.

```
Attempt 1

↓

Network Error

↓

Attempt 2

↓

Success
```

Retry has just hidden a temporary infrastructure problem from the customer.

---

# Retry Definition

Retry means

> **Automatically execute the same operation again after a failure, expecting that the failure is temporary.**

Notice one very important phrase.

## Temporary failure.

Retry assumes

> **The next attempt has a reasonable chance of succeeding.**

If that assumption is false,

Retry becomes harmful.

---

# 2. What Kind of Failures Should Be Retried?

This is where senior engineers think differently.

Let's classify failures.

|Failure|Retry?|Why?|
|---|---|---|
|Temporary network glitch|✅ Yes|Network may recover|
|Connection timeout|✅ Usually|Temporary|
|503 Service Unavailable|✅ Usually|Service overloaded or restarting|
|502 Bad Gateway|✅ Usually|Gateway issue|
|Pod restarting|✅ Yes|New pod becomes available|
|Kafka leader election|✅ Yes|Temporary|
|Database deadlock|✅ Yes|Another transaction may complete|
|DNS temporary failure|✅ Often|DNS can recover|
|404 Customer Not Found|❌ No|Customer doesn't exist|
|Validation Error|❌ No|Input is wrong|
|Invalid OTP|❌ No|User entered wrong value|
|Invalid Password|❌ No|Retrying won't fix it|
|IllegalArgumentException|❌ No|Programming/input error|

Notice something.

Retry is about **recoverable failures**, not **business failures**.

---

# Banking Example

Customer transfers ₹20,000.

```
Payment Service

↓

Fraud Service
```

### Case 1

Network timeout

```
Attempt 1

↓

Timeout

↓

Retry

↓

Success
```

Payment succeeds.

Customer is happy.

---

### Case 2

```
Customer does not exist
```

Attempt 1

↓

404

↓

Retry

↓

404

↓

Retry

↓

404

↓

Retry

↓

404

```
Still fails.
```

Retry only wasted CPU, threads, and network bandwidth.

---

# 3. Naive Retry

Many beginners write code like this.

```java
public String callFraud() {

    while(true){

        try{

            return fraudClient.validate();

        }catch(Exception e){

        }

    }

}
```

Looks innocent.

What happens if Fraud Service is down?

```
Attempt 1

↓

Fail

↓

Attempt 2

↓

Fail

↓

Attempt 3

↓

Fail

↓

...
```

Forever.

CPU usage increases.

Threads never finish.

This is an infinite retry loop.

Never do this.

---

# 4. Limited Retry

Instead

```
Attempt 1

↓

Fail

↓

Attempt 2

↓

Fail

↓

Attempt 3

↓

Fail

↓

Give Up
```

Now the application eventually stops.

---

# 5. Retry Timeline

Suppose

```
Maximum Attempts = 3
```

Timeline

```
0 ms

↓

Attempt 1

↓

Failure

↓

Retry

↓

Attempt 2

↓

Failure

↓

Retry

↓

Attempt 3

↓

Success
```

---

# 6. Internal Working

Let's see what Resilience4j actually does.

Suppose

```java
@Retry(name="fraudService")
```

Internally

```
Controller

↓

Retry Proxy

↓

Payment Service

↓

Fraud Client
```

When the method throws an exception

```
Retry Proxy

↓

Should Retry?

      │
  Yes │ No
      ▼
Sleep

↓

Call Again
```

Notice

Your service doesn't contain retry logic.

The proxy does.

---

# 7. Retry State Machine

Internally it looks like

```
Attempt 1

↓

Success?

↓

Yes → Return

↓

No

↓

Attempts Remaining?

↓

Yes

↓

Wait

↓

Attempt Again

↓

No

↓

Throw Exception
```

Simple.

Yet extremely powerful.

---

# 8. Spring Boot Implementation

## Dependency

Already added

```xml
resilience4j-spring-boot3
```

---

## application.yml

```yaml
resilience4j:

  retry:

    instances:

      fraudService:

        max-attempts: 3

        wait-duration: 2s

        retry-exceptions:

          - java.net.SocketTimeoutException

          - java.io.IOException
```

Meaning

```
Maximum attempts

↓

3
```

Wait

```
2 seconds
```

between attempts.

---

## Service

```java
@Service
public class PaymentService {

    @Retry(name = "fraudService")

    public String validateFraud() {

        return restClient.get()

                .uri("/fraud/validate")

                .retrieve()

                .body(String.class);

    }

}
```

That's it.

Retry is automatically applied.

---

# 9. With Fallback

```java
@Retry(
    name="fraudService",
    fallbackMethod="fallback")
```

Fallback

```java
public String fallback(Exception ex){

    return "Fraud Service unavailable";

}
```

Timeline

```
Attempt 1

↓

Fail

↓

Attempt 2

↓

Fail

↓

Attempt 3

↓

Fail

↓

Fallback
```

---

# 10. Which Exceptions Should We Retry?

Very important.

Configuration

```yaml
retry-exceptions:

   - java.net.SocketTimeoutException

   - java.io.IOException

ignore-exceptions:

   - CustomerNotFoundException

   - ValidationException

   - IllegalArgumentException
```

This is much smarter than retrying every exception.

---

# 11. The Biggest Problem With Retry

Suppose Fraud Service is completely down.

1000 users.

```
1000 Requests
```

Retry = 3 attempts.

Actual traffic

```
1000

↓

3000 Requests
```

You just tripled your traffic.

The already struggling Fraud Service now receives three times more requests.

It becomes even slower.

This is called a **retry storm**.

---

# Retry Storm

```
Fraud Service Slow

↓

Clients Retry

↓

More Requests

↓

Fraud Service Slower

↓

More Retries

↓

Even More Requests
```

Positive feedback loop.

Exactly the opposite of resilience.

---

# Why Retry Alone Is Dangerous

Retry without Circuit Breaker

```
Client

↓

Retry

↓

Retry

↓

Retry

↓

Retry

↓

Retry
```

Even though service is dead.

This wastes

- CPU
    
- Threads
    
- Memory
    
- Network
    

---

Retry should almost always be combined with

```
Retry

↓

Circuit Breaker
```

The circuit breaker eventually says

```
Stop!

Service is unhealthy.

Don't retry anymore.
```

---

# Common Mistakes

## Mistake 1

Retry everything.

Wrong.

---

## Mistake 2

Infinite retries.

Wrong.

---

## Mistake 3

Retry without timeout.

Wrong.

One attempt might never finish.

---

## Mistake 4

Retry immediately.

```
Attempt 1

↓

Fail

↓

Attempt 2

↓

Fail

↓

Attempt 3
```

No delay.

This increases pressure.

We'll solve this with **Exponential Backoff** in the next chapter.

---

## Mistake 5

Retry payment APIs that aren't idempotent.

This deserves its own discussion.

Imagine:

```
POST /transfer
```

First request succeeds.

Response is lost.

Client retries.

Now

Money transferred twice.

Oops.

Retrying non-idempotent operations without protection is one of the most expensive mistakes in distributed systems.

---

# Interview Question

### Why shouldn't every exception be retried?

Because retries only make sense for **transient failures**. Business errors (like validation failures or missing data) will not succeed on another attempt, so retrying wastes resources and increases load.

---

# Interview Question

### Why is Retry usually combined with Timeout?

Because if a request never times out, the first attempt may block forever and the retry will never execute.

---

# Interview Question

### Why is Retry usually combined with Circuit Breaker?

Because Retry helps recover from short-lived failures, while the Circuit Breaker prevents endless retries against a persistently failing service. Together they improve resilience without overwhelming downstream systems.

---

# Enterprise-Level Discussion: The Hidden Danger of Retrying POST Requests

We've briefly touched on retrying a payment API, but this topic is so important that it deserves an entire chapter.

Imagine this API:

```http
POST /payments
```

The client sends a payment request.

The server **successfully debits the account**, but the network fails before the response reaches the client.

From the client's perspective, it looks like the request failed.

Should it retry?

If it does, could the customer be charged twice?

This leads us to one of the most critical concepts in distributed systems:

# **Idempotency**

Understanding idempotency is essential before using retries on write operations. In the next chapter, we'll explore:

- What idempotency really means.
    
- Why `GET`, `PUT`, `DELETE`, and `POST` behave differently.
    
- How payment gateways avoid duplicate charges.
    
- The purpose of **Idempotency Keys**.
    
- Database designs for idempotent APIs.
    
- Production-grade Spring Boot implementations used in enterprise banking systems.
    

This is one of the most frequently discussed topics in senior backend and microservices interviews.