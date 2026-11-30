---
notion_page_id: 3f5db6aa-17a8-8115-b35e-d36690af8876
---
Perfect 👍 The **Security Filter Chain** is the **heart of Spring Security**. Every HTTP request passes through a series of filters before reaching your controllers. Let me break it down and then show you a **Mermaid diagram**.

---

## ⚙️ Mechanism of Spring Security Filter Chain

1. **Request Enters the App** → Intercepted by `DelegatingFilterProxy`.
    
2. `DelegatingFilterProxy` hands over to **`FilterChainProxy`** (Spring Security's core).
    
3. `FilterChainProxy` holds a list of **SecurityFilters** (configured for your app).
    
4. Each filter does its job (auth, CSRF, session check, JWT validation, etc.).
    
5. If all pass → request is allowed to the controller.
    
6. If one fails → authentication/authorization error (401/403).
    

---

## 🔑 Common Filters (in order)

- **SecurityContextPersistenceFilter** → Restores `SecurityContext`.
    
- **UsernamePasswordAuthenticationFilter** → Handles login form / Basic auth.
    
- **JwtAuthenticationFilter** _(custom in JWT apps)_ → Validates tokens.
    
- **ExceptionTranslationFilter** → Handles exceptions, redirects to login if needed.
    
- **FilterSecurityInterceptor** → Final access decision (authorize).
    

---

## 📊 Mermaid Diagram

```mermaid
flowchart TD
    A["Incoming HTTP Request"] --> B["DelegatingFilterProxy"]
    B --> C["FilterChainProxy"]
    
    C --> D["SecurityContextPersistenceFilter"]
    D --> E["Authentication Filters: UsernamePasswordAuthenticationFilter / JWT Filter"]
    E --> F["Authorization Filters: FilterSecurityInterceptor"]
    F --> G["ExceptionTranslationFilter"]
    G --> H["Other Filters: CSRF, CORS, Logout"]
    H --> I["Controller / Endpoint"]
    
    I --> J["Response Returned"]

```

---

## ✅ Summary

- Spring Security builds a **chain of filters** around your app.
    
- Each filter is responsible for part of the security logic.
    
- You can **customize the chain** by adding/removing filters.
    
- This makes it **flexible but powerful** for microservices (JWT, OAuth2, etc.).
    

---

👉 Nanna, do you want me to also **show you a code example** of defining a custom `SecurityFilterChain` in `@Configuration` (Java-based config) so you see how it maps to this diagram?