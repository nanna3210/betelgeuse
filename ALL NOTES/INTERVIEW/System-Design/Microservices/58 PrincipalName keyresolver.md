---
notion_page_id: 3f5db6aa-17a8-81d4-9840-f59eee369899
---
Ah, you’re absolutely right 👍 — thanks for quoting the official Spring Cloud Gateway doc. Let me clarify carefully based on that:

---

### 🔑 **KeyResolver in Spring Cloud Gateway**

- `KeyResolver` is the strategy interface that decides **which key** to use to apply the rate-limiter (for example, per-user, per-IP, per-API key).
    
- In configuration, you plug in your resolver bean with SpEL (`#{@beanName}`).
    

---

### 📌 Default Implementation

✅ According to the docs:

- The **default implementation** is indeed **`PrincipalNameKeyResolver`**.
    
- This resolver:
    
    - Extracts the `Principal` from `ServerWebExchange` (e.g., authenticated user).
        
    - Calls `Principal.getName()`.
        
    - Uses that as the rate-limiting key.
        

⚠️ **Important gotcha**:  
The "default" only works if **security is enabled** and a `Principal` is actually available in the exchange.

- If no `Principal` exists → no key is returned → request is **denied** (unless you override with `deny-empty-key=false`).
    

---

### 📖 Example from doc (custom resolver)

```java
@Bean
KeyResolver userKeyResolver() {
    return exchange -> Mono.just(exchange.getRequest().getQueryParams().getFirst("user"));
}
```

And in `application.yml`:

```yaml
filters:
  - name: RequestRateLimiter
    args:
      redis-rate-limiter.replenishRate: 10
      redis-rate-limiter.burstCapacity: 20
      key-resolver: "#{@userKeyResolver}"
```

---

### ⚙️ Properties related to KeyResolver

- `spring.cloud.gateway.filter.request-rate-limiter.deny-empty-key`
    
    - `true` (default) → if key is empty, reject request.
        
    - `false` → allow request if key is missing.
        
- `spring.cloud.gateway.filter.request-rate-limiter.empty-key-status-code`
    
    - Which HTTP status code to return when key is empty (default: `HTTP 429 Too Many Requests`).
        

---

✅ **So the final truth is:**

- Spring Cloud Gateway does **ship with `PrincipalNameKeyResolver` as the default**.
    
- But in most real-world cases, you define your own `KeyResolver` bean (IP-based, API-key-based, etc.), since many APIs are public or don’t have an authenticated `Principal`.
    

---

👉 Do you want me to show you a **side-by-side example**:

- One using the default `PrincipalNameKeyResolver` (for secured APIs).
    
- One using a custom `IPKeyResolver` (for public APIs)?
Ah, you’re absolutely right 👍 — thanks for quoting the official Spring Cloud Gateway doc. Let me clarify carefully based on that:

---

### 🔑 **KeyResolver in Spring Cloud Gateway**

- `KeyResolver` is the strategy interface that decides **which key** to use to apply the rate-limiter (for example, per-user, per-IP, per-API key).
    
- In configuration, you plug in your resolver bean with SpEL (`#{@beanName}`).
    

---

### 📌 Default Implementation

✅ According to the docs:

- The **default implementation** is indeed **`PrincipalNameKeyResolver`**.
    
- This resolver:
    
    - Extracts the `Principal` from `ServerWebExchange` (e.g., authenticated user).
        
    - Calls `Principal.getName()`.
        
    - Uses that as the rate-limiting key.
        

⚠️ **Important gotcha**:  
The "default" only works if **security is enabled** and a `Principal` is actually available in the exchange.

- If no `Principal` exists → no key is returned → request is **denied** (unless you override with `deny-empty-key=false`).
    

---

### 📖 Example from doc (custom resolver)

```java
@Bean
KeyResolver userKeyResolver() {
    return exchange -> Mono.just(exchange.getRequest().getQueryParams().getFirst("user"));
}
```

And in `application.yml`:

```yaml
filters:
  - name: RequestRateLimiter
    args:
      redis-rate-limiter.replenishRate: 10
      redis-rate-limiter.burstCapacity: 20
      key-resolver: "#{@userKeyResolver}"
```

---

### ⚙️ Properties related to KeyResolver

- `spring.cloud.gateway.filter.request-rate-limiter.deny-empty-key`
    
    - `true` (default) → if key is empty, reject request.
        
    - `false` → allow request if key is missing.
        
- `spring.cloud.gateway.filter.request-rate-limiter.empty-key-status-code`
    
    - Which HTTP status code to return when key is empty (default: `HTTP 429 Too Many Requests`).
        

---

✅ **So the final truth is:**

- Spring Cloud Gateway does **ship with `PrincipalNameKeyResolver` as the default**.
    
- But in most real-world cases, you define your own `KeyResolver` bean (IP-based, API-key-based, etc.), since many APIs are public or don’t have an authenticated `Principal`.
    

---

👉 Do you want me to show you a **side-by-side example**:

- One using the default `PrincipalNameKeyResolver` (for secured APIs).
    
- One using a custom `IPKeyResolver` (for public APIs)?