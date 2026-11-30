---
notion_page_id: 3f5db6aa-17a8-81a6-90a6-f24898b176c1
---
## ⚔️ **Bucket4j vs Resilience4j RateLimiter**

You’re comparing two tools that _sound similar_ but solve **slightly different problems**. If you treat them as interchangeable, you’ll design the wrong system.

---

## 🧩 Core Idea

- **Bucket4j** → **precise, token-based rate limiting (best for APIs)**
    
- **Resilience4j** → **resilience patterns (rate limit is just one feature)**
    

---

## ⚙️ Architecture Difference

### Bucket4j (Token Bucket Model)

```mermaid
flowchart LR
    A[Request] --> B{Token Available?}
    B -->|Yes| C[Allow]
    B -->|No| D[Reject 429]
    E[Redis / Memory] --> B
```

👉 Strict control over **how many requests per time window**

---

### Resilience4j RateLimiter (Permission Model)

```mermaid
flowchart LR
    A[Request] --> B{Permission Available?}
    B -->|Yes| C[Execute Call]
    B -->|No| D[Wait / Fail]
```

👉 Focus is **protecting downstream services**

---

## 🔥 Feature Comparison

|Feature|Bucket4j|Resilience4j RateLimiter|
|---|---|---|
|Core purpose|Rate limiting|Fault tolerance|
|Algorithm|Token Bucket|Fixed window / semaphore-like|
|Precision|✅ Very high|⚠️ Moderate|
|Distributed support|✅ Redis, Hazelcast|❌ Not native|
|Best for|API Gateway, user limits|Service-to-service calls|
|Latency control|❌|✅ (wait / timeout)|
|Ecosystem|Focused|Includes CircuitBreaker, Retry, Bulkhead|

---

## 💻 Code Style Difference

### Bucket4j (Hard limit)

```java
if (bucket.tryConsume(1)) {
    process();
} else {
    throw new TooManyRequests();
}
```

👉 Immediate decision (no waiting)

---

### Resilience4j (Flexible control)

```java
RateLimiter limiter = RateLimiter.ofDefaults("service");

Supplier<String> restrictedCall =
    RateLimiter.decorateSupplier(limiter, this::callService);

Try.ofSupplier(restrictedCall)
   .recover(throwable -> "fallback");
```

👉 Can:

- wait
    
- retry
    
- fallback
    

---

## 🧠 Real Use Case Mapping

### ✅ Use Bucket4j when:

- API rate limiting (login, payment, OTP)
    
- User/IP based throttling
    
- Need **distributed consistency (Redis)**
    

👉 Example:

```
User → API → Bucket4j → Allow/Reject
```

---

### ✅ Use Resilience4j when:

- Calling external services
    
- Protecting microservices
    
- Need retry, circuit breaker, timeout
    

👉 Example:

```
Service A → (Resilience4j) → Service B
```

---

## 💥 Critical Difference (Interview Gold)

> Bucket4j = **Traffic Control (who can enter)**  
> Resilience4j = **System Protection (how system behaves under stress)**

---

## 🚀 When to Use Both (Real Production)

In a **payment system** (your domain):

```mermaid
flowchart LR
    A[Client] --> B[Bucket4j API Limit]
    B --> C[Service Logic]
    C --> D[Resilience4j]
    D --> E[Payment Gateway]
```

- **Bucket4j** → limits user requests
    
- **Resilience4j** → protects downstream services
    

👉 This combo is **industry standard**

---

## ⚠️ Common Mistake

❌ Using Resilience4j for public API rate limiting  
→ No distributed consistency → easy to bypass

❌ Using Bucket4j for service-to-service resilience  
→ No retries / fallback → system breaks

---

## 🎯 Interview-Ready Answer

> “Bucket4j is a high-precision rate limiting library using the token bucket algorithm and is ideal for API-level throttling, especially in distributed systems with Redis. Resilience4j, on the other hand, is a fault-tolerance library that includes rate limiting as one of its features and is better suited for controlling and protecting service-to-service communication with support for retries, circuit breakers, and fallbacks.”

---

## 🧠 Senior-Level Insight

- Bucket4j → **deterministic (strict limits)**
    
- Resilience4j → **adaptive (graceful degradation)**
    

---

If you want next:

- 🔥 **Spring Cloud Gateway + Bucket4j + Resilience4j full architecture**
    
- ⚡ Design **rate limiting for 1M TPS system (Netflix-level)**