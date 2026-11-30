---
notion_page_id: 3f5db6aa-17a8-8179-b15a-e6870406cc91
---
Nice one 🚀 — let’s talk about **Aspect Order in Spring Cloud Gateway (and Spring in general)**, because this matters when you combine **AOP aspects** (logging, security, tracing, rate-limiting, retries, etc.) or even **Gateway filters**.

---

# 🔄 Aspect Order in Spring / Gateway

## 1️⃣ What is Aspect Order?

- In **Spring AOP**, multiple aspects (e.g., logging, security, metrics) can wrap around the same method.
    
- The **order** determines **who runs first** and **who runs last**.
    
- Similar logic applies in **Gateway filters** (GlobalFilter, GatewayFilter, WebFilter).
    

---

## 2️⃣ Controlling Aspect Order

Spring provides the **`@Order` annotation** (or `Ordered` interface):

```java
@Aspect
@Component
@Order(1)  // Lower value = higher precedence
public class LoggingAspect {
   @Around("execution(* com.example..*(..))")
   public Object log(ProceedingJoinPoint pjp) throws Throwable {
       System.out.println("Before method: " + pjp.getSignature());
       Object result = pjp.proceed();
       System.out.println("After method: " + pjp.getSignature());
       return result;
   }
}
```

- `@Order(1)` → runs **before** `@Order(2)`.
    
- Think of it like a **stack**:
    
    - Lower `@Order` = outer wrapper
        
    - Higher `@Order` = inner wrapper
        

---

## 3️⃣ Aspect Order in Spring Cloud Gateway

In Gateway, the **ordering concept also applies to filters**:

- **GlobalFilter** beans implement `org.springframework.core.Ordered`.
    
- Filters are applied in ascending order of precedence:
    
    - `Ordered.HIGHEST_PRECEDENCE` → runs first.
        
    - `Ordered.LOWEST_PRECEDENCE` → runs last.
        

### Example: Custom GlobalFilter

```java
@Component
@Order(1)  // Runs before @Order(2)
public class LoggingGlobalFilter implements GlobalFilter {
    @Override
    public Mono<Void> filter(ServerWebExchange exchange, GatewayFilterChain chain) {
        System.out.println("Pre Filter: " + exchange.getRequest().getPath());
        return chain.filter(exchange).then(Mono.fromRunnable(() ->
            System.out.println("Post Filter: " + exchange.getResponse().getStatusCode())
        ));
    }
}
```

---

## 4️⃣ Typical Ordering in Gateway Server

1. **Security Filters** (Authentication, Authorization) → @Order(-1 to 0)
    
2. **Rate Limiting / Throttling Filters** → @Order(1–10)
    
3. **Logging / Tracing Filters** → @Order(10–20)
    
4. **Metrics / Monitoring Filters** → @Order(20+)
    
5. **Response decoration filters** → near `LOWEST_PRECEDENCE`
    

---

## 5️⃣ Mixing AOP Aspects + Gateway Filters

- **AOP Aspects** apply around **method calls inside beans** (like Feign clients, services).
    
- **Gateway Filters** apply around **HTTP requests in the Gateway pipeline**.
    
- Both respect `@Order`, but **they live in different layers**:
    
    - Request enters Gateway → goes through GlobalFilters in order.
        
    - Inside service calls (via Feign) → Aspects run in their own `@Order`.
        

---

✅ **Summary**

- Aspect/Filter order is controlled with `@Order` or `Ordered`.
    
- **Lower order value → runs first (outermost)**.
    
- Gateway server filters: Security → RateLimiter → Logging → Metrics.
    
- Use order carefully to avoid breaking request/response flow.
    

---

👉 Do you want me to create a **visual diagram of filter/aspect ordering** (showing how a request passes through Security, RateLimiter, Logging, then your service)? That will make it crystal clear.