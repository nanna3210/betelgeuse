---
notion_page_id: 3f5db6aa-17a8-815b-b6b8-cceeb133e265
---
Since we just talked about the **DispatcherServlet**, the **FilterChain** is the perfect next topic. If the DispatcherServlet is the "Manager" of your app, the FilterChain is the **"Security Checkpoint"** you have to pass through before you even get into the building.

In a Spring Boot app (specifically with Spring Security), the FilterChain is a sequence of filters that inspect, modify, or block a request before it reaches your Controller.

---

### How it Works

When an HTTP request comes in from the browser, it doesn't go straight to your code. It travels through a "chain" of small, independent units called **Filters**. Each filter has two choices:

1. **Pass it on:** Call `filterChain.doFilter(request, response)` to send it to the next filter.
    
2. **Block it:** Return an error (like 401 Unauthorized) and stop the chain right there.
    

---

### Why use a FilterChain?

The main reason is **Separation of Concerns**. You don't want your "Home Page" logic to also have to handle "Check if the JWT is valid" or "Is this request from a blocked IP?"

Common filters in the chain include:

- **CorsFilter:** Handles "Cross-Origin Resource Sharing" (so your Angular app can talk to your API).
    
- **CsrfFilter:** Protects against Cross-Site Request Forgery.
    
- **AuthenticationFilter:** Extracts the JWT/Username/Password and checks if they are valid.
    
- **AuthorizationFilter:** Checks if the user has the "ADMIN" or "USER" role.
    

---

### The "Security Filter Chain" vs. "Servlet Filters"

In Spring Boot, you'll hear about two types of filters, but they work together:

1. **Servlet Filters:** These are part of the standard Java Servlet API. They are very basic and run first.
    
2. **DelegatingFilterProxy:** This is a special Servlet Filter that "hands over" the request to the **Spring Security Filter Chain**. This allows Spring to use its powerful Bean system (like your Database-backed UserDetailsService) inside the filter layer.
    

---

### What does the code look like?

In modern Spring Boot, you configure this chain in a `SecurityFilterChain` bean:

Java

```
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
    http
        .csrf(csrf -> csrf.disable()) // Disable CSRF for stateless APIs
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/auth/**").permitAll() // Allow login without token
            .anyRequest().authenticated()           // Everything else needs a token
        )
        .addFilterBefore(new JwtFilter(), UsernamePasswordAuthenticationFilter.class); // Insert your custom JWT filter

    return http.build();
}
```

### The "Onion" Analogy

Think of your application as the center of an onion.

- **Outer layers:** The FilterChain (Security, Logging, Compression).
    
- **Middle layer:** The DispatcherServlet.
    
- **The Core:** Your `@RestController`.
    

A request must "peel" through every layer of the FilterChain to get to the core. On the way back out (the response), it travels through the same filters in **reverse order**.

Would you like to see how to create a **Custom Filter** to log how long every request takes to process?