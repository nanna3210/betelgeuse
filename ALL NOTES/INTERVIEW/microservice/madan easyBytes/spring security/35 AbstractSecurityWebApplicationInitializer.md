---
notion_page_id: 3f5db6aa-17a8-8124-80ad-d48bc78a57fa
---

Excellent question, Nanna 💡 — this goes right to the **core of how Spring Security integrates into the web application lifecycle**.

Let’s break it down clearly and step by step 👇

---

## 🧩 1. What `AbstractSecurityWebApplicationInitializer` Does

`AbstractSecurityWebApplicationInitializer` is a **convenience base class** provided by Spring Security.  
It’s part of the _Servlet 3.0+ configuration mechanism_ that allows you to register security filters programmatically — **without needing a `web.xml` file**.

When you extend this class, **Spring automatically registers the `DelegatingFilterProxy`** in your servlet container.

That proxy is the key link between:

- the **Servlet container** (Tomcat, Jetty, etc.) and
    
- **Spring Security’s filter chain** (configured in your `SecurityFilterChain` bean).
    

---

## 🔗 2. How It Links to Spring Security

Here’s the step-by-step flow of what happens behind the scenes:

### 🧱 Step 1: You create your security configuration

For example:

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

This defines your **Spring Security filter chain**.

---

### 🧱 Step 2: You register Spring Security with the Servlet container

By extending `AbstractSecurityWebApplicationInitializer`:

```java
public class SecurityInitializer extends AbstractSecurityWebApplicationInitializer {
}
```

✅ This automatically:

- Registers a `DelegatingFilterProxy` named `"springSecurityFilterChain"` with the servlet container.
    
- Ensures that **every HTTP request** passes through this proxy before reaching your controllers.
    

---

### 🧱 Step 3: The `DelegatingFilterProxy` acts as a bridge

The `DelegatingFilterProxy` (which was registered by the initializer) looks up a bean named `springSecurityFilterChain` in the **Spring application context** — this is exactly what your `SecurityConfig` defines when you return the `SecurityFilterChain` bean.

So the flow looks like this:

```
[HTTP Request]
     ↓
Servlet Container
     ↓
DelegatingFilterProxy ("springSecurityFilterChain")
     ↓
Spring Security Filter Chain (SecurityFilterChain)
     ↓
Your Controller
```

---

## ⚙️ 3. Why This Is Important

Without `AbstractSecurityWebApplicationInitializer`, you would have to manually define the `DelegatingFilterProxy` in a `web.xml` like:

```xml
<filter>
    <filter-name>springSecurityFilterChain</filter-name>
    <filter-class>org.springframework.web.filter.DelegatingFilterProxy</filter-class>
</filter>
<filter-mapping>
    <filter-name>springSecurityFilterChain</filter-name>
    <url-pattern>/*</url-pattern>
</filter-mapping>
```

But with Spring Boot or modern Spring, that’s all handled automatically when you extend the initializer.

---

## 🧠 4. In Modern Spring Boot Projects

Spring Boot **automatically registers** the `DelegatingFilterProxy` for you.  
So if you’re using Spring Boot (which you are in your microservices), you **don’t need to extend** `AbstractSecurityWebApplicationInitializer` — Boot’s autoconfiguration takes care of it.

However, if you were building a **pure Spring MVC app** (without Spring Boot), you would explicitly extend it.

---

## ✅ Summary Table

|Role|Class / Component|Responsibility|
|---|---|---|
|Servlet Integration|`AbstractSecurityWebApplicationInitializer`|Registers `DelegatingFilterProxy` with the servlet container|
|Filter Bridge|`DelegatingFilterProxy`|Delegates filtering to Spring-managed `SecurityFilterChain`|
|Security Config|`SecurityConfig` (`@EnableWebSecurity`)|Defines security rules and creates the `springSecurityFilterChain` bean|

---

Would you like me to show a **complete example setup** — one without Spring Boot (manual setup) and one with Spring Boot (auto setup) — to compare how `AbstractSecurityWebApplicationInitializer` fits in both?****