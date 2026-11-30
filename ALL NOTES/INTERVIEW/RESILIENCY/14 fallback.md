---
notion_page_id: 3f5db6aa-17a8-8162-a0c2-cb805e236147
---
Excellent.

Now we reach what many architects consider the **most important business pattern** in resilience.

Everything we've learned so far—

- Timeout
    
- Retry
    
- Circuit Breaker
    
- Bulkhead
    
- Rate Limiter
    

—answers one question:

> **How do we detect and stop failures?**

Now we answer a different question:

> **What should we do after we stop the failure?**

That is the job of **Fallback**.

---

# Chapter 12 — Fallback Pattern

> **Goal:** Provide an alternative response when the primary operation cannot be completed.

---

# What is a Fallback?

A **Fallback** is an **alternative execution path** used when the primary operation fails.

Think of it as a **Plan B**.

Instead of:

```text
Payment Service

↓

Fraud Service

↓

Failure

↓

Application Crash
```

we get

```text
Payment Service

↓

Fraud Service

↓

Failure

↓

Fallback

↓

Graceful Response
```

Notice something important.

**Fallback doesn't fix the failure.**

It simply gives the application another way to continue.

---

# Real Banking Example

Customer opens the mobile banking app.

Dashboard requires:

```text
Dashboard

↓

Customer Profile

↓

Account Balance

↓

Offers

↓

Notifications
```

Now suppose

Notification Service is down.

Should the dashboard fail?

Absolutely not.

Instead

```text
Dashboard

↓

Profile ✔

Balance ✔

Offers ✔

Notifications ❌

↓

Fallback

↓

"Notifications are temporarily unavailable."
```

Customer can still use the application.

---

# Another Banking Example

Money Transfer

```text
Payment Service

↓

Notification Service

↓

SMS
```

SMS Gateway fails.

Should the transfer fail?

No.

Fallback:

```text
Transfer Completed

↓

Store Notification

↓

Retry Later
```

The money transfer succeeds.

Only the notification is delayed.

---

# Types of Fallback

Enterprise systems don't use only one kind of fallback.

There are several strategies.

---

# 1. Static Fallback

Simplest type.

Original

```java
return fraudClient.validate();
```

Fallback

```java
return "Fraud Service unavailable";
```

Very common.

---

# Spring Boot Implementation

```java
@Service
public class PaymentService {

    @CircuitBreaker(
            name = "fraudService",
            fallbackMethod = "fallback")
    public String validateFraud() {

        return restClient.get()

                .uri("/fraud/validate")

                .retrieve()

                .body(String.class);

    }

    public String fallback(Exception ex) {

        return "Fraud Service unavailable.";

    }

}
```

Execution

```text
Payment

↓

Fraud Service

↓

Exception

↓

Fallback

↓

Return Default Message
```

---

# 2. Cached Fallback

Suppose Customer Profile Service is unavailable.

Instead of failing,

return previously cached data.

```text
Customer Profile

↓

Redis Cache

↓

Found

↓

Return Cached Profile
```

Customer sees

```text
Profile

Updated

10 Minutes Ago
```

Much better than

```text
HTTP 500
```

---

Example

```java
public Customer fallback(Exception ex){

    return redisTemplate.opsForValue()

            .get("customer:101");

}
```

---

# 3. Alternative Service Fallback

Suppose

Primary Exchange Rate API

fails.

```text
Payment Service

↓

Primary API

↓

Failure
```

Fallback

↓

Secondary Provider

```text
Payment

↓

Secondary Exchange API

↓

Success
```

Many banks have multiple providers.

---

# 4. Queue-Based Fallback

Very common.

Notification fails.

Instead of

```text
Throw Exception
```

Fallback

```text
Kafka

↓

notification-retry-topic
```

Later

Notification Worker

↓

Send SMS

Perfect.

---

# 5. Business Fallback

This is where architecture becomes interesting.

Suppose

Fraud Service

is unavailable.

Should every payment fail?

Maybe not.

Business decides:

```text
Transfer < ₹1000

↓

Allow
```

Transfer

```text
₹10 Lakhs

↓

Reject
```

This is not a technical decision.

It is a **business rule**.

---

# Internal Flow

```text
Controller

↓

Circuit Breaker

↓

Payment Service

↓

Fraud Service

↓

Failure

↓

Fallback

↓

Alternative Logic

↓

Return Response
```

---

# Spring Boot Fallback Rules

Fallback method must

- Have the same return type
    
- Accept the same parameters
    
- Last parameter can be Exception
    

Example

Original

```java
public String transfer(
        String account)
```

Fallback

```java
public String transferFallback(

        String account,

        Exception ex)
```

Resilience4j automatically calls it.

---

# Complete Example

```java
@Service
public class PaymentService {

    private final RestClient restClient;

    public PaymentService(RestClient restClient) {
        this.restClient = restClient;
    }

    @CircuitBreaker(
            name = "fraudService",
            fallbackMethod = "fallback")
    public String transferMoney() {

        return restClient.get()

                .uri("/fraud/validate")

                .retrieve()

                .body(String.class);

    }

    public String fallback(Exception ex) {

        return "Payment accepted. Fraud verification pending.";

    }

}
```

Notice something.

The fallback is **business-specific**.

---

# Should Every API Have a Fallback?

Absolutely not.

This is one of the biggest mistakes beginners make.

Example

```text
Login API
```

Authentication Server fails.

Fallback

```text
"Login Successful"
```

Imagine that.

That would be a security disaster.

---

Another example

```text
Money Transfer
```

Database unavailable.

Fallback

```text
"Transfer Successful"
```

No.

Never.

Fallback must preserve business correctness.

---

# Where Fallback Makes Sense

|API|Fallback?|Example|
|---|---|---|
|Notifications|✅ Yes|Queue for later|
|Recommendations|✅ Yes|Return empty list|
|News Feed|✅ Yes|Cached data|
|Exchange Rates|✅ Yes|Secondary provider|
|Fraud Check|⚠️ Depends|Business decision|
|Login|❌ Usually No|Fail securely|
|Money Transfer Commit|❌ No|Never fake success|
|Account Balance Update|❌ No|Must be correct|

---

# Common Mistakes

## Returning fake success

Wrong

```text
Payment Failed

↓

Return

Payment Successful
```

Never lie.

---

## Ignoring exception

Wrong

```java
catch(Exception e){

}
```

Always log.

Always monitor.

---

## Returning stale data forever

Cache should expire.

Example

```text
Balance

Yesterday
```

is dangerous.

---

# Enterprise Example

Imagine

```text
Customer

↓

Dashboard API
```

Dashboard needs

```text
Profile

Balance

Offers

Notifications

Reward Points
```

If Rewards Service fails

Fallback

```text
Reward Points

Unavailable
```

Everything else works.

Customer experience remains good.

---

# Complete Resilience Pipeline

```text
Client
   │
   ▼
Rate Limiter
   │
   ▼
Bulkhead
   │
   ▼
Timeout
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
Fallback
   │
   ▼
Business Logic
```

Notice

Fallback is the **last defense** before the application returns a response.

---

# Interview Questions

### What is the difference between Circuit Breaker and Fallback?

**Circuit Breaker** decides **whether to call** the downstream service.

**Fallback** decides **what to return** if the downstream call cannot be completed.

---

### Can every service have a fallback?

No.

Only where the business can tolerate degraded functionality.

For critical operations like payment commits or authentication, returning fake success would be incorrect.

---

### Can one fallback call another service?

Yes.

Examples include:

- Secondary exchange rate provider
    
- Redis cache
    
- Kafka queue
    
- Read replica
    
- Backup service
    

But be careful: if your fallback depends on another unreliable service, you've just moved the problem.

---

# ⭐ Enterprise Discussion — Fallback Is a Business Decision

This is the biggest lesson of this chapter.

Many developers think:

> "Fallback is a technical feature."

It's not.

Consider these two operations:

### Notification Service

```text
SMS Failed

↓

Queue Message

↓

Send Later
```

Excellent fallback.

---

### Payment Settlement

```text
Database Failed

↓

Return Success Anyway
```

Completely unacceptable.

So the question isn't:

> "Can I write a fallback method?"

The real question is:

> **"What outcome keeps the business correct while minimizing customer impact?"**

That answer comes from collaboration between developers, architects, product owners, risk teams, and compliance teams.

---

# Next Chapter — Fail Fast

Now we'll learn another principle used by companies like Amazon and Netflix:

> **Don't waste time on requests that are guaranteed to fail.**

We'll cover:

- What **Fail Fast** means.
    
- Why it's different from Circuit Breaker.
    
- Validation vs Fail Fast.
    
- Resource protection.
    
- Spring Boot implementation.
    
- Banking examples.
    
- How Fail Fast reduces cascading failures.
    
- Common interview questions.
    

By the end of the resilience module, you'll be able to design a production-grade resilience strategy rather than just adding a few Resilience4j annotations.