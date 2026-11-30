---
notion_page_id: 3f5db6aa-17a8-81e1-9d62-ef5a3241ba84
---
# Chapter 3 — Cascading Failures

## _How One Small Failure Can Bring Down an Entire Banking System_

This is one of the **most important chapters** in resilience engineering.

If you understand cascading failures deeply, then **Timeout, Retry, Circuit Breaker, Bulkhead, Rate Limiter, and Fail Fast** will all make perfect sense.

---

# A Real Incident

Imagine it is **9:30 AM**.

Salary has just been credited.

Millions of customers open the banking app.

Everything is healthy.

```text
                     API Gateway
                          │
        ┌─────────────────┼─────────────────┐
        ▼                 ▼                 ▼
 Payment Service    Account Service   Customer Service
        │
        ▼
 Fraud Service
        │
        ▼
 PostgreSQL
```

All services are running.

CPU usage:

```
35%
```

Memory:

```
40%
```

Response Time:

```
150 ms
```

Everything looks perfect.

---

## Then Something Happens...

The PostgreSQL server used by **Fraud Service** becomes slow.

Not down.

Just slow.

Instead of:

```
Database Query

120 ms
```

It now takes

```
12 seconds
```

Notice something:

The database is still responding.

So Fraud Service keeps waiting.

---

# Step 1 — Fraud Service Gets Stuck

Normally:

```text
Fraud Service

Request

↓

Query Database

↓

120 ms

↓

Return Result
```

Today:

```text
Fraud Service

↓

Database Query

↓

12 Seconds

↓

Return Result
```

Each request now occupies a worker thread for **12 seconds**.

---

# Step 2 — Thread Pool Starts Filling

Suppose Fraud Service has

```
Tomcat Thread Pool

200 Threads
```

Normally

```text
Request

↓

Thread 1

↓

Complete

↓

Thread returned
```

Everything is reused quickly.

Now

```text
Request

↓

Thread 1

↓

Waiting...

Waiting...

Waiting...

12 Seconds
```

One request keeps one thread busy for 12 seconds.

---

# Step 3 — New Requests Keep Coming

Suppose

```
500 Requests / Second
```

Fraud Service can only process

```
20 Requests / Second
```

Now

```text
Incoming Requests

↓

Queue

↓

Threads

↓

Database
```

Queue grows.

Threads remain occupied.

Eventually

```text
Thread 1 Busy

Thread 2 Busy

...

Thread 200 Busy
```

All threads are busy.

---

# Step 4 — New Requests Cannot Get a Thread

Customer requests continue arriving.

```text
Request

↓

Need Thread

↓

No Thread Available
```

Now requests either:

- Wait in the queue
    
- Get rejected
    
- Time out
    

The service is effectively unavailable.

---

# Step 5 — Payment Service Starts Waiting

Remember:

```text
Payment Service

↓

Fraud Service
```

Payment Service called Fraud Service.

Normally

```text
HTTP Call

↓

150 ms

↓

Continue
```

Now

```text
HTTP Call

↓

Waiting...

Waiting...

Waiting...

Waiting...
```

Payment Service is now blocked.

---

# Step 6 — Payment Service Threads Fill Up

Payment Service also has

```
200 Threads
```

Each thread now waits for Fraud Service.

```text
Payment Thread

↓

HTTP Call

↓

Wait

↓

Wait

↓

Wait
```

Eventually

```
200 Waiting Threads
```

Now Payment Service also stops responding.

Notice something interesting:

**Payment Service itself has no problem.**

Its dependency is slow.

---

# Step 7 — API Gateway Starts Waiting

Now

```text
Client

↓

Gateway

↓

Payment

↓

Fraud

↓

Database
```

Gateway also waits.

Eventually Gateway times out.

Users receive

```
504 Gateway Timeout
```

---

# Step 8 — Customers Retry

Imagine you're transferring ₹5,000.

The screen spins.

No response.

What do you do?

You click again.

And again.

And again.

Thousands of users behave the same way.

Traffic changes from

```
500 Requests/Second
```

to

```
3000 Requests/Second
```

Exactly when the system is least capable of handling more work.

This is called a **retry storm**.

---

# Step 9 — More Traffic Makes Things Worse

Now

```text
More Requests

↓

More Waiting Threads

↓

More Database Connections

↓

Higher CPU

↓

Longer Queries

↓

Even Slower
```

Positive feedback loop.

Everything gets worse.

---

# Step 10 — Complete System Failure

Now

```text
Customer

↓

Gateway

↓

Payment

↓

Fraud

↓

Database
```

Every component is waiting for the next one.

Nobody is doing useful work.

Eventually

```
System Outage
```

---

# This Is a Cascading Failure

One slow database query caused:

```
Slow Database

↓

Fraud Service Slow

↓

Payment Service Slow

↓

Gateway Slow

↓

Customer Retry

↓

More Traffic

↓

Complete Outage
```

One tiny problem spread throughout the system.

---

# Why Doesn't This Happen in a Monolith?

Suppose everything runs inside one JVM.

```java
paymentService.transfer();

fraudService.validate();

accountRepository.save();
```

Method calls are local.

No network.

No DNS.

No HTTP.

No serialization.

No load balancer.

Much fewer failure points.

Microservices add flexibility, but they also introduce failure propagation.

---

# The Hidden Enemy: Waiting

Here's the key insight.

**The real enemy isn't failure—it's waiting.**

Consider this thread:

```text
Thread

↓

Call Fraud Service

↓

Wait...

Wait...

Wait...
```

While waiting, the thread:

- Uses memory
    
- Holds a stack
    
- Holds request context
    
- May keep a database connection
    
- May hold locks
    
- Cannot process another request
    

Waiting consumes resources.

---

# A Restaurant Analogy

Imagine a restaurant with **10 waiters**.

Normally:

```text
Customer

↓

Waiter

↓

Kitchen

↓

Food

↓

Next Customer
```

Each waiter serves many customers.

Now imagine the kitchen takes **45 minutes** for every order.

All 10 waiters stand beside their assigned tables waiting.

New customers arrive.

No waiter is free.

The restaurant looks "full," even though the dining room is not busy with eating—it's busy with waiting.

Your microservice thread pool behaves the same way.

---

# Database Connection Pool Cascade

The same problem affects the database.

Suppose:

```
Maximum Connections = 20
```

Request 1

```
Get Connection

↓

Wait for Fraud Service
```

Connection isn't returned.

Request 2

```
Get Connection

↓

Wait
```

Eventually

```
20 Connections Busy
```

Now

Request 21

```
No Connection Available

↓

Timeout
```

Even requests unrelated to the original slowdown may fail because the connection pool is exhausted.

---

# Kafka Consumers Can Cascade Too

Imagine a consumer processes messages like this:

```text
Kafka

↓

Consumer

↓

Payment Processing

↓

Fraud Service
```

Fraud Service slows.

Consumer processes fewer messages.

Kafka lag increases.

```
Lag

10

↓

100

↓

1,000

↓

50,000
```

Hours later, even after Fraud Service recovers, the consumer still needs to catch up.

---

# Kubernetes Doesn't Automatically Save You

People often think:

> "We're running on Kubernetes, so we're resilient."

Not necessarily.

Suppose:

```
Pod A

200 Busy Threads
```

Kubernetes creates:

```
Pod B
```

But traffic is still high.

Soon:

```
Pod B

200 Busy Threads
```

Now both pods are overwhelmed.

Adding replicas helps only if the bottleneck isn't elsewhere (like a single overloaded database).

---

# How Do We Stop Cascading Failures?

We intentionally **break the chain**.

Instead of allowing requests to wait indefinitely, we introduce control mechanisms.

```text
Payment Service
       │
       ▼
   Timeout (Stop waiting after a limit)
       │
       ▼
 Retry (Only for temporary failures)
       │
       ▼
Circuit Breaker (Stop calling an unhealthy service)
       │
       ▼
Bulkhead (Prevent one dependency from consuming all resources)
       │
       ▼
Fallback (Return a safe alternative when appropriate)
```

Each pattern protects the system at a different stage.

---

# Where Does Each Pattern Help?

|Stage|Problem|Pattern|
|---|---|---|
|Service is slow|Threads wait too long|Timeout|
|Temporary glitch|One retry may succeed|Retry|
|Service keeps failing|Stop sending requests|Circuit Breaker|
|One dependency consumes all threads|Isolate resources|Bulkhead|
|Traffic exceeds capacity|Reject excess requests|Rate Limiter|
|Non-critical dependency fails|Continue with reduced functionality|Fallback|

Notice that these patterns are **layered defenses** rather than alternatives.

---

# Key Takeaways

1. **Slow services are often more dangerous than crashed services.**
    
2. Waiting threads are wasted resources.
    
3. Resource exhaustion (threads, connections, memory) causes failures to spread.
    
4. User retries can unintentionally amplify an outage.
    
5. Resilience patterns exist to **contain failures before they propagate**.
    

---

# What's Next?

The first and simplest resilience pattern is also one of the most important:

# **Chapter 4 — Timeout Pattern**

We'll answer questions like:

- What exactly is a timeout?
    
- Why is it the first line of defense?
    
- How do HTTP clients, databases, and Kafka use timeouts?
    
- How should timeouts be chosen?
    
- Why can a timeout that's too long be as harmful as having no timeout?
    
- How do we configure timeouts in Spring Boot using `RestClient`, `WebClient`, `Feign`, and **Resilience4j**?
    

This chapter will include internal flow diagrams, production-grade Spring Boot code, and common interview scenarios.