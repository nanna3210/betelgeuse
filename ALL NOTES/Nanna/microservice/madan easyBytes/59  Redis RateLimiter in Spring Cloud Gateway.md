---
notion_page_id: 3f5db6aa-17a8-81ff-9310-e0282b9dd035
---
Got it 👍 — let’s deep dive into the **Redis RateLimiter** in Spring Cloud Gateway.

---

# 🔥 Redis RateLimiter in Spring Cloud Gateway

Spring Cloud Gateway ships with a built-in **`RedisRateLimiter`** that implements a **token-bucket algorithm** to limit requests **per key** (where the key is derived from your `KeyResolver`).

---

## 1️⃣ How it Works (Token Bucket Algorithm)

- **Replenish Rate** → number of tokens (requests) added to the bucket **per second**.
    
- **Burst Capacity** → maximum number of tokens the bucket can hold (max burst).
    
- Each request consumes **1 token**.
    
- If no tokens are available → request is denied with `HTTP 429 Too Many Requests`.
    

➡️ Backed by **Redis Lua scripts**, so it’s **atomic and distributed-safe**.  
Perfect for API Gateways running on multiple instances.

---

## 2️⃣ Configuration

### Maven dependency

Make sure you have Redis support:

```xml
<dependency>
  <groupId>org.springframework.boot</groupId>
  <artifactId>spring-boot-starter-data-redis-reactive</artifactId>
</dependency>
```

---

### YAML config

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: payment-service
          uri: lb://payment-service
          predicates:
            - Path=/payment/**
          filters:
            - name: RequestRateLimiter
              args:
                redis-rate-limiter.replenishRate: 5    # 5 requests per second
                redis-rate-limiter.burstCapacity: 10   # max burst of 10
                redis-rate-limiter.requestedTokens: 1  # tokens needed per request
                key-resolver: "#{@ipKeyResolver}"      # resolve key (IP, user, etc.)
```

---

## 3️⃣ Key Parameters

- **`replenishRate`**  
    → Allowed number of requests per second.  
    Example: `5` means 5 requests/sec are added.
    
- **`burstCapacity`**  
    → Max number of requests allowed in a burst.  
    Example: `10` means if a client makes 10 requests at once, they’re allowed (if bucket full).
    
- **`requestedTokens`** _(optional, default=1)_  
    → How many tokens are consumed per request.  
    Example: `2` means each request counts as 2.
    
- **`key-resolver`**  
    → Bean that decides the "who" (IP, user, API key, etc.).
    

---

## 4️⃣ Example KeyResolver Beans

**IP-based key resolver:**

```java
@Bean
KeyResolver ipKeyResolver() {
    return exchange -> Mono.just(
        exchange.getRequest().getRemoteAddress().getAddress().getHostAddress()
    );
}
```

**API key resolver (from headers):**

```java
@Bean
KeyResolver apiKeyResolver() {
    return exchange -> Mono.just(
        exchange.getRequest().getHeaders().getFirst("X-API-KEY")
    );
}
```

---

## 5️⃣ Behavior

- If requests exceed the limit → **HTTP 429 Too Many Requests** is returned.
    
- Response includes helpful headers:
    
    - `X-RateLimit-Remaining` → tokens left.
        
    - `X-RateLimit-Replenish-Rate` → rate.
        
    - `X-RateLimit-Burst-Capacity` → burst capacity.
        

---

## 6️⃣ Advanced: Subscription-based Limits

You can even **vary rate limits based on user plan**:

```java
@Bean
KeyResolver planBasedKeyResolver() {
    return exchange -> {
        String apiKey = exchange.getRequest().getHeaders().getFirst("X-API-KEY");
        // Example: free vs pro
        if ("free123".equals(apiKey)) {
            return Mono.just("FREE_PLAN");
        }
        return Mono.just("PRO_PLAN");
    };
}
```

Then configure **different replenishRate / burstCapacity** in Redis per key.

---

## 7️⃣ Why Redis?

- Supports **distributed rate limiting** across multiple gateway instances.
    
- Atomic operations via Lua scripts → no race conditions.
    
- Perfect for scaling horizontally.
    

---

✅ **Summary**

- `RedisRateLimiter` = token-bucket algorithm with Redis backend.
    
- Configured with `replenishRate`, `burstCapacity`, and `requestedTokens`.
    
- Needs a `KeyResolver` (IP, user, API key).
    
- Returns `429` when limit exceeded, with helpful headers.
    
- Supports **multi-instance gateway deployments** (cluster-safe).
    

---

👉 Do you want me to show you a **full example combining RedisRateLimiter + CircuitBreaker + Retry** in the `RouteLocatorBuilder`? That would demonstrate how all resilience patterns come together.