---
notion_page_id: 3f5db6aa-17a8-81d4-82c7-e601ccfebc48
---
Perfect 👊  
You asked for the **correct order to learn** — not random jumping.

Here is the proper progression:

You already understand:

- Filters
    
- Order
    
- ThreadLocal
    
- Manual SecurityContext
    

So now the next **correct logical step** is:

> 🔥 Understand the REAL Spring Security Authentication model  
> Before touching JWT.

Because JWT is just one way to authenticate.

---

# 🧠 What We Learn Next

We will now understand:

1. What is `Authentication`
    
2. What is `Principal`
    
3. What are `GrantedAuthority`
    
4. What is `SecurityContextHolder`
    
5. How Spring stores user per request
    
6. How controller reads authenticated user
    

This is the foundation.

JWT comes after this.

---

# 🧱 Big Picture Architecture

```mermaid
flowchart TD
    Request --> Filter
    Filter --> AuthenticationObject
    AuthenticationObject --> SecurityContext
    SecurityContext --> Authorization
    Authorization --> Controller
```

Everything revolves around:

👉 `Authentication`

---

# 🧠 Step 1 — What Is Authentication?

In Spring Security:

```java
public interface Authentication extends Principal
```

It represents:

> The currently authenticated user.

It contains:

- Principal (who you are)
    
- Credentials (password or token)
    
- Authorities (roles/permissions)
    
- Authenticated flag
    

---

# 🧩 Core Implementation: UsernamePasswordAuthenticationToken

This is the most common implementation.

```java
UsernamePasswordAuthenticationToken
```

It is used for:

- Login
    
- JWT authentication
    
- Custom authentication
    

---

# 🧠 Anatomy of Authentication Object

```mermaid
classDiagram
    class Authentication {
        +Object getPrincipal()
        +Object getCredentials()
        +Collection getAuthorities()
        +boolean isAuthenticated()
    }

    class UsernamePasswordAuthenticationToken

    Authentication <|-- UsernamePasswordAuthenticationToken
```

---

# 🧠 What Is Principal?

Principal = Identity

Usually:

- username
    
- or UserDetails object
    
- or userId
    

Example:

```java
authentication.getPrincipal()
```

---

# 🧠 What Are Authorities?

Authorities represent:

- Roles
    
- Permissions
    

Example:

```java
ROLE_ADMIN
ROLE_USER
```

Spring checks these during authorization.

---

# 🧠 What Is SecurityContextHolder?

This is the REAL thing:

```java
SecurityContextHolder.getContext().getAuthentication();
```

It stores authentication using:

👉 ThreadLocal

Exactly like we simulated earlier.

---

# 🧪 Let’s Test It in Real Spring Security

Add dependency:

```xml
<artifactId>spring-boot-starter-security</artifactId>
```

Create minimal config:

```java
@Bean
SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
    http
        .csrf(csrf -> csrf.disable())
        .authorizeHttpRequests(auth -> auth
            .anyRequest().authenticated()
        )
        .httpBasic(Customizer.withDefaults());

    return http.build();
}
```

Now test:

```http
GET /hello
```

Spring forces authentication.

---

# 🧠 Modify Controller

```java
@GetMapping("/hello")
public String hello(Authentication authentication) {
    return "Hello " + authentication.getName();
}
```

Spring automatically injects:

👉 The Authentication object.

That comes from SecurityContextHolder.

---

# 🏗 Flow Now Looks Like This

```mermaid
sequenceDiagram
    participant Client
    participant SecurityFilter
    participant AuthenticationManager
    participant SecurityContext
    participant Controller

    Client->>SecurityFilter: Request
    SecurityFilter->>AuthenticationManager: Authenticate
    AuthenticationManager->>SecurityContext: Store Authentication
    SecurityContext->>Controller: Inject Authentication
```

---

# 🧠 Important Realization

Your controller never:

- Parses token
    
- Validates password
    
- Checks header
    

All handled by filters.

Controller just receives:

```java
Authentication authentication
```

---

# 🔥 Now You’re Ready for JWT

Because now you understand:

- What Authentication object is
    
- What SecurityContextHolder does
    
- Why filter must set authentication
    
- How controller reads it
    

JWT filter’s job is simply:

> Create Authentication object from JWT  
> Put it into SecurityContextHolder

That’s it.

---

# 🎯 Correct Learning Path Summary

You have completed:

✅ Filter basics  
✅ Multiple filter order  
✅ Manual SecurityContext simulation

Now we’re completing:

✅ Real Authentication object  
✅ Real SecurityContextHolder

Next step:

👉 Implement real JWT filter  
👉 Inject Authentication manually  
👉 Disable sessions (stateless)

That will connect everything.

---

# 🚀 Ready?

Next we build:

> A minimal real JWT authentication filter  
> Connected to real Spring Security.

Say:

👉 “Build JWT filter step-by-step”

And we go deep.