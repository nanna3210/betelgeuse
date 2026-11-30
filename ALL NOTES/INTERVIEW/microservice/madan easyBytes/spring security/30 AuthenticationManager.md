---
notion_page_id: 3f5db6aa-17a8-8191-82c7-d97fd61cdfd5
---
Not exactly “true or false”—`AuthenticationManager` in Spring Security doesn’t return a boolean. Let me explain carefully.

---

## **1️⃣ What `AuthenticationManager` does**

- **Interface:** `org.springframework.security.authentication.AuthenticationManager`
    
- **Method:**
    

```java
Authentication authenticate(Authentication authentication) throws AuthenticationException;
```

- **Input:** an **Authentication object** (like `UsernamePasswordAuthenticationToken`) containing credentials (username/password).
    
- **Output:** a **fully authenticated `Authentication` object** if authentication succeeds.
    
- **Throws Exception:** `AuthenticationException` if authentication fails.
    

So it **either returns a valid Authentication object OR throws an exception**, it does **not return true/false**.

---

## **2️⃣ Typical Flow**

1. `UsernamePasswordAuthenticationFilter` calls:
    

```java
Authentication result = authenticationManager.authenticate(authRequest);
```

2. `AuthenticationManager` delegates to **providers** (e.g., `DaoAuthenticationProvider`)
    
3. `DaoAuthenticationProvider` does:
    
    - Loads user via `UserDetailsService`
        
    - Checks password via `PasswordEncoder.matches(raw, encoded)`
        
    - If password matches → returns authenticated `Authentication` object
        
    - If password doesn’t match → throws `BadCredentialsException`
        

---

## **3️⃣ Example**

```java
UsernamePasswordAuthenticationToken token =
    new UsernamePasswordAuthenticationToken(username, password);

try {
    Authentication authResult = authenticationManager.authenticate(token);
    // If we reach here, authentication succeeded
    System.out.println("Authenticated user: " + authResult.getName());
} catch (AuthenticationException ex) {
    // Authentication failed
    System.out.println("Authentication failed: " + ex.getMessage());
}
```

- **Success:** `authResult.isAuthenticated()` is `true`
    
- **Failure:** exception is thrown
    

---

### ✅ Key Point

- `AuthenticationManager` **does not return true/false**
    
- It **returns an authenticated `Authentication` object** on success
    
- It **throws an exception** on failure
    

So the “check” is **exception-based**, not boolean.

---

If you want, I can make a **diagram showing `UsernamePasswordAuthenticationFilter` → `AuthenticationManager` → `UserDetailsService` → success/failure flow**—so it’s crystal clear how authentication is actually validated.

Do you want me to make that diagram?