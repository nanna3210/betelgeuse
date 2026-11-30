---
notion_page_id: 3f5db6aa-17a8-8191-bb8d-ef09c91f59ed
---
Nice follow-up, Nanna 👌  
The **Spring Security FilterChain** is a **sequence of servlet filters** that enforces authentication, authorization, and other security-related tasks before the request reaches your controllers.

Spring Security registers a LOT of filters — you don’t use all of them at once; the exact set depends on what you configure (form login, JWT, OAuth2, etc.).

Here’s the breakdown 👇

---

## 🔑 Core Filters in **Spring Security FilterChain**

1. **ChannelProcessingFilter**
    
    - Ensures requests use the correct protocol (HTTP vs HTTPS).
        
2. **WebAsyncManagerIntegrationFilter**
    
    - Integrates Spring Security with Spring MVC’s async request handling.
        
3. **SecurityContextPersistenceFilter**
    
    - Loads `SecurityContext` (current user info) at the start of request, stores it back at the end.
        
4. **HeaderWriterFilter**
    
    - Adds security headers (HSTS, X-Content-Type-Options, CSP, etc.).
        
5. **CorsFilter** _(if enabled)_
    
    - Handles Cross-Origin requests (for frontend-backend separation).
        
6. **CsrfFilter**
    
    - Protects against **Cross-Site Request Forgery** attacks.
        
7. **LogoutFilter**
    
    - Handles logout URL (`/logout`).
        
8. **UsernamePasswordAuthenticationFilter**
    
    - Handles **form login** or **Basic Auth** authentication.
        
    - Intercepts `/login` requests, reads username/password, authenticates.
        
9. **ConcurrentSessionFilter**
    
    - Limits concurrent sessions per user (if enabled).
        
10. **BearerTokenAuthenticationFilter / OAuth2LoginAuthenticationFilter** _(if OAuth2/JWT is enabled)_
    

- Extracts and validates **JWT tokens** or OAuth2 access tokens.
    

11. **RequestCacheAwareFilter**
    

- Remembers original request before login and redirects after login success.
    

12. **SecurityContextHolderAwareRequestFilter**
    

- Wraps `HttpServletRequest` to make `getUserPrincipal()`, `isUserInRole()` work with Spring Security.
    

13. **AnonymousAuthenticationFilter**
    

- If no user is authenticated, assigns an **anonymous user** (so access decisions still work).
    

14. **SessionManagementFilter**
    

- Enforces session-related policies (e.g., invalid session, session fixation).
    

15. **ExceptionTranslationFilter**
    

- Catches `AccessDeniedException` & `AuthenticationException` → sends 401/403 or redirect to login.
    

16. **FilterSecurityInterceptor**
    

- The **last defense line**.
    
- Performs actual **authorization** check (based on `@PreAuthorize`, URL rules, roles).
    

---

## 📊 Mermaid Diagram (Simplified Security FilterChain)

```mermaid
flowchart TD
    A["Incoming Request"] --> B["SecurityContextPersistenceFilter"]
    B --> C["HeaderWriterFilter"]
    C --> D["CorsFilter"]
    D --> E["CsrfFilter"]
    E --> F["LogoutFilter"]
    F --> G["UsernamePasswordAuthenticationFilter / JWT Filter"]
    G --> H["AnonymousAuthenticationFilter"]
    H --> I["SessionManagementFilter"]
    I --> J["ExceptionTranslationFilter"]
    J --> K["FilterSecurityInterceptor"]
    K --> L["Controller / Endpoint"]
```

---

## ✅ Key Takeaway

- The **order matters** — authentication filters run before authorization.
    
- You can **add your own filter** (e.g., `JwtAuthenticationFilter`) at a specific place using:
    
    ```java
    http.addFilterBefore(myJwtFilter, UsernamePasswordAuthenticationFilter.class);
    ```
    
- Not all filters are active in every app — only those relevant to your chosen security setup.
    

---

👉 Do you want me to make a **table listing each filter with its purpose + when it’s active** (form login, JWT, OAuth2, etc.) so you can instantly recall them in interviews?