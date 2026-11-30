---
notion_page_id: 3f5db6aa-17a8-8116-8a68-d531c91726a7
---
Perfect, Nanna! Let’s deep dive into **different ways to configure `HttpSecurity` for `authorizeHttpRequests`** in Spring Security. This is a critical part of securing endpoints. I’ll also create a **Mermaid diagram compatible with Obsidian**.

---

## 🔑 Ways to Configure `authorizeHttpRequests`

Spring Security 6+ provides multiple **approaches for endpoint authorization**:

---

### 1️⃣ **Using Lambda DSL (Modern way)**

```java
http
    .authorizeHttpRequests(auth -> auth
        .requestMatchers("/admin/**").hasRole("ADMIN")
        .requestMatchers("/user/**").hasAnyRole("USER","ADMIN")
        .anyRequest().authenticated()
    );
```

- **Pros:** Fluent, readable, preferred in Spring Security 6+.
    
- **You can chain multiple matchers and specify roles/authorities.**
    

---

### 2️⃣ **Using Ant Pattern (Legacy but common)**

```java
http
    .authorizeHttpRequests()
    .requestMatchers("/admin/**").hasRole("ADMIN")
    .requestMatchers("/user/**").hasAnyRole("USER","ADMIN")
    .anyRequest().authenticated();
```

- **`/admin/**`** → Matches all URLs under `/admin/`.
    
- Supports wildcards: `*`, `**`, `?`.
    

---

### 3️⃣ **Regex Matchers**

```java
http
    .authorizeHttpRequests(auth -> auth
        .requestMatchers(new RegexRequestMatcher("/api/.*", null)).hasRole("API_USER")
        .anyRequest().denyAll()
    );
```

- Uses regular expressions instead of Ant patterns.
    
- Flexible but slightly more verbose.
    

---

### 4️⃣ **Method-Level Security**

- Instead of URL-based, secure **specific controller methods** using annotations:
    

```java
@RestController
public class UserController {

    @PreAuthorize("hasRole('ADMIN')")
    @GetMapping("/admin/dashboard")
    public String adminDashboard() {
        return "Admin Data";
    }

    @PreAuthorize("hasRole('USER')")
    @GetMapping("/user/profile")
    public String userProfile() {
        return "User Profile";
    }
}
```

- Requires enabling method security:
    

```java
@EnableMethodSecurity
@Configuration
public class MethodSecurityConfig {}
```

- Good for fine-grained access control.
    

---

### 5️⃣ **Custom Authorization Manager**

```java
http
    .authorizeHttpRequests(auth -> auth
        .requestMatchers("/custom/**")
        .access((authentication, context) -> {
            // custom logic
            return new AuthorizationDecision(authentication.isAuthenticated());
        })
    );
```

- You can implement **complex dynamic rules** based on user attributes, JWT claims, request parameters, etc.
    

---

### 📊 Mermaid Diagram (Obsidian-Compatible)

```mermaid
flowchart TD
    A[authorizeHttpRequests] --> B[Lambda DSL]
    A --> C[Ant Pattern]
    A --> D[Regex Matcher]
    A --> E[Method Level Security]
    A --> F[Custom Authorization]

    B --> B1[Admin endpoints require ADMIN role]
    B --> B2[User endpoints require USER or ADMIN role]

    C --> C1[Admin endpoints require ADMIN role]
    C --> C2[User endpoints require USER or ADMIN role]

    D --> D1[Regex based endpoints require API_USER role]

    E --> E1[PreAuthorize ADMIN for controller method]
    E --> E2[PreAuthorize USER for controller method]

    F --> F1[Custom logic for dynamic authorization]

```

---

✅ **Summary:**

- **Lambda DSL** → modern, recommended
    
- **Ant Pattern** → widely used, simple
    
- **Regex Matcher** → flexible, rarely needed
    
- **Method-Level Security** → fine-grained, annotation-based
    
- **Custom Authorization Manager** → dynamic, complex logic
    

---

If you want, I can also create a **complete “HttpSecurity + SecurityFilterChain + authorizeHttpRequests” master diagram** showing **filters, configuration, and authorization rules together** — this is super handy for microservices security reference.

Do you want me to do that next?