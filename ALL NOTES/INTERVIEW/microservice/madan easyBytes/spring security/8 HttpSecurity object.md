---
notion_page_id: 3f5db6aa-17a8-81cd-8027-d4738ee24545
---
Great question 👍 — The `HttpSecurity` object is the **main entry point** in Spring Security to configure how requests are secured.

Here are the **main things you can configure in `HttpSecurity`** (grouped for clarity):

---

### 🔐 1. **Authentication**

- `http.formLogin()` → Enable form-based login page.
    
- `http.httpBasic()` → Enable HTTP Basic authentication.
    
- `http.oauth2Login()` → Enable OAuth2/OpenID Connect login.
    
- `http.logout()` → Configure logout URL, success handlers.
    
- `http.rememberMe()` → Configure remember-me cookie authentication.
    

---

### 🔏 2. **Authorization**

- `http.authorizeHttpRequests()` → Define which endpoints need authentication/roles.
    
    ```java
    http.authorizeHttpRequests(auth -> 
        auth.requestMatchers("/admin/**").hasRole("ADMIN")
            .anyRequest().authenticated()
    );
    ```
    

---

### 🔄 3. **Session Management**

- `http.sessionManagement()` → Control session creation policy:
    
    - `ALWAYS`, `NEVER`, `IF_REQUIRED`, `STATELESS`.
        
- Configure session fixation protection, max sessions, etc.
    

---

### 🛡️ 4. **CSRF & CORS**

- `http.csrf()` → Enable/disable CSRF protection or customize tokens.
    
- `http.cors()` → Enable and configure CORS (for cross-origin requests).
    

---

### ⚡ 5. **Headers**

- `http.headers()` → Configure security headers:
    
    - HSTS (Strict Transport Security)
        
    - Content-Security-Policy
        
    - X-Frame-Options
        
    - X-XSS-Protection
        

---

### 📊 6. **Exception Handling**

- `http.exceptionHandling()` → Customize what happens on access denied or authentication failure.
    

---

### 📡 7. **Filters & Customization**

- `http.addFilterBefore()` / `http.addFilterAfter()` → Add custom filters.
    
- `http.securityMatcher()` → Apply rules only to certain endpoints.
    
- `http.anonymous()` → Configure anonymous user support.
    

---

### 🔄 8. **Advanced / Integration**

- `http.oauth2ResourceServer()` → Configure JWT or opaque token validation.
    
- `http.saml2Login()` → Configure SAML login.
    
- `http.x509()` → X.509 certificate authentication.
    

---

👉 In short: **authentication mechanisms, authorization rules, session policy, CSRF/CORS, headers, exception handling, filters, and integrations** are all configured through `HttpSecurity`.

---

Would you like me to create a **Mermaid diagram** of these config groups (Auth, Authorization, Sessions, CSRF, etc.) so you have a **visual checklist** when working with `HttpSecurity`?

```mermaid
flowchart TD
    A[HttpSecurity] --> B[Authentication]
    A --> C[Authorization]
    A --> D[Session Management]
    A --> E[CSRF and CORS]
    A --> F[Headers]
    A --> G[Exception Handling]
    A --> H[Filters and Customization]
    A --> I[Advanced Integrations]

    %% Authentication
    B --> B1[Form Login]
    B --> B2[HTTP Basic]
    B --> B3[OAuth2 Login]
    B --> B4[Logout Configuration]
    B --> B5[Remember Me]

    %% Authorization
    C --> C1[Endpoint Access Rules]
    C --> C2[Role Based Access]
    C --> C3[Method Level Security]

    %% Session Management
    D --> D1[Session Creation Policy]
    D --> D2[Concurrent Sessions]
    D --> D3[Session Fixation Protection]

    %% CSRF and CORS
    E --> E1[Enable or Disable CSRF]
    E --> E2[CORS Configuration]

    %% Headers
    F --> F1[HSTS]
    F --> F2[Content Security Policy]
    F --> F3[X Frame Options]
    F --> F4[X XSS Protection]

    %% Exception Handling
    G --> G1[Authentication Failure Handler]
    G --> G2[Access Denied Handler]

    %% Filters and Customization
    H --> H1[Add Custom Filters]
    H --> H2[Filter Ordering]
    H --> H3[Anonymous User Configuration]
    H --> H4[Security Matcher per Endpoint]

    %% Advanced Integrations
    I --> I1[OAuth2 Resource Server]
    I --> I2[SAML2 Login]
    I --> I3[X.509 Certificate Authentication]

```