---
notion_page_id: 3f5db6aa-17a8-8164-bca2-ded7228c2e38
---
Excellent.

This chapter is one of the **most frequently asked interview topics** because many developers confuse **Rate Limiter** with **Bulkhead**.

An interviewer might ask:

> **"Both Bulkhead and Rate Limiter reject requests. What's the difference?"**

Most candidates struggle.

After this chapter, you won't.

---

# Chapter 11 — Rate Limiter

## What Problem Does Rate Limiter Solve?

Let's start with a real banking example.

Suppose your bank has an API:

```http
POST /api/payment/transfer
```

Everything is working normally.

Traffic:

```text
100 Requests/Second
```

Suddenly...

A bug in the mobile application causes every phone to send requests continuously.

Instead of

```text
100 requests/sec
```

you suddenly receive

```text
50,000 requests/sec
```

The Payment Service is healthy.

The database is healthy.

Fraud Service is healthy.

But **the incoming traffic itself** is too high.

Should the application try to process all 50,000 requests?

No.

That's where a Rate Limiter comes in.

---

# Definition

A **Rate Limiter** controls **how many requests are allowed during a specific time period**.

Example:

```text
100 requests

per

1 second
```

The 101st request is rejected.

Notice something.

It doesn't care:

- whether the service is healthy,
    
- whether the dependency is slow,
    
- whether another service failed.
    

It only cares about **request rate**.

---

# Real Life Analogy

Imagine a movie theater.

Doors open at 9:00 AM.

The manager decides:

```text
Allow

10 people

every minute
```

If 500 people arrive together,

the manager doesn't let everyone rush in.

He controls the entry rate.

That's exactly what a Rate Limiter does.

---

# Without Rate Limiter

```text
Clients

↓

50,000 Requests

↓

Payment Service

↓

Database
```

Result

- CPU spikes
    
- Memory increases
    
- Connection pool exhausted
    
- Database overloaded
    

Eventually

```text
503 Service Unavailable
```

---

# With Rate Limiter

```text
Clients

↓

50,000 Requests

↓

Rate Limiter

↓

100 Requests

↓

Payment Service
```

Only the allowed number reaches your application.

---

# Bulkhead vs Rate Limiter

This is the biggest interview question.

## Bulkhead

Protects

```text
Internal Resources
```

Example

```text
Maximum

20 Threads
```

---

## Rate Limiter

Protects

```text
Incoming Traffic
```

Example

```text
100 Requests/Second
```

---

Think like this:

Bulkhead says

> "I have only 20 workers."

Rate Limiter says

> "Only 100 customers may enter every second."

Different problems.

---

# Example

Suppose

```text
1000 Users
```

arrive.

Rate Limiter

```text
100/sec
```

Only

```text
100
```

are admitted.

Inside the application,

Bulkhead

```text
20 Threads
```

ensures that Notification Service cannot consume all worker threads.

They complement each other.

---

# Different Rate Limiting Algorithms

Enterprise systems don't all use the same algorithm.

The most common are:

1. Fixed Window
    
2. Sliding Window
    
3. Token Bucket
    
4. Leaky Bucket
    

Let's study each.

---

# 1. Fixed Window Algorithm

Suppose

```text
Limit

100 Requests

per Minute
```

Timeline

```text
10:00:00

↓

Counter = 0
```

Every request increments the counter.

```text
Request 1

Counter = 1
```

...

```text
Request 100

Counter = 100
```

Request 101

↓

Rejected.

At

```text
10:01:00
```

Counter resets.

Simple.

---

## Problem

Imagine

```text
10:00:59

100 Requests
```

Then immediately

```text
10:01:00

100 Requests
```

Within one second,

the system accepted

```text
200 Requests
```

This is called the **boundary problem**.

---

# 2. Sliding Window

Instead of fixed minutes,

consider the **last 60 seconds**.

Timeline

```text
Current Time

↓

Look Back

60 Seconds
```

As old requests expire,

they leave the window.

Traffic becomes smoother.

Much better.

---

# 3. Token Bucket

This is the most widely used algorithm.

Imagine a bucket.

```text
Bucket

Capacity

10 Tokens
```

Every request needs

```text
1 Token
```

Initially

```text
10 Tokens
```

Request

↓

Take Token

↓

9 Tokens

Another Request

↓

8 Tokens

...

Eventually

```text
0 Tokens
```

Next request

↓

Rejected.

---

# Token Refill

Every second

```text
+2 Tokens
```

are added.

Example

```text
Bucket

0
```

One second later

```text
2 Tokens
```

Now two more requests are allowed.

---

# Why Token Bucket Is Great

Suppose nobody uses the API for one minute.

Bucket fills completely.

When traffic suddenly arrives,

the application can handle a short burst.

Example

```text
Capacity

100
```

Traffic

```text
80 Requests
```

Immediately accepted.

Very flexible.

---

# 4. Leaky Bucket

Imagine a bucket with a small hole.

Water enters quickly.

```text
█████████████
```

But leaves

at a constant speed.

This smooths traffic.

Applications use this to ensure downstream systems receive requests at a stable rate.

---

# Spring Boot Implementation

## Dependency

Already included

```xml
resilience4j-spring-boot3
```

---

## application.yml

```yaml
resilience4j:

  ratelimiter:

    instances:

      paymentService:

        limitForPeriod: 10

        limitRefreshPeriod: 1s

        timeoutDuration: 0
```

Meaning

```text
10 Requests

Every

1 Second
```

---

# Service

```java
@Service
public class PaymentService {

    @RateLimiter(
            name = "paymentService",
            fallbackMethod = "fallback")
    public String transferMoney() {

        return "Payment Successful";

    }

    public String fallback(
            RequestNotPermitted ex) {

        return "Too many requests. Please try again later.";

    }

}
```

Simple.

---

# Internal Working

Suppose

```text
Limit

5 Requests
```

Timeline

```text
Request 1

↓

Permit Granted
```

Request 2

↓

Permit Granted

...

Request 5

↓

Granted

Request 6

↓

Rejected

No permit available.

---

# Banking Example

Imagine

UPI Transfer API

Normally

```text
1000 Requests/sec
```

Festival sale

↓

```text
150,000 Requests/sec
```

Rate Limiter

↓

Allows

```text
10,000/sec
```

Remaining requests receive

```http
HTTP 429

Too Many Requests
```

The system stays alive instead of crashing.

---

# Combining Everything

Enterprise architecture

```text
Client
   │
   ▼
API Gateway
   │
   ▼
Rate Limiter
   │
   ▼
Authentication
   │
   ▼
Bulkhead
   │
   ▼
Retry
   │
   ▼
Circuit Breaker
   │
   ▼
Payment Service
```

Notice

Rate Limiter is usually placed near the edge of the system because it controls incoming traffic before expensive processing begins.

---

# Common Mistakes

## Mistake 1

Setting limits too low.

```text
1 Request

Per Minute
```

Nobody can use the application.

---

## Mistake 2

Setting limits too high.

```text
1 Million

Per Second
```

Provides almost no protection.

---

## Mistake 3

Using the same limit for every API.

Example

Balance inquiry:

```text
1000/sec
```

Money transfer:

```text
50/sec
```

Different operations have different costs and risks.

---

## Mistake 4

Returning

```http
500
```

Instead of

```http
429 Too Many Requests
```

Clients should clearly know they've exceeded a rate limit.

---

# Interview Questions

### Difference between Bulkhead and Rate Limiter?

A concise answer:

- **Bulkhead** protects **internal resources** (threads, connection pools, execution capacity).
    
- **Rate Limiter** protects against **excessive incoming traffic** by limiting requests over time.
    

---

### Which algorithm is most common?

The **Token Bucket** algorithm is widely used because it allows short bursts while maintaining a controlled average request rate.

---

### Why return HTTP 429?

Because it explicitly tells the client that the request was rejected due to rate limiting, allowing well-behaved clients to back off and retry later.

---

# ⭐ Enterprise Discussion: Where Should You Apply Rate Limiting?

This is where real system design differs from examples.

You can apply rate limiting at multiple layers:

|Layer|Purpose|
|---|---|
|CDN|Protect against massive internet traffic|
|API Gateway|Global request limiting before requests reach services|
|Service|Business-specific limits (e.g., OTP generation)|
|User Level|Prevent abuse by individual users|
|IP Level|Protect against bot traffic|
|API Key Level|Control partner or third-party usage|

For example:

- **OTP API** → Maximum 5 requests per phone number every 10 minutes.
    
- **Login API** → Maximum 10 failed attempts per account per hour.
    
- **Money Transfer API** → Maximum 20 transfers per minute per customer.
    
- **Public Product Search API** → Much higher limits because it's read-only.
    

This layered approach provides much stronger protection than relying on a single rate limiter.

---

# Resilience Module Progress

We've now covered:

- ✅ Timeout
    
- ✅ Retry
    
- ✅ Exponential Backoff
    
- ✅ Jitter
    
- ✅ Circuit Breaker
    
- ✅ Bulkhead
    
- ✅ Rate Limiter
    

The remaining key resilience topics are:

1. **Fallback Pattern** (how to gracefully degrade functionality)
    
2. **Fail Fast**
    
3. **Graceful Degradation**
    
4. **Health Checks (Liveness & Readiness)**
    
5. **Observability of resilience (Micrometer, Prometheus, Grafana)**
    
6. **Combining all Resilience4j patterns in a production-grade Spring Boot microservice**
    

These final chapters will bring everything together into a complete enterprise resilience strategy.