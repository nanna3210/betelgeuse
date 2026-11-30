---
notion_page_id: 3f5db6aa-17a8-81d7-8d62-f371b19237b9
---
## 🚀 Spring Cloud Gateway + Bucket4j + Resilience4j

**(Production-Grade Architecture for High-Scale Systems)**

You’re now stepping into **real system design territory**—this is how large-scale platforms (payments, fintech, SaaS) protect APIs and downstream services.

---

## 🧠 Big Picture Architecture

```mermaid
flowchart LR
    A[Client / Mobile / Web] --> B[API Gateway]

    B -->|Rate Limit| C[Bucket4j Filter]
    C -->|Allowed| D[Routing Layer]
    C -->|429 Reject| X[Too Many Requests]

    D --> E[Microservice]

    E -->|External Call| F[Resilience4j Layer]
    F -->|Success| G[Payment Gateway / External API]
    F -->|Failure| H[Fallback / Retry / Circuit Breaker]

    C --> R[Redis Cluster]
    R --> C
```

---

## 🧩 Roles of Each Component

### 🔹 API Gateway (Spring Cloud Gateway)

- Entry point for all requests
    
- Centralized filtering, routing
    

---

### 🔹 **Bucket4j**

- Applied at **Gateway level**
    
- Controls:
    
    - per user / IP / API key
        
- Uses **Redis** for distributed consistency
    

👉 Prevents abuse before hitting services

---

### 🔹 **Resilience4j**

- Applied inside **microservices**
    
- Handles:
    
    - retries
        
    - circuit breaker
        
    - fallback
        

👉 Protects downstream systems

---

## ⚙️ Step-by-Step Implementation

---

## 1️⃣ Gateway Config (application.yml)

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: payment-service
          uri: http://localhost:8081
          predicates:
            - Path=/payments/**
          filters:
            - name: RequestRateLimiter
```

👉 This is where **rate limiting attaches**

---

## 2️⃣ Bucket4j Filter (Custom Gateway Filter)

```java
@Component
public class RateLimitFilter implements GlobalFilter {

    private final RateLimiterService rateLimiterService;

    public RateLimitFilter(RateLimiterService service) {
        this.rateLimiterService = service;
    }

    @Override
    public Mono<Void> filter(ServerWebExchange exchange,
                             GatewayFilterChain chain) {

        String key = exchange.getRequest()
                .getHeaders()
                .getFirst("user-id");

        Bucket bucket = rateLimiterService.resolveBucket(key);

        if (bucket.tryConsume(1)) {
            return chain.filter(exchange);
        }

        exchange.getResponse().setStatusCode(HttpStatus.TOO_MANY_REQUESTS);
        return exchange.getResponse().setComplete();
    }
}
```

---

## 3️⃣ Redis-backed Bucket4j (Shared Across Pods)

```java
Bandwidth limit = Bandwidth.builder()
        .capacity(5)
        .refillIntervally(5, Duration.ofMinutes(1))
        .build();
```

👉 Example: **5 requests per minute per user**

---

## 4️⃣ Resilience4j in Microservice

### Add Dependency

```xml
<dependency>
    <groupId>io.github.resilience4j</groupId>
    <artifactId>resilience4j-spring-boot3</artifactId>
</dependency>
```

---

### Circuit Breaker + Retry

```java
@CircuitBreaker(name = "paymentService", fallbackMethod = "fallback")
@Retry(name = "paymentService")
public String callPaymentGateway() {
    return restTemplate.getForObject("http://external-api", String.class);
}

public String fallback(Exception e) {
    return "Payment service temporarily unavailable";
}
```

---

## 🔥 Real Payment Flow

1. User hits `/payments`
    
2. Gateway → Bucket4j checks limit
    
3. Allowed → request goes to service
    
4. Service calls external payment API
    
5. Resilience4j:
    
    - retries if failure
        
    - opens circuit if repeated failure
        
    - fallback response
        

---

## ⚡ Production Enhancements

### ✅ Dynamic Rate Limits (per user tier)

|User Type|Limit|
|---|---|
|Free|10/min|
|Premium|100/min|

---

### ✅ Add Headers (Important for frontend)

```java
X-Rate-Limit-Remaining
X-Rate-Limit-Retry-After
```

---

### ✅ Multi-layer Protection

|Layer|Tool|
|---|---|
|Edge/CDN|Cloudflare|
|Gateway|Bucket4j|
|Service|Resilience4j|

---

### ✅ Redis Cluster

- Use:
    
    - AWS ElastiCache
        
    - Redis Sentinel
        
- Avoid single node
    

---

## ⚠️ Common Production Mistakes

❌ Only rate limiting at service level  
❌ Not using distributed cache  
❌ No fallback → system crash  
❌ Wrong key (IP instead of userId)

---

## 🎯 Interview-Ready Answer

> “In a production-grade architecture, Bucket4j is integrated at the API Gateway level using Redis for distributed rate limiting, ensuring consistent request throttling across instances. Inside microservices, Resilience4j is used to handle failures in downstream calls through circuit breakers, retries, and fallbacks, creating a layered defense strategy for both traffic control and system resilience.”

---

## 🧠 Senior-Level Insight

- Bucket4j = **Prevent overload**
    
- Resilience4j = **Survive overload**
    

👉 Together → **Fault-tolerant + scalable system**

---

## 🚀 If you want next level

I can take you to:

- 🔥 **1M TPS system design (Netflix/Stripe-level)**
    
- ⚡ **Kafka + DLQ + Rate limiting integration**
    
- 🧠 **Temporal + Saga orchestration with rate limiting**
    

Just tell me 👍