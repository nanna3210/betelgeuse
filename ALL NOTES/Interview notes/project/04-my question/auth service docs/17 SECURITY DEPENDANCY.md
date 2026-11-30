---
notion_page_id: 3f5db6aa-17a8-8184-85c6-cece18396db2
---
Excellent 👏  
This is an important distinction, especially in your **Clean Architecture auth-service**.

You’re comparing:

```xml
<dependency>
    <groupId>org.springframework.security</groupId>
    <artifactId>spring-security-crypto</artifactId>
</dependency>
```

vs

```xml
<dependency>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-security</artifactId>
</dependency>
```

They are VERY different in scope and impact.

---

# 🧠 Short Answer

|Dependency|What It Gives You|
|---|---|
|`spring-security-crypto`|Only cryptographic utilities (e.g., BCrypt)|
|`spring-boot-starter-security`|Full Spring Security framework (filters, auth, CSRF, etc.)|

Now let’s go deep.

---

# 🔐 1️⃣ `spring-security-crypto`

## 🎯 What It Is

A lightweight module that provides:

- Password hashing (BCrypt)
    
- Secure random generators
    
- Key derivation
    
- Encryption utilities
    

That’s it.

No filters.  
No login system.  
No HTTP security.

---

## 🧰 What You Can Use From It

Example:

```java
PasswordEncoder encoder = new BCryptPasswordEncoder();
String hash = encoder.encode("password");
boolean matches = encoder.matches("password", hash);
```

This works with only:

```xml
spring-security-crypto
```

---

## 🧠 When You Use It

Use it when:

- You are building custom authentication
    
- You only need password hashing
    
- You don’t want full Spring Security auto-config
    
- You want lightweight setup
    

In microservices, sometimes auth-service uses only crypto.

---

# 🛡 2️⃣ `spring-boot-starter-security`

## 🎯 What It Is

This is the full Spring Security starter.

It includes:

- Authentication filters
    
- Authorization filters
    
- SecurityFilterChain
    
- CSRF protection
    
- Session management
    
- Basic auth
    
- Form login
    
- OAuth2 support
    
- PasswordEncoder
    
- And internally includes `spring-security-crypto`
    

So it is MUCH bigger.

---

## 🏗 What Happens When You Add It

Spring Boot auto-configures:

```plaintext
- SecurityFilterChain
- Default login page
- Basic authentication
- CSRF protection
- Session management
```

If you don’t configure anything:

Spring secures all endpoints by default.

---

# 🧠 Architecture Impact

Let’s compare impact.

---

## 🔹 Using Only `spring-security-crypto`

```mermaid
flowchart LR
  Controller --> UseCase
  UseCase --> PasswordEncoder
```

No security filter chain.  
You manually control login.

You validate JWT yourself.

Very explicit control.

---

## 🔹 Using `spring-boot-starter-security`

```mermaid
flowchart TD
  Client --> SecurityFilterChain
  SecurityFilterChain --> Controller
```

Now:

Every request passes through security filters.

Spring Security validates:

- JWT
    
- Authentication
    
- Authorization
    
- CSRF
    

Before controller runs.

---

# 🔥 Major Differences

|Feature|spring-security-crypto|spring-boot-starter-security|
|---|---|---|
|Password hashing|✅|✅|
|Security filters|❌|✅|
|CSRF|❌|✅|
|Session management|❌|✅|
|Authentication manager|❌|✅|
|Authorization rules|❌|✅|
|Default login page|❌|✅|

---

# 🧠 In Your Banking Auth Service

If you're:

- Manually generating JWT
    
- Validating JWT with custom filter
    
- Using Clean Architecture
    

You likely need:

```xml
spring-boot-starter-security
```

Because:

- You need filter chain
    
- You need authentication entry point
    
- You need stateless config
    
- You need JWT filter before controller
    

---

# 🧱 Why Crypto Alone Is Not Enough

If you use only:

```xml
spring-security-crypto
```

You can hash passwords.

But:

- No HTTP security
    
- No filter chain
    
- No authorization
    
- No stateless config
    

It’s just cryptography.

---

# 🔥 Practical Example

## Scenario 1 — Only Crypto

You must manually:

- Check Authorization header
    
- Parse JWT
    
- Validate signature
    
- Set SecurityContext
    

Everything manual.

---

## Scenario 2 — Starter Security

You configure:

```java
@Bean
SecurityFilterChain filterChain(HttpSecurity http) {
    http
      .csrf().disable()
      .sessionManagement().sessionCreationPolicy(STATELESS)
      .authorizeHttpRequests()
          .requestMatchers("/auth/**").permitAll()
          .anyRequest().authenticated();
}
```

Spring handles filter pipeline.

Much cleaner.

---

# 🧠 When To Use Which?

### ✅ Use `spring-boot-starter-security` if:

- You are securing REST APIs
    
- You need JWT validation filter
    
- You need role-based access
    
- You need production-grade security
    

### ✅ Use `spring-security-crypto` only if:

- You just need password hashing
    
- You don’t want HTTP security
    
- It’s a utility module
    

---

# 💎 Important Detail

`spring-boot-starter-security` already includes `spring-security-crypto`.

So you normally don’t need to add crypto separately.

---

# 🎯 Final Mental Model

Think of it like this:

- `spring-security-crypto` = 🔒 Lock
    
- `spring-boot-starter-security` = 🏦 Entire bank security system
    

---

# 🚀 For Your Enterprise Banking App

You should use:

```xml
spring-boot-starter-security
```

Because:

- JWT validation
    
- Authorization
    
- Security filter chain
    
- Stateless architecture
    
- Production-grade security
    

Crypto alone is not enough.

---

If you want next, we can:

- 🔥 Draw full Spring Security filter chain diagram
    
- 🧠 Explain how JWT filter integrates with SecurityContext
    
- ⚡ Explain stateless session configuration
    
- 🏗 Build production-ready security config for your bank
    

Which level do you want to go next?