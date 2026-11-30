---
notion_page_id: 3f5db6aa-17a8-81c4-88f7-f2df404c3460
---
Excellent question 👍 — and this is something that confuses a lot of developers when switching to **Spring Security 5.7+ (Spring Boot 3+)**, because the old `WebSecurityConfigurerAdapter` class was removed.

Let’s break it down **step by step**, super simply 👇

---

## 🧩 1. What is the `AuthenticationManager`?

- It’s the **core component** in Spring Security that performs **authentication** (login verification).
    
- When you call `authenticationManager.authenticate(authentication)`, it checks:
    
    - Username & password
        
    - Which `AuthenticationProvider` to use (like `DaoAuthenticationProvider`)
        
    - Whether the credentials are valid
        

✅ If valid → returns an `Authentication` object with user details  
❌ If invalid → throws `BadCredentialsException`

---

## ⚙️ 2. Why you now define it as a `@Bean`

Before (Spring Security < 5.7), you got it automatically from `WebSecurityConfigurerAdapter` using:

```java
@Override
protected AuthenticationManager authenticationManager() throws Exception {
    return super.authenticationManager();
}
```

But in **Spring Boot 3 / Spring Security 6**, `WebSecurityConfigurerAdapter` is **removed**, so you need another way to get the `AuthenticationManager`.

That’s where this bean comes in 👇

```java
@Bean
public AuthenticationManager authenticationManager(AuthenticationConfiguration config) throws Exception {
    return config.getAuthenticationManager();
}
```

---

## 🧠 3. What this code does

- Spring already builds an `AuthenticationConfiguration` object behind the scenes.
    
- That object **knows** how to create the `AuthenticationManager` based on:
    
    - Your `UserDetailsService`
        
    - Your `PasswordEncoder`
        
    - Your `AuthenticationProvider` beans
        

✅ So by calling `config.getAuthenticationManager()`, you’re just **exposing** that built-in AuthenticationManager as a bean — so you can **inject** it wherever you need.

---

## 📦 4. When you need it

You need this bean if:

- You have a **custom login endpoint** (e.g. `POST /login`) in a REST API.
    
- You want to manually call `authenticationManager.authenticate(...)` to verify username/password in your controller or service.
    

Example:

```java
@RestController
@RequiredArgsConstructor
public class AuthController {
    private final AuthenticationManager authenticationManager;

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody AuthRequest req) {
        Authentication auth = authenticationManager.authenticate(
            new UsernamePasswordAuthenticationToken(req.getUsername(), req.getPassword())
        );
        return ResponseEntity.ok("Login success for " + auth.getName());
    }
}
```

Without that bean, Spring won’t know where to get the `AuthenticationManager`, and you’ll get a `NoSuchBeanDefinitionException`.

---

## 🧾 5. When you **don’t** need it

If you rely only on **Spring Security’s default form login** or **Basic Auth**, you don’t have to define this bean manually — Spring Security sets it up internally.

You only define it when:

- You’re building **stateless REST login endpoints**
    
- You’re manually using `AuthenticationManager` in your code
    

---

✅ **In short:**

> You create that `AuthenticationManager` bean so that you can **inject and use Spring Security’s authentication logic manually** (especially in REST APIs), since the old `WebSecurityConfigurerAdapter` no longer exists.

---

Would you like me to show a **complete working example** of how this bean fits in a `SecurityConfig` + `AuthController` class (modern style for Spring Boot 3)?