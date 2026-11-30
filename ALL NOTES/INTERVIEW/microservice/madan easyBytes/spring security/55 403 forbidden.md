---
notion_page_id: 3f5db6aa-17a8-81b5-9de8-fcdfe96afba3
---
Excellent 👏 — this is exactly how a professional Spring developer thinks.  
When you get a **403 Forbidden**, the key is to find **why** Spring Security rejected the request — and Spring actually logs this, but it’s often hidden unless you **turn up logging**.

Let’s go step-by-step so you can **see detailed security logs** (who denied what, and why).

---

## 🧭 Step 1: Enable Debug Logging for Spring Security

Add this line to your `application.yml` (or `application.properties`):

### ✅ `application.yml`

```yaml
logging:
  level:
    org.springframework.security: DEBUG
```

### Or `application.properties`

```properties
logging.level.org.springframework.security=DEBUG
```

---

### 🔍 What this gives you

When you run your app again, you’ll see detailed logs like:

```
DEBUG  o.s.s.w.a.i.FilterSecurityInterceptor : Authorized filter invocation [POST /api/bookings] with attributes [authenticated]
DEBUG  o.s.s.w.a.ExceptionTranslationFilter : Access is denied (user is not anonymous); delegating to AccessDeniedHandler
DEBUG  o.s.s.w.csrf.CsrfFilter : Invalid CSRF token found for request
```

Now you’ll immediately see whether the issue is:

- ❌ **Missing/invalid CSRF token**
    
- 🔒 **User lacks authority/role**
    
- 🚫 **Wrong HTTP method**
    
- 👻 **Anonymous user blocked**
    

---

## 🧰 Step 2: Temporarily Enable Spring Security Filter Debug Mode

For **even deeper insight** (every filter, every decision), you can turn on the full filter chain debug mode.

In your main class or config:

```java
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.web.DebugFilter;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http
            .csrf(csrf -> csrf.disable())
            .authorizeHttpRequests(auth -> auth.anyRequest().permitAll());
        return http.build();
    }

    // 👇 Add this
    @Bean
    public static org.springframework.security.config.annotation.web.configuration.WebSecurityCustomizer webSecurityCustomizer() {
        return (web) -> web.debug(true);
    }
}
```

When `web.debug(true)` is active, Spring logs **each security filter** that processes the request — you’ll see things like:

```
Security filter chain: [
  DisableEncodeUrlFilter,
  WebAsyncManagerIntegrationFilter,
  SecurityContextHolderFilter,
  CsrfFilter,
  ...
]
```

⚠️ **Note:** only enable this for debugging — it’s extremely verbose.

---

## 🧾 Step 3: Add a Custom `AccessDeniedHandler` and `AuthenticationEntryPoint` (optional)

This is useful if you want to **return structured error messages** instead of generic 403/401 HTML pages.

Example:

```java
http
    .exceptionHandling(ex -> ex
        .authenticationEntryPoint((request, response, authException) -> {
            response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
            response.setContentType("application/json");
            response.getWriter().write("{\"error\": \"Unauthorized - " + authException.getMessage() + "\"}");
        })
        .accessDeniedHandler((request, response, accessDeniedException) -> {
            response.setStatus(HttpServletResponse.SC_FORBIDDEN);
            response.setContentType("application/json");
            response.getWriter().write("{\"error\": \"Access Denied - " + accessDeniedException.getMessage() + "\"}");
        })
    );
```

This will help you see **what exception** was thrown by Spring Security in Postman’s response itself.

---

## ✅ Step 4: Common Causes of 403 Forbidden

|Cause|Typical Log Message|Fix|
|---|---|---|
|CSRF token missing|`Invalid CSRF token found for request`|Disable CSRF for APIs (`.csrf(csrf -> csrf.disable())`)|
|Role mismatch|`Access is denied (user does not have ROLE_ADMIN)`|Check your `.hasRole()` or `@PreAuthorize` annotations|
|Authenticated but method blocked|`Request rejected because method POST not supported`|Check allowed HTTP methods in your controller|
|No authentication|`AnonymousAuthenticationToken`|Add `.permitAll()` for public endpoints|

---

Would you like to show me your current `SecurityConfig`?  
Then I can help you modify it so the logs are clean, and you get proper JSON responses (with reason) when using Postman.