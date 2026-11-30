---
notion_page_id: 3f5db6aa-17a8-81e8-a60e-fe59f78b5c07
---
Alright 🚀 this is a big one — let’s break down **Retry Pattern in Spring Cloud Gateway** step by step, then show how it connects with **Idempotency, Circuit Breaker, and Backoff Strategy** — and finally implement it using **RouteLocatorBuilder**.

---

## 🔁 1. Retry Pattern in Gateway

Spring Cloud Gateway has a built-in `Retry` filter.  
This filter retries a request if it fails due to certain conditions.

### Example (YAML way)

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
            - name: Retry
              args:
                retries: 3
                statuses: BAD_GATEWAY, GATEWAY_TIMEOUT, INTERNAL_SERVER_ERROR
                methods: GET, POST
                backoff:
                  firstBackoff: 1s
                  maxBackoff: 10s
                  factor: 2
                  basedOnPreviousValue: true
```

---

## ⚡ 2. Retry in **RouteLocatorBuilder (Java DSL)**

Instead of YAML, we can configure retries programmatically:

```java
@Configuration
public class GatewayConfig {

    @Bean
    public RouteLocator customRoutes(RouteLocatorBuilder builder) {
        return builder.routes()
            .route("payment-service", r -> r.path("/payment/**")
                .filters(f -> f.retry(config -> {
                        config.setRetries(3);  // number of retries
                        config.setStatuses(HttpStatus.BAD_GATEWAY, HttpStatus.GATEWAY_TIMEOUT, HttpStatus.INTERNAL_SERVER_ERROR);
                        config.setMethods(HttpMethod.GET, HttpMethod.POST); // retry on GET, POST
                        config.setBackoff(
                                Duration.ofSeconds(1),   // first backoff
                                Duration.ofSeconds(10),  // max backoff
                                2,                       // multiplier (exponential)
                                true                     // basedOnPreviousValue
                        );
                    })
                )
                .uri("lb://payment-service"))
            .build();
    }
}
```

---

## 🧾 3. Idempotent Operations & Retry

Retries only make sense when the operation is **idempotent**.

- **Idempotent** = repeating the request produces the same result (e.g., `GET /payment/hello` or `PUT /user/123` with same body).
    
- **Non-idempotent** = repeating the request causes different results (e.g., `POST /payment/charge` may create multiple transactions).
    

⚠️ If you apply retries on non-idempotent operations, you risk **duplicating side effects** (like double-charging).

👉 Best practice:

- Enable retry on **safe methods** (`GET`, `PUT`, `DELETE`).
    
- Be careful on `POST`, unless your service ensures **idempotency keys** (e.g., payment APIs usually require an idempotency header).
    

---

## 🛡️ 4. Retry + Circuit Breaker Integration

Retries are good for **transient failures**, but if a service is really down, retries will just **waste resources**.  
That’s why we combine retry with **circuit breaker**.

In Gateway DSL:

```java
@Bean
public RouteLocator customRoutes(RouteLocatorBuilder builder) {
    return builder.routes()
        .route("payment-service", r -> r.path("/payment/**")
            .filters(f -> f
                .circuitBreaker(cb -> cb.setName("paymentCB")
                                        .setFallbackUri("forward:/fallback/payment")) // fallback
                .retry(retry -> {
                    retry.setRetries(3);
                    retry.setStatuses(HttpStatus.BAD_GATEWAY, HttpStatus.GATEWAY_TIMEOUT, HttpStatus.INTERNAL_SERVER_ERROR);
                    retry.setMethods(HttpMethod.GET);
                    retry.setBackoff(Duration.ofSeconds(1), Duration.ofSeconds(5), 2, true);
                })
            )
            .uri("lb://payment-service"))
        .build();
}
```

- **Retry** will retry transient failures.
    
- **CircuitBreaker** will trip open if failures continue, and all requests go directly to fallback.
    
- Together, they provide **resilience without hammering a dead service**.
    

---

## ⏳ 5. Backoff Strategy

Spring Cloud Gateway supports **Exponential Backoff** in Retry.

```java
retry.setBackoff(
    Duration.ofSeconds(1),  // initial delay
    Duration.ofSeconds(10), // max delay
    2,                      // factor (multiplier)
    true                    // use exponential backoff based on last delay
);
```

- 1st retry → wait 1s
    
- 2nd retry → wait 2s
    
- 3rd retry → wait 4s
    
- … until max 10s
    

This avoids **thundering herd problem** (many retries overwhelming service).

---

## 🔄 6. Retry Logic Summary

When a request comes to `/payment/**`:

1. Gateway forwards request to `payment-service`.
    
2. If `502/504/500` or timeout occurs → Retry logic kicks in.
    
3. Gateway retries up to `3` times with exponential backoff.
    
4. If still failing → Circuit Breaker checks error ratio.
    
    - If CB is open → immediately return **fallback** without calling service.
        
    - If CB is closed → forward request.
        

---

✅ So, in **RouteLocatorBuilder**, you can:

- Attach **retry filter** for transient failures.
    
- Ensure retries are applied only to **idempotent operations**.
    
- Combine with **circuit breaker** for resilience.
    
- Use **backoff strategy** to avoid overwhelming a weak service.
    

---

👉 Do you want me to also show how to make a **custom fallback controller** (like `/fallback/payment`) that gets triggered when both retries and CB fail?