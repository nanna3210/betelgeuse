---
notion_page_id: 3f5db6aa-17a8-8196-b32a-c1bfa9e25f1e
---
# Chapter 2 — Types of Failures in Distributed Systems

> **Objective:** Understand every kind of failure that can occur in a Spring Boot microservice application and why different resilience patterns exist to handle them.

---

# A Question First

Suppose you have this banking system.

```text
                    Customer
                       │
                       ▼
                 API Gateway
                       │
                       ▼
               Payment Service
              /      |       \
             ▼       ▼        ▼
      Account     Fraud    Notification
       Service    Service      Service
            \        |          /
             \       ▼         /
              ───► PostgreSQL ◄───
                      │
                      ▼
                    Redis
                      │
                      ▼
                    Kafka
```

A customer clicks **Transfer Money**.

Will this request always succeed?

**No.**

Even if your code is perfect, **dozens of things outside your code can fail.**

This is the first lesson of distributed systems:

> **Most production failures are not caused by business logic bugs. They are caused by dependencies.**

---

# The Dependency Chain

Let's examine a single API call.

```java
paymentClient.transferMoney(request);
```

Looks simple.

Internally, this becomes something like:

```text
Your Code
     │
     ▼
Spring Proxy
     │
     ▼
HTTP Client
     │
     ▼
DNS
     │
     ▼
TCP
     │
     ▼
TLS
     │
     ▼
Load Balancer
     │
     ▼
Kubernetes Service
     │
     ▼
Target Pod
     │
     ▼
Spring Boot
     │
     ▼
Database
```

There are **many moving parts**, and **each one can fail independently**.

---

# Failure Categories

In enterprise systems, failures are usually grouped into seven categories.

|Type|Example|
|---|---|
|Network Failure|Cannot reach another service|
|Latency Failure|Service is too slow|
|Resource Failure|Threads, memory, DB pool exhausted|
|Infrastructure Failure|Pod/server crashes|
|Dependency Failure|Database, Kafka, Redis unavailable|
|Data Failure|Corrupt or invalid data|
|Human Failure|Wrong deployment or configuration|

We'll study each one.

---

# 1. Network Failure

The most common failure.

Suppose Payment Service calls Customer Service.

```text
Payment Service
        │
        │ HTTP
        ▼
Customer Service
```

Normally:

```text
Request ─────────►

Response ◄────────
```

Now imagine a network cable breaks.

```text
Request ─────X
```

No response ever arrives.

Your application may throw:

```text
Connection Refused

Connection Timeout

No Route To Host

SocketException

UnknownHostException
```

Notice something important.

**Customer Service may actually be healthy.**

The network itself failed.

---

## Real Banking Example

A payment is initiated.

```text
Payment Service
      │
      ▼
Account Service
```

The money has already been debited.

Now Payment Service calls Notification Service.

```text
Payment

↓

Notification
```

Network fails.

Should the payment roll back?

Usually **No.**

The notification can be retried later.

This is why not all failures should be treated equally.

---

# 2. Latency Failure (Slow Service)

Sometimes nothing crashes.

Everything is running.

But it's **too slow**.

Example:

Normally:

```text
Payment Service

↓

Fraud Service

150 ms
```

Today:

```text
Payment Service

↓

Fraud Service

18 seconds
```

Still alive.

Still responding.

But far too slowly.

---

Why?

Maybe:

- Database is overloaded
    
- Garbage Collection is running
    
- CPU usage is 100%
    
- Network congestion
    
- Lock contention
    
- Another downstream dependency is slow
    

This is often **more dangerous than a crash** because callers keep waiting.

---

## Real Production Incident

Imagine:

Each request waits **30 seconds**.

Thread pool:

```text
200 Threads
```

Every incoming request occupies one thread.

```text
Thread 1 → waiting

Thread 2 → waiting

Thread 3 → waiting

...

Thread 200 → waiting
```

Now all threads are busy.

New requests cannot be processed.

Soon the API Gateway times out.

Users think:

> "The banking application is down."

Even though Fraud Service is technically still running.

---

# 3. Resource Failure

Sometimes your application is healthy.

The infrastructure is healthy.

But resources run out.

Examples:

## Thread Pool Exhaustion

```text
Tomcat Threads

200 available

↓

200 busy

↓

201st request

↓

Rejected
```

---

## Database Connection Pool Exhaustion

Suppose:

```text
HikariCP

Maximum Connections = 20
```

Twenty requests hold connections.

The 21st request waits.

Eventually:

```text
Connection Timeout
```

---

## Memory Exhaustion

Large file upload.

```text
500 MB

↓

Loaded into RAM

↓

OutOfMemoryError
```

Application crashes.

---

## CPU Exhaustion

Endless loop.

Expensive encryption.

Huge report generation.

CPU:

```text
100%
```

Everything becomes slow.

---

# 4. Infrastructure Failure

Your code is correct.

But the machine disappears.

Example:

```text
Kubernetes Pod

↓

Crash
```

or

```text
EC2 Instance

↓

Shutdown
```

or

```text
VM

↓

Power Failure
```

Requests suddenly fail.

---

Fortunately Kubernetes can create another pod.

But for a short period:

```text
Pod A

↓

Dead

↓

Pod B

↓

Starting...
```

During startup, requests may fail unless the system is designed to tolerate it.

---

# 5. Dependency Failure

Your service depends on many other services.

```text
Payment Service

↓

Customer Service

↓

Redis

↓

Kafka

↓

Database
```

If **any one** of these becomes unavailable, the entire request path can fail.

Examples:

### Database

```text
Database Down
```

Every query fails.

---

### Redis

```text
Cache unavailable
```

Should the request fail?

Usually no.

Read from the database instead.

---

### Kafka

Kafka unavailable.

Can you store the event temporarily?

Yes.

Retry later.

---

# 6. Data Failure

Everything works.

Network is fine.

Infrastructure is healthy.

But the data is wrong.

Example:

Customer sends:

```json
{
    "amount": -5000
}
```

Or

```json
{
   "currency":"ABCXYZ"
}
```

Or

```json
{
   "date":"35-18-2026"
}
```

This is **not** a system failure.

It is a business validation failure.

Retrying will not help.

Circuit breakers will not help.

The request should simply be rejected.

---

# 7. Human Failure

One of the biggest causes of outages.

Examples:

Wrong environment variable.

```text
DB_URL=production

instead of

DB_URL=test
```

---

Wrong deployment.

```text
Buggy version

↓

Production
```

---

Accidentally deleting data.

```sql
DELETE FROM CUSTOMER;
```

without a WHERE clause.

---

Expired certificate.

```text
HTTPS Certificate

Expired
```

Every HTTPS request starts failing.

---

# Transient vs Permanent Failures

This distinction is extremely important because it determines whether retrying makes sense.

## Transient Failure

A temporary issue.

Examples:

- Temporary network glitch
    
- Short CPU spike
    
- Brief database overload
    
- Pod restarting
    
- Kafka leader election
    

If you wait a little, the request may succeed.

Example:

```text
Attempt 1

↓

Timeout

↓

Wait 500 ms

↓

Attempt 2

↓

Success
```

Retry is appropriate here.

---

## Permanent Failure

The request will never succeed until something changes.

Examples:

```text
404

Customer does not exist
```

or

```text
Invalid Password
```

or

```text
Validation Failed
```

Retrying only wastes resources.

---

# Which Pattern Solves Which Problem?

|Failure|Solution|
|---|---|
|Slow service|Timeout|
|Temporary network issue|Retry|
|Repeated failures|Circuit Breaker|
|Thread exhaustion|Bulkhead|
|Too many requests|Rate Limiter|
|Optional dependency unavailable|Fallback|
|Invalid input|Validation (not a resilience pattern)|
|Infrastructure crash|Kubernetes, multiple replicas, health checks|

Notice that **no single resilience pattern solves every problem**. Choosing the right pattern depends on the nature of the failure.

---

# A Production Scenario

Imagine this sequence:

```text
Customer
    │
    ▼
Payment Service
    │
    ▼
Fraud Service
```

The Fraud Service database becomes slow.

What happens?

1. Fraud Service starts responding in 20 seconds.
    
2. Payment Service waits.
    
3. Threads accumulate.
    
4. Database connections remain occupied.
    
5. CPU usage rises.
    
6. API Gateway starts timing out.
    
7. Users retry manually.
    
8. Traffic increases further.
    
9. Fraud Service becomes even slower.
    
10. The outage spreads to other services.
    

This is how many major outages begin—not with a dramatic crash, but with a small slowdown that snowballs into a cascading failure.

---

# Key Takeaways

- A distributed system can fail in many ways beyond application bugs.
    
- Dependencies (network, databases, caches, message brokers, infrastructure) are common sources of failure.
    
- Slow responses can be more damaging than immediate failures because they consume scarce resources.
    
- Distinguish **transient** failures (often worth retrying) from **permanent** failures (should fail immediately).
    
- Different resilience patterns address different failure modes; they are designed to complement each other.
    

---

# Next Chapter — Cascading Failures

Now that you know the types of failures, we'll answer a critical question:

> **How can the failure of one small service bring down an entire banking platform?**

We'll explore cascading failures with thread pools, database connection pools, queues, and request propagation, and then see why **timeouts are usually the first line of defense** in resilient microservice systems.