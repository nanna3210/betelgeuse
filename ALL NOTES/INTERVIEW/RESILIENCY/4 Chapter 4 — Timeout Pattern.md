---
notion_page_id: 3f5db6aa-17a8-81ff-86c4-fdbc3f9339f9
---
# Chapter 4 — Timeout Pattern

## _The First Line of Defense in Every Microservice_

> **Golden Rule:**  
> **Never wait forever for another service.**

If you remember only one resilience rule, remember this one.

---

# Why Timeout Exists

Let's revisit our banking application.

```text
                   Customer
                      │
                      ▼
                API Gateway
                      │
                      ▼
              Payment Service
                      │
         ┌────────────┴────────────┐
         ▼                         ▼
  Account Service           Fraud Service
```

A customer transfers **₹50,000**.

Payment Service calls Fraud Service.

Normally:

```text
Payment

↓

Fraud

↓

150 ms

↓

Response
```

Everything is good.

---

## One Day...

Fraud Service doesn't crash.

It simply **never responds**.

```text
Payment

↓

Fraud

↓

Waiting...

Waiting...

Waiting...

Waiting...

Waiting...
```

Question:

**How long should Payment Service wait?**

One minute?

Ten minutes?

One hour?

Forever?

Obviously not.

This is exactly why **timeouts** exist.

---

# What is a Timeout?

A timeout is a **maximum waiting period**.

If the response doesn't arrive within that time, we stop waiting and treat the operation as failed.

Think of it as a stopwatch.

```text
Call Fraud Service

↓

Start Timer

↓

Response arrives before timer?

        │
   Yes  │  No
        ▼
 Continue   Timeout Exception
```

The service may still complete later, but **our caller has already moved on**.

---

# Real Life Analogy

Imagine you call a friend.

```text
☎ Ring...

Ring...

Ring...

Ring...
```

At some point you hang up.

You don't keep the phone ringing for three hours.

A timeout is simply **hanging up after waiting long enough**.

---

# Without Timeout

Suppose:

```text
Thread Pool = 200 Threads
```

Each request does this:

```java
paymentClient.checkFraud();
```

Fraud Service hangs forever.

Thread 1

```text
Waiting...
```

Thread 2

```text
Waiting...
```

Thread 3

```text
Waiting...
```

Eventually:

```text
Thread 200

Waiting...
```

Now:

```text
201st Request

↓

No Thread Available
```

The service becomes unavailable—not because it crashed, but because **every thread is occupied waiting**.

---

# With Timeout

Now configure:

```text
Timeout = 2 seconds
```

Timeline:

```text
0 ms

↓

Call Fraud Service

↓

500 ms

↓

1000 ms

↓

1500 ms

↓

2000 ms

↓

TIMEOUT
```

The waiting thread is released after two seconds.

The application can process other requests instead of blocking indefinitely.

---

# Important Concept

A timeout **does not cancel the work on the remote service**.

Imagine:

```text
Payment Service

↓

Calls Fraud Service

↓

Timeout after 2 seconds
```

Fraud Service might still finish after five seconds.

```text
Fraud Service

↓

Working...

↓

Working...

↓

Finished
```

Payment Service has already stopped waiting.

This distinction is important because it affects idempotency and retries.

---

# Different Types of Timeouts

Many developers think there's only one timeout.

In reality, there are several.

---

# 1. Connection Timeout

Question:

> **How long should we wait to establish the connection?**

Example:

```text
Payment

↓

Open TCP Connection

↓

Fraud
```

Normally:

```text
40 ms
```

If the network is broken:

```text
Waiting...

Waiting...

Waiting...
```

Connection timeout ends this wait.

Example configuration:

```text
Connection Timeout

2 seconds
```

---

# 2. Read Timeout

Connection is established.

Request reaches Fraud Service.

Now we wait for the response.

```text
Request Sent

↓

Waiting for Response
```

If Fraud Service never replies:

```text
Read Timeout
```

This is different from connection timeout because the connection itself already exists.

---

# 3. Write Timeout

Less common, but important for large uploads.

Suppose you're uploading:

```text
2 GB PDF
```

Network becomes slow.

Uploading takes forever.

A write timeout prevents the client from waiting indefinitely while sending data.

---

# 4. Overall Request Timeout

Some clients support:

```text
Entire request

↓

Must finish within

5 seconds
```

Regardless of where the delay occurs.

---

# Timeline Example

Imagine:

```text
Client

↓

DNS Lookup

↓

TCP Connection

↓

TLS Handshake

↓

Send Request

↓

Server Processing

↓

Receive Response
```

Each stage can have its own timeout.

```text
DNS

500 ms

TCP

1 sec

TLS

1 sec

Read

3 sec

Overall

5 sec
```

Enterprise systems often configure these independently.

---

# Why Not Use a Huge Timeout?

Suppose someone configures:

```properties
Timeout = 5 minutes
```

What happens?

Five minutes means:

- Thread occupied
    
- Memory occupied
    
- Request context alive
    
- Possible DB connection held
    
- User already frustrated
    
- Load balancer may have timed out anyway
    

A long timeout often behaves almost as badly as **no timeout**.

---

# Why Not Use a Tiny Timeout?

Now suppose:

```properties
Timeout = 10 ms
```

Network latency:

```text
15 ms
```

Every request fails.

Even though the service is healthy.

Too-small timeouts create **false failures**.

---

# Choosing the Right Timeout

This is where senior engineers differ from beginners.

The timeout should be based on:

- Business criticality
    
- Expected latency
    
- Historical metrics
    
- Service Level Objectives (SLOs)
    
- Network characteristics
    

Example:

|Service|Expected Response|Suggested Timeout|
|---|---|---|
|Redis Cache|5–20 ms|50–100 ms|
|Customer Service|50–150 ms|500 ms|
|Fraud Service|100–500 ms|1–2 sec|
|Report Generation|5–20 sec|30 sec|
|External Payment Gateway|Variable|5–10 sec|

Notice that **timeouts are business decisions**, not arbitrary numbers.

---

# Banking Example

Imagine transferring money.

Payment flow:

```text
Customer

↓

Payment Service

↓

Account Service

↓

Fraud Service

↓

Notification Service
```

Let's classify the dependencies.

### Account Service

Critical.

Cannot continue without it.

Timeout:

```text
500 ms
```

If it times out:

```text
Fail Payment
```

---

### Notification Service

Non-critical.

Timeout:

```text
1 second
```

If it times out:

```text
Continue Payment

Queue Notification Later
```

Different services deserve different timeout strategies.

---

# How Spring Boot Uses Timeouts

Spring Boot itself doesn't magically provide timeouts.

The HTTP client does.

Examples include:

- **RestClient**
    
- **WebClient**
    
- **Feign Client**
    
- Java's built-in HTTP client
    
- Apache HttpClient
    
- OkHttp
    

We'll configure each one later in this chapter.

---

# Timeout + Retry

Suppose:

```text
Timeout = 2 sec
```

Request:

```text
Attempt 1

↓

2 sec

↓

Timeout
```

Retry:

```text
Attempt 2

↓

300 ms

↓

Success
```

Perfect.

But notice something.

Without a timeout:

```text
Attempt 1

↓

Wait Forever
```

Retry never happens.

This is why **timeouts usually come before retries**.

---

# Timeout + Circuit Breaker

Suppose:

```text
Timeout

↓

Retry

↓

Still failing

↓

Circuit Breaker Opens
```

The timeout detects slow requests.

The circuit breaker detects repeated failures.

Together they prevent cascading failures.

---

# Common Mistakes

## Mistake 1

No timeout.

```java
client.call();
```

Can wait indefinitely depending on the client configuration.

---

## Mistake 2

Same timeout for every service.

```text
Everything = 30 seconds
```

Redis and report generation should not have identical timeout values.

---

## Mistake 3

Timeout shorter than normal latency.

Expected latency:

```text
300 ms
```

Configured timeout:

```text
100 ms
```

Every request fails even though the dependency is healthy.

---

## Mistake 4

Ignoring timeout exceptions.

Treating a timeout the same as a validation error leads to poor retry and recovery decisions.

---

# Interview Questions

### Why is timeout considered the first resilience pattern?

Because it prevents threads and other resources from being blocked indefinitely, limiting the spread of failures.

---

### Is timeout enough?

No.

It only limits waiting time. It doesn't recover from temporary failures or stop repeated calls to an unhealthy service.

---

### Does a timeout stop the remote service?

Usually no.

It stops **our application from waiting**. The remote service may continue processing unless there's an application-level cancellation mechanism.

---

### Can every service have the same timeout?

No.

Timeouts should reflect the expected response time and business importance of each dependency.

---

# Visual Summary

```text
                Call Service
                     │
                     ▼
              Start Timer
                     │
                     ▼
        Response before timeout?
              │             │
            Yes             No
              │             │
              ▼             ▼
        Continue      Throw Timeout
                            │
                            ▼
                    Retry? (if transient)
                            │
                            ▼
                  Circuit Breaker?
```

---

# Key Takeaways

- A timeout defines **how long you're willing to wait**, not how long the remote service will run.
    
- Timeouts are the **first barrier** against cascading failures.
    
- Different timeout types (connection, read, write, overall) protect different stages of communication.
    
- Timeouts must be chosen based on **real latency measurements** and business needs.
    
- Timeouts work best when combined with **retry** and **circuit breaker** patterns.
    

---

# Next Chapter — Retry Pattern

Now comes the natural question:

> If a request timed out after 2 seconds, **should we try again?**

Sometimes the answer is **yes** (temporary network glitch).

Sometimes the answer is **absolutely not** (invalid account number).

We'll explore:

- When retries improve reliability.
    
- When retries make outages worse.
    
- Safe vs. unsafe retries.
    
- Idempotency and why it's essential for retries.
    
- Spring Boot implementation with **Resilience4j Retry**.
    
- Real banking scenarios, including payment processing and external APIs.
**In Spring Boot, the Timeout Pattern is typically implemented using** `@Transactional(timeout)`**, Resilience4j’s** `TimeLimiter`**, or HTTP client settings (RestTemplate/WebClient). The most robust and production‑ready approach is Resilience4j, which lets you wrap async calls with a timeout and fallback logic.**

## 🔑 Common Timeout Implementations in Spring Boot

### 1. **Transactional Timeout**

- Use `@Transactional(timeout = X)` to limit database query execution time.
    
- Example:
    
    java
    
    ```java
    @Transactional(timeout = 2)
    public List<Employee> findEmployees() {
        return employeeRepository.findAll();
    }
    ```
    
- If the query exceeds 2 seconds, Spring throws a `TransactionTimedOutException`.
    
- **Best for:** Long‑running DB queries.
    
- **Limitations:** Only applies to DB transactions, not external API calls.
    

### 2. **Resilience4j TimeLimiter**

- Add dependency:
    
    xml
    
    ```java
    <dependency>
        <groupId>io.github.resilience4j</groupId>
        <artifactId>resilience4j-spring-boot3</artifactId>
        <version>2.2.0</version>
    </dependency>
    ```
    
- Example with fallback:
    
    java
    
    ```java
    @TimeLimiter(name = "employeeService", fallbackMethod = "fallbackEmployee")
    public CompletableFuture<Employee> getEmployee() {
        return CompletableFuture.supplyAsync(() -> {
            try { Thread.sleep(3000); } catch (InterruptedException e) {}
            return new Employee(1, "Nav", "HR");
        });
    }
    
    public CompletableFuture<Employee> fallbackEmployee(Throwable t) {
        return CompletableFuture.completedFuture(new Employee(0, "Timeout", "Fallback"));
    }
    ```
    
- Configure in `application.yml`:
    
    yaml
    
    ```java
    resilience4j:
      timelimiter:
        instances:
          employeeService:
            timeout-duration: 2s
    ```
    
- **Best for:** External API calls, async tasks, microservices.
    
- **Advantage:** Provides fallback logic and integrates with Circuit Breaker.
    

### 3. **HTTP Client Timeout**

- **RestTemplate:**
    
    java
    
    ```java
    SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
    factory.setConnectTimeout(2000);
    factory.setReadTimeout(2000);
    RestTemplate restTemplate = new RestTemplate(factory);
    ```
    
- **WebClient (Reactive):**
    
    java
    
    ```java
    WebClient client = WebClient.builder()
        .baseUrl("http://example.com")
        .clientConnector(new ReactorClientHttpConnector(
            HttpClient.create().responseTimeout(Duration.ofSeconds(2))
        ))
        .build();
    ```
    
- **Best for:** External service calls.
    
- **Advantage:** Fine‑grained control over connect vs read timeout.
    

## ⚖️ Comparison Table

|**Approach**|**Scope**|**Best Use Case**|**Fallback Support**|
|---|---|---|---|
|**Transactional Timeout**|DB layer only|Long queries|❌ No|
|**Resilience4j TimeLimiter**|Async tasks, APIs|Microservices, external calls|✅ Yes|
|**HTTP Client Timeout**|Network calls|RestTemplate/WebClient|❌ No|

## 🚨 Risks & Best Practices

- **Too short timeouts** → frequent failures, degraded UX.
    
- **Too long timeouts** → thread starvation, poor scalability.
    
- Always combine **timeouts + fallback logic** for resilience.
    
- For production microservices, **Resilience4j TimeLimiter** is the recommended pattern.
    

Would you like me to show a **step‑by‑step Spring Boot project setup** with Resilience4j TimeLimiter, including `pom.xml`, `application.yml`, and controller code, so you can run it locally?