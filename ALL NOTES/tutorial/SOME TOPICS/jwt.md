---
notion_page_id: 3f5db6aa-17a8-817f-b772-f210ed7b655e
---
Let’s break down **JWT authentication in a Spring Boot app** step-by-step—how the token is created the first time, and how it’s validated for every request after that.

---

# 🔐 What is JWT (Quick Recap)

JWT (JSON Web Token) is a **stateless authentication mechanism**.

👉 Instead of storing sessions on the server, the server issues a token, and the client sends it on every request.

---

# 🧠 High-Level Flow

```mermaid
sequenceDiagram
    participant Client
    participant AuthController
    participant AuthService
    participant JWTUtil
    participant SpringSecurityFilter

    Client->>AuthController: POST /login (username, password)
    AuthController->>AuthService: validate user
    AuthService->>JWTUtil: generate token
    JWTUtil-->>Client: JWT token

    Client->>SpringSecurityFilter: Request + JWT
    SpringSecurityFilter->>JWTUtil: validate token
    JWTUtil-->>SpringSecurityFilter: valid/invalid
    SpringSecurityFilter->>Controller: allow/deny
```

---

# 🧩 Step 1: First-Time Login → Token Creation

## 📌 Flow

1. User sends username & password
    
2. Spring Security authenticates
    
3. If valid → generate JWT
    
4. Return token to client
    

---

## 🧪 Code Example

### 🔹 Authentication Controller

```java
@RestController
@RequestMapping("/auth")
public class AuthController {

    @Autowired
    private AuthenticationManager authManager;

    @Autowired
    private JwtUtil jwtUtil;

    @PostMapping("/login")
    public String login(@RequestBody AuthRequest request) {

        Authentication auth = authManager.authenticate(
            new UsernamePasswordAuthenticationToken(
                request.getUsername(),
                request.getPassword()
            )
        );

        if (auth.isAuthenticated()) {
            return jwtUtil.generateToken(request.getUsername());
        } else {
            throw new RuntimeException("Invalid credentials");
        }
    }
}
```

---

### 🔹 JWT Utility (Token Creation)

```java
@Component
public class JwtUtil {

    private final String SECRET = "mysecretkey";

    public String generateToken(String username) {
        return Jwts.builder()
                .setSubject(username)
                .setIssuedAt(new Date())
                .setExpiration(new Date(System.currentTimeMillis() + 1000 * 60 * 60)) // 1 hour
                .signWith(SignatureAlgorithm.HS256, SECRET)
                .compact();
    }
}
```

---

# 🔁 Step 2: Client Stores Token

Client stores token in:

- localStorage (web)
    
- memory / secure storage (mobile)
    

Then sends it in every request:

```
Authorization: Bearer <JWT_TOKEN>
```

---

# 🔍 Step 3: Validating Token for Every Request

This is where **Spring Security Filter** comes in.

---

## 🔹 Custom JWT Filter

```java
@Component
public class JwtFilter extends OncePerRequestFilter {

    @Autowired
    private JwtUtil jwtUtil;

    @Autowired
    private UserDetailsService userDetailsService;

    @Override
    protected void doFilterInternal(HttpServletRequest request,
                                    HttpServletResponse response,
                                    FilterChain filterChain)
                                    throws ServletException, IOException {

        String authHeader = request.getHeader("Authorization");

        String token = null;
        String username = null;

        if (authHeader != null && authHeader.startsWith("Bearer ")) {
            token = authHeader.substring(7);
            username = jwtUtil.extractUsername(token);
        }

        if (username != null && SecurityContextHolder.getContext().getAuthentication() == null) {

            UserDetails userDetails = userDetailsService.loadUserByUsername(username);

            if (jwtUtil.validateToken(token, userDetails)) {

                UsernamePasswordAuthenticationToken authToken =
                        new UsernamePasswordAuthenticationToken(
                                userDetails,
                                null,
                                userDetails.getAuthorities()
                        );

                SecurityContextHolder.getContext().setAuthentication(authToken);
            }
        }

        filterChain.doFilter(request, response);
    }
}
```

---

## 🔹 Token Validation Logic

```java
public String extractUsername(String token) {
    return extractClaims(token).getSubject();
}

public boolean validateToken(String token, UserDetails userDetails) {
    final String username = extractUsername(token);
    return (username.equals(userDetails.getUsername()) && !isTokenExpired(token));
}
```

---

# ⚙️ Step 4: Configure Spring Security

```java
@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Autowired
    private JwtFilter jwtFilter;

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {

        return http
            .csrf().disable()
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/auth/login").permitAll()
                .anyRequest().authenticated()
            )
            .addFilterBefore(jwtFilter, UsernamePasswordAuthenticationFilter.class)
            .build();
    }
}
```

---

# 🔄 Complete Lifecycle

## 🟢 First Request

- User logs in
    
- Server verifies credentials
    
- JWT is created and returned
    

## 🔵 Subsequent Requests

- Client sends JWT
    
- Filter intercepts request
    
- Token is validated
    
- User is authenticated (no DB hit ideally)
    

---

# 🧠 Real-Time Example

Imagine your **booking-service**:

1. User logs in → gets JWT
    
2. Calls `/book-ticket` with token
    
3. Gateway validates token
    
4. Request forwarded to service
    

👉 No session, no repeated login

---

# 💼 Real-Time Use Case (Microservices)

In your architecture:

- API Gateway → validates JWT
    
- Booking Service → trusts gateway
    
- Payment Service → trusts gateway
    

👉 JWT acts like a **passport**

---

# 🎯 Why JWT is Used

|Feature|Benefit|
|---|---|
|Stateless|No session storage|
|Scalable|Works well with microservices|
|Secure|Signed with secret/private key|
|Portable|Can be used across services|

---

# ⚠️ Common Mistakes

- ❌ Storing secret in plain text
    
- ❌ Not setting expiration
    
- ❌ Not validating signature
    
- ❌ Using JWT for logout (JWT is stateless!)
    

---

# 🧪 Interview-Ready Answer

👉  
“JWT authentication in Spring Boot works by generating a signed token after successful login using AuthenticationManager. The token contains claims like username and expiry. For each request, a custom filter intercepts the request, extracts the token, validates it, and sets authentication in the SecurityContext. Since JWT is stateless, no session is stored on the server.”

---

# 🧨 Common & Tricky Interview Questions

### ❓ How is JWT different from session?

- Session → stored in server
    
- JWT → stored in client
    

---

### ❓ How do you logout with JWT?

- You **can’t directly**
    
- Use:
    
    - token blacklist
        
    - short expiry + refresh token
        

---

### ❓ Where should validation happen in microservices?

- API Gateway (recommended)
    

---

### ❓ What if token is stolen?

- Use:
    
    - HTTPS
        
    - short expiry
        
    - refresh tokens
        

---

### ❓ Does JWT hit DB every time?

- ❌ No (only for loading user details optionally)
    

---

# 🚀 If You Want Next

I can show you:

- ✅ JWT + Refresh Token implementation
    
- ✅ JWT in API Gateway + Microservices (your use case)
    
- ✅ JWT + Keycloak integration (enterprise level)
    

Just tell me 👍
Got it — you want a **clear class-by-class + method flow**, including **who calls whom and what each method returns**. Let’s structure this like a real project.

---

# 🧠 🔐 JWT Flow — Classes & Method-Level Breakdown

---

## 🧩 1. Login Flow (Token Creation)

```mermaid
sequenceDiagram
    Controller->>AuthenticationManager: authenticate()
    AuthenticationManager->>UserDetailsService: loadUserByUsername()
    AuthenticationManager-->>Controller: Authentication
    Controller->>JwtService: generateToken()
    JwtService-->>Controller: String (JWT)
    Controller-->>Client: String (JWT)
```

---

## 🧱 Classes & Methods (Login)

### 🔹 1. `AuthController`

```java
@PostMapping("/login")
public ResponseEntity<String> login(@RequestBody AuthRequest request)
```

### 👉 Flow inside:

1. Calls `AuthenticationManager.authenticate(...)`
    
2. If success → calls `jwtService.generateToken(username)`
    
3. Returns token
    

### ✅ Returns:

```java
ResponseEntity<String> // JWT token
```

---

### 🔹 2. `AuthenticationManager` (Spring Security)

```java
Authentication authenticate(Authentication authentication)
```

### 👉 Internally calls:

- `UserDetailsService.loadUserByUsername()`
    

### ✅ Returns:

```java
Authentication // contains authenticated user
```

---

### 🔹 3. `UserDetailsService`

```java
UserDetails loadUserByUsername(String username)
```

### 👉 What it does:

- Fetch user from DB
    

### ✅ Returns:

```java
UserDetails // username, password, roles
```

---

### 🔹 4. `JwtService`

```java
public String generateToken(String username)
```

### 👉 What it does:

- Creates JWT with:
    
    - subject (username)
        
    - issuedAt
        
    - expiration
        
    - signature
        

### ✅ Returns:

```java
String // JWT token
```

---

# 🔁 2. Request Flow (Token Validation)

```mermaid
sequenceDiagram
    Client->>JwtFilter: Request with JWT
    JwtFilter->>JwtService: extractUsername()
    JwtFilter->>UserDetailsService: loadUserByUsername()
    JwtFilter->>JwtService: validateToken()
    JwtFilter->>SecurityContext: setAuthentication()
    JwtFilter->>Controller: forward request
```

---

## 🧱 Classes & Methods (Validation)

---

### 🔹 1. `JwtFilter` (extends OncePerRequestFilter)

```java
protected void doFilterInternal(HttpServletRequest request,
                               HttpServletResponse response,
                               FilterChain filterChain)
```

### 👉 Flow inside:

1. Extract header:
    
    ```java
    String authHeader = request.getHeader("Authorization");
    ```
    
2. Extract token:
    
    ```java
    String token = authHeader.substring(7);
    ```
    
3. Call:
    
    ```java
    jwtService.extractUsername(token)
    ```
    
4. Load user:
    
    ```java
    userDetailsService.loadUserByUsername(username)
    ```
    
5. Validate:
    
    ```java
    jwtService.validateToken(token, userDetails)
    ```
    
6. Set authentication:
    
    ```java
    SecurityContextHolder.getContext().setAuthentication(authToken);
    ```
    
7. Continue:
    
    ```java
    filterChain.doFilter(request, response);
    ```
    

### ✅ Returns:

```java
void (passes request forward)
```

---

### 🔹 2. `JwtService`

#### ✅ Extract Username

```java
public String extractUsername(String token)
```

👉 Internally:

```java
return extractClaims(token).getSubject();
```

### Returns:

```java
String // username
```

---

#### ✅ Validate Token

```java
public boolean validateToken(String token, UserDetails userDetails)
```

### 👉 Checks:

- Username match
    
- Expiry check
    

### Returns:

```java
boolean // true or false
```

---

#### ✅ Extract Claims

```java
public Claims extractClaims(String token)
```

### Returns:

```java
Claims // payload of JWT
```

---

#### ✅ Expiry Check

```java
public boolean isTokenExpired(String token)
```

### Returns:

```java
boolean
```

---

### 🔹 3. `UserDetailsService` (Again)

```java
UserDetails loadUserByUsername(String username)
```

### Returns:

```java
UserDetails
```

---

### 🔹 4. `SecurityContextHolder`

```java
SecurityContextHolder.getContext().setAuthentication(authentication)
```

### 👉 What it does:

- Stores user authentication for current request
    

### Returns:

```java
void
```

---

# 🔄 FULL END-TO-END FLOW (SUPER CLEAR)

---

## 🟢 First Time (Login)

|Step|Class|Method|Returns|
|---|---|---|---|
|1|AuthController|login()|ResponseEntity|
|2|AuthenticationManager|authenticate()|Authentication|
|3|UserDetailsService|loadUserByUsername()|UserDetails|
|4|JwtService|generateToken()|String (JWT)|

---

## 🔵 Every Request After

|Step|Class|Method|Returns|
|---|---|---|---|
|1|JwtFilter|doFilterInternal()|void|
|2|JwtService|extractUsername()|String|
|3|UserDetailsService|loadUserByUsername()|UserDetails|
|4|JwtService|validateToken()|boolean|
|5|SecurityContextHolder|setAuthentication()|void|

---

# 🧠 Mental Model (Very Important)

👉 Think like this:

- `AuthController` → **entry point**
    
- `AuthenticationManager` → **verifies credentials**
    
- `JwtService` → **creates & validates token**
    
- `JwtFilter` → **runs on EVERY request**
    
- `SecurityContext` → **stores logged-in user**
    

---

# 💼 Real Microservice Insight (Your Level 🚀)

In real systems:

- JWT validation usually happens in:
    
    - API Gateway (Spring Cloud Gateway)
        
- Downstream services:
    
    - **DO NOT validate JWT again**
        
    - Trust gateway (or use mTLS)
        

---

# 🎯 Interview One-Liner

👉  
“JWT flow involves authentication via AuthenticationManager, token generation via JwtService, and per-request validation using a OncePerRequestFilter that sets authentication in SecurityContext.”

---

If you want next level (VERY IMPORTANT for your backend career):

👉 I can show:

- 🔥 JWT + Refresh Token (production-grade)
    
- 🔥 Gateway-level JWT validation (Spring Cloud)
    
- 🔥 How Netflix/Banking apps actually implement this
    

Just tell me 👍