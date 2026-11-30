---
notion_page_id: 3f5db6aa-17a8-81cb-bab1-db3987f347ee
---
Excellent question, Nanna 🌟

Let’s break down **`AuthenticationProvider`** in simple, developer-friendly terms 👇

---

## 🔐 What is `AuthenticationProvider`?

In **Spring Security**, `AuthenticationProvider` is the **core interface responsible for authenticating users** —  
it’s the component that **verifies credentials** (like username and password) and tells Spring whether the login is valid.

---

## 🧠 Think of it like this:

When a user tries to log in (via Basic Auth, form login, JWT, etc.) —  
Spring Security receives the credentials → passes them to an `AuthenticationProvider` →  
and the provider **checks** if those credentials are correct.

If valid ✅ → user becomes _authenticated_.  
If invalid ❌ → Spring throws a `BadCredentialsException`.

---

## 🧩 Interface Definition

```java
public interface AuthenticationProvider {
    Authentication authenticate(Authentication authentication) throws AuthenticationException;
    boolean supports(Class<?> authentication);
}
```

### 📘 Methods Explained

1. **`authenticate(Authentication authentication)`**
    
    - Takes an `Authentication` object (which contains credentials like username & password)
        
    - Verifies it (e.g., checks password against the database)
        
    - Returns a fully authenticated `Authentication` object (with user details and authorities)
        
    - Or throws an exception if authentication fails.
        
2. **`supports(Class<?> authentication)`**
    
    - Tells Spring what kind of authentication this provider supports (e.g. `UsernamePasswordAuthenticationToken`).
        

---

## ⚙️ Common Implementations

Spring provides several built-in `AuthenticationProvider`s:

|Provider|Purpose|
|---|---|
|`DaoAuthenticationProvider`|The most common one — checks username & password using a `UserDetailsService`.|
|`JwtAuthenticationProvider`|Used in JWT-based authentication (Spring Security 6+).|
|`LdapAuthenticationProvider`|Used for LDAP-based authentication.|
|`OAuth2LoginAuthenticationProvider`|Used for OAuth2 logins (e.g., Google, GitHub).|

---

## 🧩 Example with `DaoAuthenticationProvider`

If you’re using a `UserDetailsService` (like your `JpaUserDetailsService`), Spring internally uses a `DaoAuthenticationProvider`.

Example:

```java
@Bean
public AuthenticationProvider authenticationProvider() {
    DaoAuthenticationProvider provider = new DaoAuthenticationProvider();
    provider.setUserDetailsService(jpaUserDetailsService);
    provider.setPasswordEncoder(passwordEncoder());
    return provider;
}
```

Then, Spring Security’s authentication manager will use this provider to authenticate users.

---

## 🧱 The Authentication Chain

Spring Security may have **multiple `AuthenticationProvider`s** —  
like layers in a chain.

🧩 The process:

```
AuthenticationManager
    ↓
AuthenticationProvider #1
    ↓ (if not supported)
AuthenticationProvider #2
    ↓
AuthenticationProvider #n
```

The first provider that supports the authentication type will handle it.

---

## 🔎 Summary

|Concept|Description|
|---|---|
|**What it is**|A component that performs authentication (verifies credentials).|
|**Common type**|`DaoAuthenticationProvider` for DB-based logins.|
|**Uses**|Works with `UserDetailsService` to load user data.|
|**Where used**|Inside `AuthenticationManager`.|
|**Key method**|`authenticate()`|

---

Would you like me to show you how **Spring Security internally uses `AuthenticationProvider`** during a login request (a short flow diagram)?