---
notion_page_id: 3f5db6aa-17a8-81cf-9aff-e8083751b7e9
---

Good question 👍 Let’s go step by step and cover **RequestRateLimiter GatewayFilter** in **Spring Cloud Gateway**:

---

## 🔹 What is `RequestRateLimiter` Filter?

- It’s a **built-in GatewayFilter** that applies **rate limiting per request**.
    
- It prevents **abuse, DDoS attacks, or excessive traffic** from specific users/clients.
    
- It works with **Redis** as the backing store (by default) to keep distributed counters.
    

If a client exceeds the configured limit, the gateway responds with:

- **HTTP 429 (Too Many Requests)**.
    

---

## 🔹 How It Works

The `RequestRateLimiter` filter requires:

1. **KeyResolver** – defines the key (per user, per IP, per API key).
    
2. **RedisRateLimiter** – rate limiting algorithm implementation (uses Redis).
    
3. Configuration in **RouteLocator** or `application.yml`.
    

---

## 🔹 Dependencies

Add these to your `pom.xml`:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-data-redis-reactive</artifactId>
</dependency>
<dependency>
    <groupId>org.springframework.cloud</groupId>
    <artifactId>spring-cloud-starter-gateway-server</artifactId>
</dependency>
```

---

## 🔹 Key Components

### 1. **KeyResolver**

Decides **which key** to use for rate limiting.

Example: Based on **IP address**.

```java
@Bean
KeyResolver userKeyResolver() {
    return exchange -> Mono.just(
        exchange.getRequest().getRemoteAddress().getAddress().getHostAddress()
    );
}
```

---

### 2. **RedisRateLimiter**

Implements **token-bucket algorithm**.

- `replenishRate`: How many requests per second allowed.
    
- `burstCapacity`: How many requests can be made in a burst.
    
- `requestedTokens`: Tokens consumed per request.
    

Example:

```yaml
spring:
  cloud:
    gateway:
      routes:
        - id: booking-service
          uri: lb://BOOKING-SERVICE
          predicates:
            - Path=/booking/**
          filters:
            - name: RequestRateLimiter
              args:
                redis-rate-limiter.replenishRate: 5
                redis-rate-limiter.burstCapacity: 10
                key-resolver: "#{@userKeyResolver}"
```

➡ This means:

- **5 requests/second** allowed.
    
- **Burst up to 10 requests**.
    
- Beyond that → HTTP `429 Too Many Requests`.
    

---

## 🔹 Programmatic Configuration with RouteLocator

```java
@Bean
public RouteLocator customRouteLocator(RouteLocatorBuilder builder, KeyResolver keyResolver) {
    return builder.routes()
        .route("booking-service", r -> r.path("/booking/**")
            .filters(f -> f.requestRateLimiter(config -> {
                config.setKeyResolver(keyResolver);
                config.setRateLimiter(new RedisRateLimiter(5, 10));
            }))
            .uri("lb://BOOKING-SERVICE"))
        .build();
}
```

---

## 🔹 Handling DDoS & Subscription Plans

- **DDoS Mitigation:** Rate limiter drops excessive traffic with 429, protecting backend services.
    
- **Subscription Tiers Example:**
    
    - Free users → 5 req/sec.
        
    - Premium users → 50 req/sec.
        
    - Enterprise → 200 req/sec.
        

This can be done by customizing `KeyResolver` to look up **user role/tier** from request headers or JWT.

Example:

```java
@Bean
KeyResolver planBasedResolver() {
    return exchange -> {
        String plan = exchange.getRequest().getHeaders().getFirst("X-PLAN");
        return Mono.just(plan != null ? plan : "FREE");
    };
}
```

Then configure different limits in Redis.

---

## 🔹 What Happens Internally?

1. Client sends request → Gateway.
    
2. Gateway calculates key via `KeyResolver`.
    
3. `RedisRateLimiter` checks if tokens available.
    
4. If yes → allow request, decrement tokens.
    
5. If no → respond **429 Too Many Requests**.
    

---

⚡ So, Nanna, with this you can:

- Prevent abuse.
    
- Apply **per-user / per-IP / per-subscription tier limits**.
    
- Protect microservices from overload.
    

---

👉 Do you want me to also show you **how to link this with Circuit Breaker + Retry** (like if request is throttled, automatically retry with exponential backoff)?