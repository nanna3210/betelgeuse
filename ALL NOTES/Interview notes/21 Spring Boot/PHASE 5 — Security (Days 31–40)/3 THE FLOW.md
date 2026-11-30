---
notion_page_id: 3f5db6aa-17a8-8152-a1de-e2ecb5bbb184
---
Perfect 👊  
We start at the **real foundation**.

If you deeply understand **Servlet Filters**, Spring Security becomes 70% clear.

No JWT yet.  
No SecurityContext yet.  
Just filters.

# 🧠 What Is a Servlet Filter?

A **Filter** is:

> A component that intercepts every HTTP request before it reaches your controller.

It can:

- Allow the request
    
- Modify the request
    
- Block the request
    
- Modify the response
    

---

# 🏗 Basic Request Flow Without Filters

```mermaid
flowchart LR
  Client --> DispatcherServlet --> Controller --> Response --> Client
```

Very simple.

---

# 🛡 Now Add Filters

```mermaid
flowchart LR
  Client --> Filter1 --> Filter2 --> Filter3 --> DispatcherServlet --> Controller --> Response --> Client
```

Filters sit **before** Spring MVC.

They execute in order.

---

# 🧠 Real-Life Analogy

Airport example:

1. ID check
    
2. Luggage scan
    
3. Metal detector
    
4. Boarding gate
    

Each is a filter.

If one fails → you stop.

---

# 🧩 What Does a Filter Look Like?

Basic Servlet filter:

```java
public class MyFilter implements Filter {

    @Override
    public void doFilter(
        ServletRequest request,
        ServletResponse response,
        FilterChain chain
    ) throws IOException, ServletException {

        System.out.println("Before controller");

        chain.doFilter(request, response);

        System.out.println("After controller");
    }
}
```

---

# 🔥 The Important Line

```java
chain.doFilter(request, response);
```

This means:

> "Continue to the next filter or controller."

If you DO NOT call it:

Request stops.

---

# 🧠 Filter Execution Order

Imagine 3 filters:

```mermaid
sequenceDiagram
    participant Client
    participant F1
    participant F2
    participant F3
    participant Controller

    Client->>F1: Request
    F1->>F2: chain.doFilter()
    F2->>F3: chain.doFilter()
    F3->>Controller: chain.doFilter()
    Controller->>Client: Response
```

Response travels backward through filters.

---

# 🧠 Now Enter Spring Security

Spring Security builds:

> A giant chain of filters.

This is called:

```plaintext
SecurityFilterChain
```

---

# 🔥 Real Spring Security Filter Chain

When you add:

```xml
spring-boot-starter-security
```

Spring automatically registers many filters.

Example simplified:

```mermaid
flowchart TD
  Client --> SecurityContextPersistenceFilter
  --> UsernamePasswordAuthenticationFilter
  --> ExceptionTranslationFilter
  --> AuthorizationFilter
  --> Controller
```

Each filter has a specific responsibility.

---

# 🧠 What Is `OncePerRequestFilter`?

Most Spring Security filters extend:

```java
OncePerRequestFilter
```

It guarantees:

> The filter runs only once per request.

Even if internal forwards happen.

Your JWT filter should extend this.

---

# 🧠 Important Concepts

---

## 1️⃣ Filters Run Before Controllers

If authentication fails:

Controller is NEVER called.

---

## 2️⃣ Filters Can Stop Execution

Example:

```java
if (invalidToken) {
    response.setStatus(401);
    return;
}
```

No `chain.doFilter()` → request ends.

---

## 3️⃣ Order Matters

JWT filter must run:

Before `UsernamePasswordAuthenticationFilter`.

Why?

Because authentication must happen early.

---

# 🧠 How Filters Are Registered

In Spring Security config:

```java
http.addFilterBefore(jwtFilter, UsernamePasswordAuthenticationFilter.class);
```

This inserts your filter in the chain.

---

# 🔥 Full Filter Chain Lifecycle

```mermaid
flowchart TD

A[Incoming Request]
--> B[SecurityFilterChain]
--> C[Custom JWT Filter]
--> D[Authentication Filters]
--> E[Authorization Filter]
--> F[Controller]
--> G[Response]
```

---

# 🧠 Without Filters, Security Is Impossible

Controllers should NOT:

- Parse JWT
    
- Check roles
    
- Validate token
    

Security belongs to filters.

Controllers should assume:

> If I’m reached, user is authenticated.

---

# 🧠 Deep Internal Understanding

When request comes:

1. Tomcat receives HTTP request
    
2. Passes it to filter chain
    
3. Spring Security filters execute
    
4. DispatcherServlet runs
    
5. Controller executes
    

---

# 🧠 Why Filters Are Powerful

Because they are:

- Global
    
- Centralized
    
- Framework-level
    
- Before business logic
    

Perfect place for:

- Authentication
    
- Logging
    
- Rate limiting
    
- CORS
    
- Security
    

---

# 🧠 Mental Model Summary

```mermaid
flowchart LR
  Client --> Filters --> SpringMVC --> Controller
```

Security lives in:

👉 Filters

Not in controllers.

---

# 🎯 Key Things You Must Remember

- Filter intercepts every request
    
- `chain.doFilter()` continues execution
    
- No chain call = stop request
    
- Spring Security is just a specialized filter chain
    
- JWT validation happens inside custom filter
    
- Filter sets authentication into SecurityContext
    

---

# 🚀 Next Logical Step

Now that you understand filters:

The next thing to understand is:

👉 **Authentication object anatomy**

Because filters create and set authentication.

That leads to SecurityContext.

---

Shall we go to:

**Step 2 — Authentication object deep dive?**