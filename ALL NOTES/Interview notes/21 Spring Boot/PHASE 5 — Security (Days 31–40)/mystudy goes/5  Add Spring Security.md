Perfect 🔥 Nanna.

Now we enter **real Spring Security** —  
but you already understand the internals 😎

So nothing will feel magical.

---

# 🟢 STEP 4 — Add Spring Security (Observe Default Behavior)

---

## 🛠️ 1️⃣ Add Dependency

If using Maven:

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

Start the application.

---

# 😱 What Just Happened?

Try:

```
http://localhost:8080/hello
```

You will see:

```
401 Unauthorized
```

Or browser login popup.

---

# 🧠 Why?

Because Spring automatically adds:

> A full Security Filter Chain

Let’s understand what got added.

---

# 🔥 Default Spring Security Flow

![Image](https://docs.spring.io/spring-security/reference/_images/servlet/architecture/securityfilterchain.png)

![Image](https://docs.spring.io/spring-security/reference/_images/servlet/architecture/multi-securityfilterchain.png)

![Image](https://cdn.hashnode.com/res/hashnode/image/upload/v1688883135271/c8fe61fe-e7e2-4395-a728-3413906f83ef.png)

![Image](https://velog.velcdn.com/images/dbfla0628/post/c1d3cca5-8b1f-4474-9e91-12604e4708e9/image.png)

---

# 🧠 What Spring Did Automatically

When you added dependency:

Spring registered:

- `SecurityFilterChain`
    
- `UsernamePasswordAuthenticationFilter`
    
- `BasicAuthenticationFilter`
    
- `ExceptionTranslationFilter`
    
- `FilterSecurityInterceptor`
    
- `SecurityContextHolder`
    
- Default user with generated password
    

Check console:

```
Using generated security password: xxxxxxxx
```

---

# 🟢 STEP 5 — Create Custom Security Configuration

We now override default behavior.

Create:

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {

        http
            .csrf(csrf -> csrf.disable())
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/hello").permitAll()
                .anyRequest().authenticated()
            )
            .httpBasic(Customizer.withDefaults());

        return http.build();
    }
}
```

---

# 🧪 Test Again

Now:

```
/hello
```

Works without authentication.

---

# 🧠 What Is Happening Internally?

Let’s simplify:

```text
Client
   ↓
Spring Security Filter Chain
   ↓
Authorization Decision
   ↓
Controller
```

Spring now manages:

- Authentication object
    
- SecurityContextHolder
    
- Access decisions
    
- Exception handling
    

---

# 🟢 STEP 6 — Manually Set Authentication Object (Like We Did Before)

Now we do something powerful.

We insert Authentication manually into Spring’s SecurityContext.

---

## 🔥 Create Custom Filter

```java
@Component
public class CustomAuthFilter extends OncePerRequestFilter {

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain)
            throws ServletException, IOException {

        String authHeader = request.getHeader("Authorization");

        if ("NANNA".equals(authHeader)) {

            List<GrantedAuthority> authorities =
                    List.of(new SimpleGrantedAuthority("ROLE_ADMIN"));

            Authentication authentication =
                    new UsernamePasswordAuthenticationToken(
                            "Nanna",
                            null,
                            authorities
                    );

            SecurityContextHolder.getContext()
                                 .setAuthentication(authentication);
        }

        filterChain.doFilter(request, response);
    }
}
```

---

# 🛠️ Register Filter Before Default Filter

Modify config:

```java
@Bean
public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {

    http
        .csrf(csrf -> csrf.disable())
        .authorizeHttpRequests(auth -> auth
            .requestMatchers("/admin").hasRole("ADMIN")
            .anyRequest().permitAll()
        )
        .addFilterBefore(customAuthFilter, 
                         UsernamePasswordAuthenticationFilter.class);

    return http.build();
}
```

Inject filter via constructor.

---

# 🛠️ Create Admin Endpoint

```java
@GetMapping("/admin")
public String admin() {
    return "Admin Access Granted";
}
```

---

# 🧪 Test

### ❌ Without Header

```
GET /admin
```

→ 403 Forbidden

---

### ✅ With Header

```
Authorization: NANNA
```

→ Admin Access Granted

---

# 🧠 What Just Happened?

You:

- Created Authentication object
    
- Stored it in SecurityContextHolder
    
- Spring used it for authorization
    
- FilterSecurityInterceptor made access decision
    

Exactly like JWT works.

---

# 🔥 Compare With What You Built Earlier

|Manual Version|Spring Version|
|---|---|
|ThreadLocal|SecurityContextHolder|
|UserContext|Authentication|
|AuthFilter|OncePerRequestFilter|
|Manual Role Check|hasRole()|

---

# 🎯 Now You Understand

Spring Security is NOT magic.

It is:

> Filters + ThreadLocal + Access decision manager

---

# 🚀 Next Big Step

Now we go into:

👉 Full JWT Authentication  
👉 Stateless configuration  
👉 Remove sessions completely  
👉 Build production-level security

This is where real backend mastery begins.

---

Ready to build JWT authentication from scratch? 🔥