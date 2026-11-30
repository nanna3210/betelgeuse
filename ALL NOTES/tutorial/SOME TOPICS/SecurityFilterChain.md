---
notion_page_id: 3f5db6aa-17a8-8113-b0bd-d0a2e0f09cc7
---
This is a **very important Spring Security interview question** 🔥  
Let’s break it down clearly so you never confuse them again.

---

# 🧩 Core Difference

|Feature|`SecurityFilterChain`|`SecurityWebFilterChain`|
|---|---|---|
|Stack|Servlet (Blocking)|Reactive (Non-blocking)|
|Used in|Spring MVC|WebFlux|
|Thread model|One thread per request|Event loop (async)|
|API style|Imperative|Reactive (Mono/Flux)|

---

# 🧠 1. `SecurityFilterChain` (Servlet-based)

👉 Used with:

- Spring Boot MVC
    
- Traditional REST APIs
    

👉 Comes from:

- Spring Security
    

---

## ✅ Example

```java
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
    http
        .csrf().disable()
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/public/**").permitAll()
            .anyRequest().authenticated()
        )
        .formLogin();

    return http.build();
}
```

---

## 🔍 How it works

- Uses **Servlet Filters**
    
- Runs in:
    
    - Apache Tomcat
        
- Blocking request-response model
    

---

# ⚡ 2. `SecurityWebFilterChain` (Reactive)

👉 Used with:

- Spring WebFlux
    
- Reactive applications
    

---

## ✅ Example

```java
@Bean
public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) {
    return http
        .csrf(ServerHttpSecurity.CsrfSpec::disable)
        .authorizeExchange(ex -> ex
            .pathMatchers("/public/**").permitAll()
            .anyExchange().authenticated()
        )
        .httpBasic()
        .build();
}
```

---

## 🔍 How it works

- Uses **WebFilter (reactive filter)**
    
- Runs on:
    
    - Project Reactor
        
- Non-blocking, async processing
    

---

# 🔥 Internal Flow Comparison

### 🟦 Servlet Flow

```
Client → Filter → DispatcherServlet → Controller
```

---

### 🟩 Reactive Flow

```
Client → WebFilter → Handler → Mono/Flux → Response
```

---

# ⚔️ Key Differences (Interview Gold)

### 1. Blocking vs Non-blocking

- `SecurityFilterChain` → Blocking
    
- `SecurityWebFilterChain` → Non-blocking
    

---

### 2. Performance

- Servlet → Thread per request
    
- WebFlux → Handles many requests with fewer threads
    

---

### 3. API Differences

|Servlet|Reactive|
|---|---|
|`HttpSecurity`|`ServerHttpSecurity`|
|`authorizeRequests()`|`authorizeExchange()`|
|`Filter`|`WebFilter`|

---

# 🧠 When to Use What?

### ✅ Use `SecurityFilterChain` if:

- You are using Spring Boot MVC (most projects)
    
- Simple REST APIs
    
- No need for reactive streams
    

---

### ✅ Use `SecurityWebFilterChain` if:

- High concurrency system (e.g., chat, streaming)
    
- Reactive stack (WebFlux)
    
- Non-blocking DB (R2DBC)
    

---

# 💣 Common Mistake

❌ Using:

```java
SecurityFilterChain
```

with WebFlux → **won’t work**

---

# 🏆 Interview Answer (Perfect)

> `SecurityFilterChain` is used in servlet-based Spring MVC applications, while `SecurityWebFilterChain` is used in reactive WebFlux applications. The key difference is that one is blocking and the other is non-blocking, using WebFilter instead of Servlet Filter.

---

# 🚀 Real-World Insight

👉 90% of enterprise apps still use:

- `SecurityFilterChain`
    

👉 WebFlux is used in:

- High-scale systems (Netflix-style)
    

---

If you want next level 🔥  
I can show:

- Complete Spring Security flow (JWT + Keycloak + Gateway)
    
- How filters work internally (deep dive)
    
- Reactive vs Servlet performance benchmarks
    

Just say 👍

You’re **very close**, but let me refine it so it’s **100% correct (interview-ready)** 🔥

---

# ✅ Your Statement (Refined)

> When implementing Spring Security in an API Gateway, we typically use `SecurityWebFilterChain` because the gateway is built on a reactive stack and does not run on a traditional servlet container like Apache Tomcat.

✔️ This is **correct** — but let’s make it sharper 👇

---

# 🧠 Why `SecurityWebFilterChain` in API Gateway?

### Because most API gateways use:

- Spring Cloud Gateway
    
- Built on:
    
    - Spring WebFlux
        
    - Project Reactor
        

👉 That means:

- ❌ No Servlet container (like Tomcat)
    
- ✅ Uses **Netty (non-blocking server)**
    

---

# 🔥 Correct Mental Model

### ❌ Traditional (Servlet)

```text
Tomcat → Servlet → Filter → SecurityFilterChain
```

### ✅ API Gateway (Reactive)

```text
Netty → WebFilter → SecurityWebFilterChain
```

---

# ⚡ Example (Gateway Security Config)

```java
@Bean
public SecurityWebFilterChain securityWebFilterChain(ServerHttpSecurity http) {
    return http
        .csrf(ServerHttpSecurity.CsrfSpec::disable)
        .authorizeExchange(ex -> ex
            .pathMatchers("/auth/**").permitAll()
            .anyExchange().authenticated()
        )
        .oauth2ResourceServer(oauth2 -> oauth2.jwt())
        .build();
}
```

---

# ⚠️ Important Clarification (Interview Trap)

👉 You said:

> "API gateway do not run on Tomcat"

✔️ Mostly true for **Spring Cloud Gateway**

BUT ⚠️:

👉 Not all API gateways are reactive:

- If someone builds a gateway using Spring MVC → it **can run on Tomcat**
    

---

# 🏆 Interview-Perfect Answer

> In Spring Cloud Gateway, we use `SecurityWebFilterChain` because it is built on Spring WebFlux and runs on a non-blocking server like Netty, not a servlet container like Tomcat. Therefore, it uses WebFilter instead of Servlet Filter.

---

# 💣 Real-World Insight (VERY IMPORTANT)

👉 In microservices architecture:

- API Gateway → `SecurityWebFilterChain` (JWT validation)
    
- Downstream services → `SecurityFilterChain`
    

👉 This is **industry standard pattern**

---

# 🚀 Pro Architecture

```text
Client
   ↓
API Gateway (WebFlux + SecurityWebFilterChain)
   ↓
Microservices (Spring MVC + SecurityFilterChain)
```

---

# 🔥 Final Verdict

✔️ Your understanding: **Correct**  
⚡ Needed improvement: **clarity + edge cases**

---

If you want next level 🔥  
I can show:

- Full JWT flow via Gateway (Keycloak + Spring Security)
    
- How filters chain internally (deep dive)
    
- How to debug security filters (very important in real projects)
    

Just say 👍