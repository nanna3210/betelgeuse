---
notion_page_id: 3f5db6aa-17a8-8179-af26-f33a7bf1297c
---
## 🧩 What is Bucket4j?

**Bucket4j** is a **Java library for rate limiting** based on the **Token Bucket algorithm**.  
It helps you **control how many requests a user/system can make** in a given time.

---

## 🔥 Why do we need it?

Imagine your API:

- Without limit → ❌ Users can spam requests → server crash
    
- With Bucket4j → ✅ Controlled traffic → stable system
    

👉 Common use cases:

- API rate limiting (login, payment, OTP)
    
- Prevent DDoS / abuse
    
- Protect backend services
    

---

## ⚙️ Core Concept (Token Bucket)

Think of a **bucket filled with tokens**:

- Each request = consumes **1 token**
    
- Tokens refill over time
    
- If no tokens → ❌ request blocked
    

---

## 🧠 Simple Visualization

```mermaid
flowchart LR
    A[User Request] --> B{Token Available?}
    B -->|Yes| C[Allow Request ✅]
    B -->|No| D[Reject / Rate Limit ❌]

    E[Token Bucket] -->|Refills over time| B
```

---

## 💻 Basic Java Example

```java
import io.github.bucket4j.*;

Bandwidth limit = Bandwidth.simple(10, Duration.ofMinutes(1)); 
// 10 requests per minute

Bucket bucket = Bucket.builder()
        .addLimit(limit)
        .build();

// On each request
if (bucket.tryConsume(1)) {
    System.out.println("Request allowed");
} else {
    System.out.println("Too many requests - rate limit exceeded");
}
```

---

## 🔧 In Spring Boot (Real Use Case)

You can integrate Bucket4j with:

- Filters
    
- Interceptors
    
- API Gateway (like Spring Cloud Gateway)
    

👉 Example use:

```java
if (!bucket.tryConsume(1)) {
    return ResponseEntity.status(429).body("Too Many Requests");
}
```

---

## 🚀 Distributed Rate Limiting

Bucket4j supports:

- Redis
    
- Hazelcast
    
- JCache
    

👉 Useful in **microservices (your case)**  
All instances share the same rate limit

---

## 🔥 Real-World Example (Payment System)

- Limit: **5 payment attempts per minute per user**
    
- Prevent:
    
    - fraud attempts
        
    - brute force
        
    - duplicate payments
        

---

## 🎯 Interview-Ready Answer

> “Bucket4j is a Java library used for implementing rate limiting using the token bucket algorithm. It controls request flow by allowing a fixed number of requests over time and is commonly used in APIs and microservices for traffic control and abuse prevention.”

---

## ⚠️ Important Points (Interview Traps)

- It is **in-memory by default**
    
- Use **Redis for distributed systems**
    
- Supports **blocking & non-blocking rate limiting**
    
- Very **high performance (lock-free design)**
    

---

## 💡 When NOT to Use

- If you need:
    
    - global API management → use API Gateway (like Kong)
        
    - cloud-native → use AWS API Gateway / Cloudflare
        

---

If you want next:

- 🔥 Bucket4j with **Spring Boot + Redis full production setup**
    
- ⚡ Compare with **Resilience4j RateLimiter vs Bucket4j**
    
- 🧠 Design **rate limiting in your payment microservice architecture**