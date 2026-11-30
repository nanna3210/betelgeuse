---
notion_page_id: 3f5db6aa-17a8-81f5-a323-c39800a0656a
---
Perfect, Nanna ⚡— here’s a **comprehensive, Obsidian-compatible note** you can paste directly into your vault.  
It uses **Markdown headings**, **Mermaid diagrams**, and is formatted cleanly for both reading and studying inside Obsidian.

---

# 🌐 Spring Security Request Flow — Complete Overview

## 🧩 Overview

When an HTTP request reaches a Spring web application, it travels through multiple layers:

1. **Servlet Container** (Tomcat, Jetty, etc.)
    
2. **Servlet Filters** (registered automatically or manually)
    
3. **Spring Security Filter Chain**
    
4. **Spring MVC DispatcherServlet**
    
5. **Controllers & Services**
    

This structure allows Spring Security to intercept every request and apply authentication, authorization, CSRF, and session controls.

---

## 🧱 1. Core Components

|Layer|Component|Description|
|---|---|---|
|Servlet Container|Tomcat / Jetty|Receives and routes HTTP requests|
|Filter|`DelegatingFilterProxy`|Bridge between Servlet filters and Spring-managed filters|
|Spring Bean|`springSecurityFilterChain`|Defines security filters (configured in `@EnableWebSecurity`)|
|DispatcherServlet|Spring MVC Core|Dispatches to controllers|
|Controller Layer|`@RestController`|Business logic entry point|

---

## 🔗 2. Link Between Components

`AbstractSecurityWebApplicationInitializer` registers `DelegatingFilterProxy` with the Servlet container.  
That proxy delegates to a Spring bean named **`springSecurityFilterChain`**, created by your `SecurityConfig` class.

```
Servlet Container
   ↓ registers
DelegatingFilterProxy
   ↓ delegates to
springSecurityFilterChain (Spring Bean)
```

---

## 🧠 3. Flow Explanation

1. **HTTP request** arrives at the servlet container.
    
2. The container runs all registered **Servlet Filters**.
    
3. `DelegatingFilterProxy` forwards the request to **Spring Security’s internal filter chain**.
    
4. Each **Spring Security filter** performs a task (authentication, authorization, CSRF, etc.).
    
5. After security passes, the request reaches **DispatcherServlet** and then your **Controller**.
    
6. The **response** follows the same path back, allowing security filters to apply headers and clean up sessions.
    

---

## 📊 4. Request Flow Diagram (Mermaid)

```mermaid

flowchart TD
    A[Browser / Client] --> B["Servlet Container<br/>(Tomcat / Jetty)"]
    B --> C["Servlet Filter Chain"]
    C --> D["DelegatingFilterProxy<br/>(delegates to bean)"]
    D --> E["springSecurityFilterChain<br/>(Spring Bean)"]

    subgraph "Spring Security Filter Chain"
        direction TB
        E1["SecurityContextPersistenceFilter"]
        E2["LogoutFilter"]
        E3["UsernamePasswordAuthenticationFilter"]
        E4["BasicAuthenticationFilter"]
        E5["CsrfFilter"]
        E6["ExceptionTranslationFilter"]
        E7["FilterSecurityInterceptor"]
        E1 --> E2 --> E3 --> E4 --> E5 --> E6 --> E7
    end

    E --> E1
    E7 --> F["DispatcherServlet<br/>(Spring MVC)"]
    F --> G["@RestController<br/>(Controller Layer)"]
    G --> H["Service / Repository Layer"]
    H --> I["HTTP Response"]
    I -->|back through same chain| A

```

---

## Quick explanation

- `AbstractSecurityWebApplicationInitializer` registers `DelegatingFilterProxy` with the servlet container (so no `web.xml` required).
    
- `DelegatingFilterProxy` forwards to the Spring bean `springSecurityFilterChain`.
    
- The Spring Security filter chain runs before the `DispatcherServlet` and enforces authN/authZ/CSRF/session rules.
    
- The response goes back through the same chain so filters can add headers and clean up the `SecurityContext`.
    

---

## Troubleshooting tips (if Obsidian still complains)

1. Ensure the fenced block starts exactly like this (no extra characters on that line):  
    ```mermaid
    
2. Make sure there is a newline immediately after the opening fence (copy-paste sometimes removes it).
    
3. If you still see a parse error, paste the **exact** error message here — I’ll fix the syntax for your environment.
    
4. If your diagram renders but labels are crowded, remove `<br/>` and use shorter node labels.
    

---

Would you like a second Mermaid diagram that explicitly shows the **response path** (headers added, SecurityContext cleanup) or a downloadable `.md` file you can import directly into Obsidian?
```

---

## 🧩 5. Important Classes

|Class|Responsibility|
|---|---|
|`AbstractSecurityWebApplicationInitializer`|Registers `DelegatingFilterProxy` automatically (no `web.xml` needed)|
|`DelegatingFilterProxy`|Delegates filter calls to Spring-managed beans|
|`SecurityFilterChain`|Core chain that contains all security filters|
|`HttpSecurity`|Fluent API to configure filter chain behavior|
|`SecurityConfig`|Your custom `@Configuration` class for Spring Security|

---

## 🧰 6. Example Setup (Without Spring Boot)

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {
    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
            .formLogin(Customizer.withDefaults());
        return http.build();
    }
}

public class SecurityInitializer extends AbstractSecurityWebApplicationInitializer {
    // Automatically registers DelegatingFilterProxy
}
```

---

## 🚀 7. Example Setup (With Spring Boot)

In Spring Boot, you **do not need** `AbstractSecurityWebApplicationInitializer`.  
Spring Boot automatically registers the filter chain.

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
            .formLogin(Customizer.withDefaults());
        return http.build();
    }
}
```

---

## 🔁 8. Reverse Flow (Response Path)

When the controller returns a response:

1. The response goes back through **DispatcherServlet**.
    
2. Spring Security filters re-engage to:
    
    - Clean up the `SecurityContext`
        
    - Add security headers (e.g., `X-Frame-Options`, `Cache-Control`)
        
3. The `DelegatingFilterProxy` sends the response back through the Servlet container.
    
4. Finally, the **client/browser** receives the response.
    

---

## ✅ Summary

- `AbstractSecurityWebApplicationInitializer` registers the security filter bridge.
    
- `DelegatingFilterProxy` forwards requests to Spring’s `SecurityFilterChain`.
    
- Spring Security applies all security logic before reaching your controllers.
    
- Spring Boot handles all this automatically behind the scenes.
    

---

### 💡 Tip for Obsidian Users

To visualize this diagram perfectly:

- Use the **Obsidian Mermaid plugin (built-in)**.
    
- Use **Reading Mode** for the best rendering.
    

---

Would you like me to add a **second diagram for the reverse (response) flow** — showing how the response passes back through filters and headers are applied? It pairs nicely below this note for full request–response clarity.