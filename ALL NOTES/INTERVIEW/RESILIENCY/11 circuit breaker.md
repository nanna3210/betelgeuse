---
notion_page_id: 3f5db6aa-17a8-8109-b487-ea78737bcbc2
---
Excellent.

Now we are entering what many people consider **the heart of Resilience4j**.

If someone asks in an interview:

> **"Explain Circuit Breaker."**

Most developers answer:

> "It stops calling a failed service."

That answer is **only 5% of the story**.

By the end of this chapter, you'll understand:

- Why Netflix created Hystrix (the predecessor of Resilience4j)
    
- How a Circuit Breaker works internally
    
- How it calculates failure rates
    
- Why there are three states
    
- How Spring Boot implements it
    
- How enterprise banking systems tune it
    

---

# Chapter 9 — Circuit Breaker

## Why Was Circuit Breaker Invented?

Let's revisit our banking system.

```text
                Customer
                    │
                    ▼
             Payment Service
                    │
                    ▼
              Fraud Service
                    │
                    ▼
               PostgreSQL
```

Imagine the database crashes.

Fraud Service now returns

```http
HTTP 500
```

for every request.

---

## What Happens Without Circuit Breaker?

Payment Service continues calling Fraud Service.

```text
Request 1

↓

HTTP Call

↓

500 Error
```

Second request

↓

500

Third request

↓

500

Fourth request

↓

500

...

Nothing changes.

The service is down.

Yet we keep calling it.

---

# A Real-World Analogy

Imagine you walk to your office.

You reach the entrance.

A security guard says:

> **"The office is closed today."**

Would you:

- Go home?
    

Or

- Knock on the door every second for the next hour?
    

Without a Circuit Breaker, your application behaves like the second person.

---

# Why Is This Bad?

Every failed request still consumes:

- Network bandwidth
    
- CPU
    
- Threads
    
- Memory
    
- Connection pool resources
    

Even though the outcome is already known.

---

# Circuit Breaker Idea

The idea is simple:

> **If a dependency is clearly unhealthy, stop calling it for a while.**

Instead of

```text
Client

↓

Fraud Service

↓

500

↓

Client

↓

Fraud Service

↓

500

↓

Client

↓

Fraud Service
```

we get

```text
Client

↓

Circuit Breaker

↓

Blocked

↓

Immediate Failure
```

The request never reaches Fraud Service.

---

# Why the Name "Circuit Breaker"?

Think about an electrical circuit in your house.

Normal state

```text
Power

↓

Wire

↓

Bulb
```

If current becomes too high

```text
Circuit Breaker Trips
```

Power is disconnected.

The wiring is protected.

Exactly the same idea.

Instead of protecting wires,

we protect

- Services
    
- Threads
    
- CPUs
    
- Databases
    
- Networks
    

---

# The Three States

Every Circuit Breaker has exactly three states.

```text
        CLOSED

           │

Failures

           ▼

         OPEN

           │

Wait

           ▼

      HALF-OPEN
```

Let's understand each.

---

# State 1 — CLOSED

This is the normal state.

Everything works.

```text
Payment

↓

Circuit Breaker

↓

Fraud Service

↓

Response
```

All requests pass through.

---

Suppose we have

```text
100 Requests
```

Responses

```text
99 Success

1 Failure
```

Failure rate

```text
1%
```

Everything is healthy.

Remain CLOSED.

---

# State 2 — OPEN

Now Fraud Service crashes.

Requests

```text
100 Requests

↓

95 Failures
```

Failure rate

```text
95%
```

This exceeds the configured threshold.

Circuit Breaker changes state.

```text
CLOSED

↓

OPEN
```

Now

```text
Payment

↓

Circuit Breaker

↓

Rejected
```

Fraud Service isn't even called.

---

# What Does the User Receive?

Instead of waiting

```text
10 Seconds
```

they immediately receive

```text
Service Temporarily Unavailable
```

or

Fallback

This is much better than wasting time.

---

# State 3 — HALF-OPEN

Suppose

```text
Wait Duration

30 seconds
```

After 30 seconds

Circuit Breaker asks

> **"Maybe the service has recovered?"**

Instead of sending all traffic,

it sends only a few requests.

Example

```text
5 Requests
```

If those succeed

```text
HALF-OPEN

↓

CLOSED
```

Normal traffic resumes.

---

If they fail

```text
HALF-OPEN

↓

OPEN
```

Wait another 30 seconds.

---

# State Transition Diagram

```text
              +------------------+
              |                  |
              |     CLOSED       |
              |                  |
              +------------------+
                       |
             Failure Rate > Threshold
                       |
                       ▼
              +------------------+
              |                  |
              |      OPEN        |
              |                  |
              +------------------+
                       |
             Wait Duration Expires
                       |
                       ▼
              +------------------+
              |                  |
              |    HALF-OPEN     |
              |                  |
              +------------------+
                 |            |
           Success           Failure
                 |            |
                 ▼            ▼
             CLOSED        OPEN
```

---

# But How Does It Know When to Open?

Excellent question.

It doesn't open after **one failure**.

Imagine

```text
Internet

↓

Temporary packet loss
```

One request fails.

Would opening the Circuit Breaker make sense?

No.

Instead,

Circuit Breaker calculates

```text
Failure Rate
```

---

# Example

Last

```text
100 Requests
```

Results

```text
80 Success

20 Failure
```

Failure Rate

```text
20%
```

Threshold

```text
50%
```

Remain CLOSED.

---

Later

```text
100 Requests

↓

70 Failure
```

Failure Rate

```text
70%
```

Threshold

```text
50%
```

Open Circuit.

---

# Sliding Window

Now another important concept.

Does Circuit Breaker remember **every request since the application started?**

No.

That would consume too much memory and make old failures affect current decisions.

Instead, it uses a **Sliding Window**.

Think of it as looking only at the most recent requests.

Example:

```text
Last 10 Requests

S = Success
F = Failure

[S][S][F][S][F][F][S][F][F][F]
```

If 6 out of 10 failed:

```text
Failure Rate = 60%
```

If the threshold is 50%, the breaker opens.

As new requests arrive, the oldest ones "slide out" of the window.

---

# Types of Sliding Windows

Resilience4j supports two main types.

## 1. Count-Based Sliding Window

Example:

```yaml
slidingWindowType: COUNT_BASED
slidingWindowSize: 10
```

Only the **last 10 calls** are considered.

Example:

```text
Calls:

1 2 3 4 5 6 7 8 9 10
```

When call 11 arrives:

```text
2 3 4 5 6 7 8 9 10 11
```

Call 1 is forgotten.

---

## 2. Time-Based Sliding Window

Instead of counting requests,

consider time.

Example:

```yaml
slidingWindowType: TIME_BASED
slidingWindowSize: 60
```

Meaning:

```text
Last 60 seconds
```

If during the last minute:

```text
500 Requests

300 Failed
```

Failure Rate

```text
60%
```

Open Circuit.

---

# Spring Boot Implementation

## Step 1 — Dependency

Already added earlier:

```xml
<dependency>
    <groupId>io.github.resilience4j</groupId>
    <artifactId>resilience4j-spring-boot3</artifactId>
    <version>2.3.0</version>
</dependency>
```

---

## Step 2 — application.yml

```yaml
resilience4j:
  circuitbreaker:
    instances:
      fraudService:

        slidingWindowType: COUNT_BASED
        slidingWindowSize: 10

        minimumNumberOfCalls: 5

        failureRateThreshold: 50

        waitDurationInOpenState: 30s

        permittedNumberOfCallsInHalfOpenState: 3

        automaticTransitionFromOpenToHalfOpenEnabled: true
```

Let's understand every property.

---

### `slidingWindowSize`

```yaml
slidingWindowSize: 10
```

The breaker only evaluates the **last 10 calls**.

---

### `minimumNumberOfCalls`

```yaml
minimumNumberOfCalls: 5
```

If only one request fails, we don't have enough data.

The breaker waits until at least **5 requests** have been recorded before calculating the failure rate.

---

### `failureRateThreshold`

```yaml
failureRateThreshold: 50
```

If **50% or more** of the calls fail, open the circuit.

---

### `waitDurationInOpenState`

```yaml
30 seconds
```

After opening, wait 30 seconds before trying again.

---

### `permittedNumberOfCallsInHalfOpenState`

```yaml
3
```

Only **3 test requests** are allowed while in HALF_OPEN.

If they succeed, close the circuit.

If they fail, open it again.

---

## Step 3 — Service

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
    public String validateFraud() {

        return restClient.get()
                .uri("/fraud/validate")
                .retrieve()
                .body(String.class);
    }

    public String fallback(Exception ex) {

        return "Fraud Service is currently unavailable.";
    }
}
```

That's all you need to activate the Circuit Breaker.

---

# Internal Flow

```text
Controller
     │
     ▼
CircuitBreaker Proxy
     │
     ▼
PaymentService
     │
     ▼
RestClient
     │
     ▼
Fraud Service
```

When an exception occurs:

```text
Exception

↓

Record Failure

↓

Update Metrics

↓

Failure Rate >= Threshold?

      │
 Yes  │  No
      ▼
Open Circuit
```

---

# Enterprise Banking Example

Imagine the fraud engine is unavailable.

Should every money transfer fail?

Not necessarily.

A bank may implement rules like:

- Transfers below ₹1,000 → allow with fallback checks.
    
- Transfers above ₹1,00,000 → reject until fraud service recovers.
    
- Log every degraded decision for audit.
    

The Circuit Breaker doesn't decide business policy—it simply prevents repeatedly calling an unhealthy dependency. Your business logic determines what to do next.

---

# Common Mistakes

### ❌ Opening the circuit after one failure

Temporary network glitches happen.

One failure is not enough evidence.

---

### ❌ Very large sliding windows

Example:

```yaml
slidingWindowSize: 10000
```

The breaker reacts too slowly because it's influenced by many old requests.

---

### ❌ Very small sliding windows

Example:

```yaml
slidingWindowSize: 2
```

One failure gives a 50% failure rate.

The breaker becomes unstable and may open unnecessarily.

---

### ❌ No fallback

Opening the circuit without a fallback often results in poor user experience for optional operations.

---

# Interview Questions

### Why do we need a Circuit Breaker if we already have Retry?

Retry helps recover from **temporary failures**.

Circuit Breaker prevents wasting resources on **persistent failures** by stopping calls to an unhealthy dependency.

---

### Why is HALF_OPEN necessary?

Without HALF_OPEN, the breaker would never know whether the dependency had recovered. HALF_OPEN safely tests recovery using a limited number of requests.

---

### Why doesn't the Circuit Breaker open after one failure?

Because a single failure may be a transient issue. The breaker waits until it has enough data to determine whether failures are persistent.

---

# Complete Resilience Pipeline

In a production-grade Spring Boot microservice, a typical call flow looks like:

```text
Incoming Request
      │
      ▼
HTTP Client Timeout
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

Notice that **Circuit Breaker is not the first defense**. It works together with the earlier resilience patterns to create a layered protection strategy.

---

## Next Chapter — Bulkhead Pattern

This is another pattern that is often misunderstood.

We'll answer questions such as:

- Why can one slow dependency consume **all your threads**?
    
- How does the Bulkhead pattern isolate failures?
    
- What's the difference between **Semaphore Bulkhead** and **Thread Pool Bulkhead**?
    
- How do you implement both in Spring Boot with Resilience4j?
    
- When should you choose one over the other?
    

Bulkheads are especially important in banking systems, where you don't want a slow reporting service to block payment processing.