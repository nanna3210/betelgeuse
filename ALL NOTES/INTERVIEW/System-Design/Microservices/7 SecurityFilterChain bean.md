---
notion_page_id: 3f5db6aa-17a8-8115-b401-dc2269a7fa8d
---
Great question 👍

When we create a `SecurityFilterChain` bean in Spring Security, we usually do something like:

```java
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
    http
        .authorizeHttpRequests(auth -> auth
            .anyRequest().authenticated()
        )
        .formLogin(withDefaults());

    return http.build();
}
```

Now the question is **why does the method take `HttpSecurity`?**

---

### 🔑 Reason

- `HttpSecurity` is a **builder class** that Spring Security provides to configure the **security filter chain**.
    
- It gives a **fluent API** for defining:
    
    - authentication mechanisms (form login, basic auth, JWT, OAuth2, etc.)
        
    - authorization rules (who can access which endpoints)
        
    - CSRF, CORS, session management
        
    - exception handling
        
    - custom filters
        
- Behind the scenes:
    
    - Spring Boot **auto-configures an `HttpSecurity` object**.
        
    - When you declare a `SecurityFilterChain` bean, Spring passes this `HttpSecurity` object into your method.
        
    - You use it to define the **rules and filters** you want.
        
    - Finally, when you call `http.build()`, it **creates a `SecurityFilterChain`** that Spring Security registers in the filter infrastructure.
        

---

### 🛠️ Flow

1. Spring Boot prepares a **default `HttpSecurity`** instance.
    
2. Your `@Bean SecurityFilterChain` method receives it.
    
3. You customize it (via DSL).
    
4. Call `build()` → returns a fully configured **`SecurityFilterChain`** object.
    
5. Spring Security wires this filter chain into the servlet filter mechanism (`DelegatingFilterProxy`).
    

---

### 🔄 Analogy

Think of `HttpSecurity` as a **menu card** 📝.

- You don’t directly cook (filters).
    
- Instead, you **order from the menu** (`http.formLogin()`, `http.authorizeHttpRequests()`, etc.).
    
- At the end, `http.build()` is the **kitchen preparing the final dish** → the actual `SecurityFilterChain`.
    

---

👉 Would you like me to **draw a mermaid diagram** showing how `HttpSecurity` flows into the final `SecurityFilterChain` and then into the `Servlet FilterChain`?
Perfect 🚀 Let’s draw this out with **Mermaid** to make the flow clear:

```mermaid
flowchart TD
    A[Spring Boot Auto-config] --> B[HttpSecurity Object]
    B --> C[Configure Security Rules]
    C --> D[SecurityFilterChain Bean - built with http.build]
    D --> E[DelegatingFilterProxy]
    E --> F[Spring Security Filters]
    F --> G[Servlet FilterChain]
    G --> H[DispatcherServlet -> Controller]


```

---

### 🔎 Explanation of the Diagram:

1. **Spring Boot Auto-config**: Spring creates a default `HttpSecurity`.
    
2. **HttpSecurity Object**: Passed into your `SecurityFilterChain` bean method.
    
3. **Configure Security Rules**: You customize authentication, authorization, CSRF, CORS, etc.
    
4. **http.build()**: Produces the actual `SecurityFilterChain`.
    
5. **DelegatingFilterProxy**: Spring Security’s main entry point (registered with servlet container).
    
6. **Spring Security Filters**: Like `UsernamePasswordAuthenticationFilter`, `ExceptionTranslationFilter`, etc.
    
7. **Servlet FilterChain**: Combines security filters + other servlet filters.
    
8. **DispatcherServlet -> Controller**: Finally, request reaches your controller if authorized.
    

---

👉 Do you also want me to **list the main filters in the `SecurityFilterChain`** in their actual execution order (so you can connect them to this flow)?