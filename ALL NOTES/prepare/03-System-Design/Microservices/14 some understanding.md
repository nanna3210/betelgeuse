---
notion_page_id: 3f5db6aa-17a8-81e5-950a-d9531c575fad
---
Absolutely, Nanna! Let’s break down **all the key Spring Security interfaces and classes** in the authentication and authorization flow, **which implementations are used by default**, **who creates objects**, and **what methods are used**. I’ll go step by step.

---

# 🔑 1. **`UserDetails` Interface**

- **Purpose:** Represents a user in Spring Security.
    
- **Methods:**
    
    ```java
    String getUsername();
    String getPassword();
    Collection<? extends GrantedAuthority> getAuthorities();
    boolean isAccountNonExpired();
    boolean isAccountNonLocked();
    boolean isCredentialsNonExpired();
    boolean isEnabled();
    ```
    
- **Default implementation:** `org.springframework.security.core.userdetails.User`
    
    - Built via `User.builder()`.
        
    - Example:
        
        ```java
        UserDetails user = User.builder()
                               .username("nanna")
                               .password("{noop}password")
                               .roles("ADMIN")
                               .build();
        ```
        
- **Object creation:** Usually created manually for **in-memory authentication**, or returned from `UserDetailsService`.
    

---

# 🔑 2. **`GrantedAuthority` Interface**

- **Purpose:** Represents a permission or role assigned to a user.
    
- **Method:**
    
    ```java
    String getAuthority();
    ```
    
- **Default implementation:** `SimpleGrantedAuthority`
    
    ```java
    new SimpleGrantedAuthority("ROLE_ADMIN")
    ```
    
- **Object creation:** Spring Security creates objects when you build `UserDetails` or fetch from DB.
    

---

# 🔑 3. **`UserDetailsService` Interface**

- **Purpose:** Loads user-specific data for authentication.
    
- **Method:**
    
    ```java
    UserDetails loadUserByUsername(String username) throws UsernameNotFoundException;
    ```
    
- **Default implementation:** None automatically.
    
    - **InMemoryUserDetailsManager** implements it for **in-memory users**.
        
    - **JdbcUserDetailsManager** implements it for **DB-based users**.
        
- **Object creation:** You define a `@Service` implementing this interface OR use Spring-provided managers.
    

---

# 🔑 4. **`UserDetailsManager` Interface**

- **Purpose:** Extends `UserDetailsService` and adds **CRUD operations** for users.
    
- **Methods:**
    
    ```java
    void createUser(UserDetails user);
    void updateUser(UserDetails user);
    void deleteUser(String username);
    boolean userExists(String username);
    ```
    
- **Default implementation:**
    
    - `InMemoryUserDetailsManager` (in-memory)
        
    - `JdbcUserDetailsManager` (DB-backed)
        
- **Object creation:** Spring creates if you define a bean like:
    
    ```java
    @Bean
    public InMemoryUserDetailsManager userDetailsManager() {
        return new InMemoryUserDetailsManager(user1, user2);
    }
    ```
    

---

# 🔑 5. **`Authentication` Interface**

- **Purpose:** Represents the **authentication token** after login.
    
- **Methods:**
    
    ```java
    Collection<? extends GrantedAuthority> getAuthorities();
    Object getCredentials();
    Object getDetails();
    Object getPrincipal();
    boolean isAuthenticated();
    void setAuthenticated(boolean isAuthenticated);
    ```
    
- **Default implementations:**
    
    - `UsernamePasswordAuthenticationToken` → used for username/password authentication.
        
    - `JwtAuthenticationToken` → for JWT authentication.
        
- **Object creation:**
    
    - Spring Security creates internally during authentication.
        

---

# 🔑 6. **`AuthenticationManager` Interface**

- **Purpose:** Validates an `Authentication` request.
    
- **Method:**
    
    ```java
    Authentication authenticate(Authentication authentication) throws AuthenticationException;
    ```
    
- **Default implementation:**
    
    - `ProviderManager` → delegates to a list of `AuthenticationProvider`s.
        
- **Object creation:**
    
    - Spring Boot auto-configures a default `AuthenticationManager` if you provide a `UserDetailsService` or custom configuration.
        

---

# 🔑 7. **`AuthenticationProvider` Interface**

- **Purpose:** Handles actual authentication logic.
    
- **Method:**
    
    ```java
    Authentication authenticate(Authentication authentication) throws AuthenticationException;
    boolean supports(Class<?> authentication);
    ```
    
- **Default implementation:**
    
    - `DaoAuthenticationProvider` → uses `UserDetailsService` + `PasswordEncoder`.
        
    - Can also implement custom provider for OAuth2, JWT, LDAP, etc.
        
- **Object creation:** Spring Boot creates `DaoAuthenticationProvider` automatically if you define `UserDetailsService`.
    

---

# 🔑 8. **`PasswordEncoder` Interface**

- **Purpose:** Encode and verify passwords.
    
- **Methods:**
    
    ```java
    String encode(CharSequence rawPassword);
    boolean matches(CharSequence rawPassword, String encodedPassword);
    ```
    
- **Default implementations:**
    
    - `BCryptPasswordEncoder` → recommended default.
        
    - `NoOpPasswordEncoder` → for testing only.
        
- **Object creation:** You define as a `@Bean`:
    
    ```java
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
    ```
    

---

# 🔑 9. **`SecurityFilterChain` / `HttpSecurity`**

- **Purpose:** Configure the chain of filters that intercept requests.
    
- **Object creation:**
    
    - You define a `SecurityFilterChain` bean. Spring registers it automatically.
        
    - Internally builds filters like `UsernamePasswordAuthenticationFilter`, `CsrfFilter`, `ExceptionTranslationFilter`, etc.
        

---

# 🔑 10. **Flow Summary (Who calls what)**

1. **HTTP Request** → intercepted by `SecurityFilterChain`.
    
2. `AuthenticationFilter` → creates `Authentication` object (e.g., `UsernamePasswordAuthenticationToken`).
    
3. `AuthenticationManager` → delegates to `AuthenticationProvider` (usually `DaoAuthenticationProvider`).
    
4. `DaoAuthenticationProvider` → calls `UserDetailsService.loadUserByUsername()`.
    
5. `UserDetailsService` → returns `UserDetails` object.
    
6. `PasswordEncoder.matches()` → verifies password.
    
7. If success → `Authentication` marked authenticated and stored in `SecurityContext`.
    
8. Filters proceed → request reaches controller.
    

---

I can now create a **fully corrected, Obsidian-compatible master Mermaid diagram** showing:

- SecurityFilterChain
    
- HttpSecurity configuration
    
- Authorization rules
    
- AuthenticationManager → AuthenticationProvider → UserDetailsService → UserDetails flow
    

This will be the **ultimate Spring Security reference diagram for microservices**.

Do you want me to create it next?

Perfect, Nanna! Let’s create a **comprehensive Spring Security flow diagram** showing:

- **Interfaces and Classes**
    
- **Methods invoked**
    
- **Authentication and Authorization flow**
    
- Fully **Obsidian-compatible Mermaid diagram**
    

I’ll simplify the labels to avoid parsing errors.

---

```mermaid
flowchart TD
    %% Incoming request
    A[Incoming HTTP Request] --> B[Servlet FilterChain]

    %% Spring Security entry
    B --> C[Delegating Filter Proxy]
    C --> D[Spring Security FilterChain]

    %% Filters in order simplified
    D --> F1[Security Context Persistence Filter]
    D --> F2[Header Writer Filter]
    D --> F3[Cors Filter]
    D --> F4[Csrf Filter]
    D --> F5[Logout Filter]
    D --> F6[Authentication Filter]
    D --> F7[Anonymous Authentication Filter]
    D --> F8[Session Management Filter]
    D --> F9[Exception Translation Filter]
    D --> F10[Filter Security Interceptor]

    %% HttpSecurity configuration
    F10 --> H[HttpSecurity Configuration]
    H --> H1[Authentication Methods]
    H --> H2[Authorization Rules]
    H --> H3[CSRF and CORS]
    H --> H4[Session Management]
    H --> H5[Headers]
    H --> H6[Exception Handling]
    H --> H7[Custom Filters]
    H --> H8[Advanced Integrations]

    %% Authorization rules examples
    H2 --> A1[Lambda DSL Roles]
    H2 --> A2[Ant Pattern Roles]
    H2 --> A3[Regex Matcher Roles]
    H2 --> A4[Method Level Security]
    H2 --> A5[Custom Authorization Manager]

    %% Authentication flow
    F6 --> U[Authentication Manager]
    U --> P[Dao Authentication Provider]
    P --> Q[UserDetailsService Interface]
    Q --> R[UserDetails User Class]
    P --> S[Password Encoder]
    S --> T[Password Match Check]

    %% Authentication outcome
    T --> U1[Authentication Success SecurityContext]
    T --> U2[Authentication Failure Exception]

    %% User management
    Q --> V[UserDetailsManager CRUD]

    %% Roles / Authorities
    R --> W[GrantedAuthority Class]

    %% Controller
    F10 --> Z[Dispatcher Servlet Controller]

```

---

### ✅ Notes:

1. **Interfaces vs Classes**
    
    - `UserDetails`, `UserDetailsService`, `AuthenticationManager`, `PasswordEncoder`, `UserDetailsManager` are **interfaces**.
        
    - `User`, `SimpleGrantedAuthority`, `DaoAuthenticationProvider`, `InMemoryUserDetailsManager`, `JdbcUserDetailsManager` are **classes** implementing those interfaces.
        
2. **Methods Highlighted**
    
    - `UserDetails`: `getUsername()`, `getPassword()`, `getAuthorities()`
        
    - `UserDetailsService`: `loadUserByUsername()`
        
    - `AuthenticationManager`: `authenticate()`
        
    - `DaoAuthenticationProvider`: `authenticate()`
        
    - `PasswordEncoder`: `matches()`
        
    - `UserDetailsManager`: `createUser()`, `updateUser()`, `deleteUser()`
        
    - Authorization rules: `requestMatchers()`, `hasRole()`, `hasAnyRole()`, `access()`, `PreAuthorize()`
        
3. **Flow**
    
    - Request → FilterChain → HttpSecurity → AuthenticationFilter → AuthenticationManager → DaoAuthenticationProvider → UserDetailsService → UserDetails → PasswordEncoder → SecurityContext → Controller
        

---

If you want, I can **also make a “compact study version”** of this diagram with **only the main interfaces and classes + method calls** so it’s **easy to memorize for interviews or quick reference**.

Do you want me to do that next?