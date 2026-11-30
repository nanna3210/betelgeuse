---
notion_page_id: 3f5db6aa-17a8-8177-909e-eea5566f6dea
---
Perfect, Nanna 🌟 — let’s visualize this clearly with a **layered diagram** showing the **full flow of an HTTP request through the Servlet container, filters, and Spring Security**.

---

## 🧭 Concept: Request Flow in a Spring Security Web Application

When a browser sends an HTTP request to your app, it doesn’t go straight to your controller — it passes through multiple layers managed by the **Servlet container** and **Spring Security filters**.

---

### 🧩 Diagram — Spring Security Request Flow

```
          ┌───────────────────────────────┐
          │         Browser / Client       │
          │   (sends HTTP request)         │
          └──────────────┬────────────────┘
                         │
                         ▼
          ┌───────────────────────────────┐
          │      Servlet Container         │
          │ (e.g., Tomcat, Jetty, Undertow)│
          └────────────────┬───────────────┘
                           │
                           ▼
     ┌──────────────────────────────────────────────┐
     │      Servlet Filter Chain (Managed by Server) │
     │----------------------------------------------│
     │                                              │
     │  [1] DelegatingFilterProxy                   │
     │      └── delegates to Spring Bean:            │
     │          "springSecurityFilterChain"          │
     │                                              │
     │  [2] Other Filters (e.g., CharacterEncoding)  │
     │                                              │
     └───────────────────┬───────────────────────────┘
                         │
                         ▼
         ┌──────────────────────────────────────────┐
         │      Spring Security Filter Chain         │
         │-------------------------------------------│
         │  [1] SecurityContextPersistenceFilter      │
         │  [2] LogoutFilter                          │
         │  [3] UsernamePasswordAuthenticationFilter  │
         │  [4] BasicAuthenticationFilter             │
         │  [5] CsrfFilter                            │
         │  [6] ExceptionTranslationFilter            │
         │  [7] FilterSecurityInterceptor             │
         │  ... (many others depending on config)     │
         └──────────────────┬────────────────────────┘
                            │
                            ▼
            ┌─────────────────────────────────┐
            │     DispatcherServlet            │
            │ (Part of Spring MVC framework)   │
            └────────────────┬────────────────┘
                             │
                             ▼
                ┌────────────────────────────┐
                │      Controller Layer       │
                │ (e.g., @RestController)     │
                └────────────────────────────┘
                             │
                             ▼
                ┌────────────────────────────┐
                │     Service / Repository    │
                │     (Business Logic)        │
                └────────────────────────────┘
                             │
                             ▼
                ┌────────────────────────────┐
                │       HTTP Response         │
                └────────────────────────────┘
```

---

## 🧠 Explanation of Key Components

### 🧱 1. **Servlet Container**

- Provided by Tomcat, Jetty, etc.
    
- It receives HTTP requests from clients and manages a chain of **Servlet Filters** before reaching your servlet (in Spring, that’s `DispatcherServlet`).
    

---

### 🧱 2. **DelegatingFilterProxy**

- Registered by `AbstractSecurityWebApplicationInitializer`.
    
- It **bridges the servlet world and the Spring world**.
    
- Forwards requests to the **Spring-managed filter bean** named `springSecurityFilterChain`.
    

---

### 🧱 3. **Spring Security Filter Chain**

- A collection of security filters inside Spring’s ApplicationContext.
    
- Handles:
    
    - Authentication (login)
        
    - Authorization (access control)
        
    - CSRF protection
        
    - Session management
        
    - Exception translation
        

Each of these filters performs a **specific task**, and together they protect your app.

---

### 🧱 4. **DispatcherServlet**

- The entry point for Spring MVC.
    
- Dispatches requests to appropriate controllers after security checks pass.
    

---

### 🧱 5. **Controller & Service Layers**

- These are your application-specific classes (`@RestController`, `@Service`, etc.).
    
- At this point, the user is already authenticated and authorized.
    

---

## 🔁 Example Request Flow Summary

|Step|Component|Purpose|
|---|---|---|
|1|Browser|Sends HTTP request|
|2|Servlet Container|Passes request through filters|
|3|DelegatingFilterProxy|Delegates to Spring Security|
|4|Spring Security Filters|Authenticate, authorize, protect|
|5|DispatcherServlet|Routes to controller|
|6|Controller|Processes request|
|7|Response|Sent back through same chain|

---

Would you like me to show the **reverse flow (response path)** diagram too — showing how Spring Security adds headers (like `SecurityContext` cleanup, `X-Frame-Options`, etc.) on the way back? It’s the mirror image of this diagram and helps visualize logout/session handling too.