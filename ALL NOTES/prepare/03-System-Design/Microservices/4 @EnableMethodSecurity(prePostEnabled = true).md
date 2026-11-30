---
notion_page_id: 3f5db6aa-17a8-81d0-8f9d-cc3fe502a201
---
Excellent — you’re asking about a very important annotation in **Spring Security**:  
👉 `@EnableGlobalMethodSecurity(prePostEnabled = true)` (in Spring Boot ≤ 2.x)  
or its newer version in Spring Boot 3.x:  
👉 `@EnableMethodSecurity(prePostEnabled = true)`

Let’s break it down completely. 👇

---

## 🧠 What does `prePostEnabled = true` mean?

When you set

```java
@EnableMethodSecurity(prePostEnabled = true)
```

you’re telling Spring Security to **activate method-level authorization** using the following annotations:

- ✅ `@PreAuthorize`
    
- ✅ `@PostAuthorize`
    
- ✅ `@PreFilter`
    
- ✅ `@PostFilter`
    

These allow you to **write security rules directly on methods**, instead of configuring them only in `SecurityFilterChain`.

---

## 💡 Why do we need it?

Normally, Spring Security controls access using URL patterns like:

```java
http.authorizeHttpRequests(auth -> auth
    .requestMatchers("/admin/**").hasRole("ADMIN")
    .anyRequest().authenticated()
);
```

That works at the **web layer (HTTP request level)**.

But what if you want to secure methods **inside your service layer** or **repository layer**?  
That’s where **method-level security** comes in — enabled by `prePostEnabled = true`.

---

## 🔹 Example

### 1️⃣ Enable it in a configuration class

```java
@Configuration
@EnableMethodSecurity(prePostEnabled = true)  // 👈 enables @PreAuthorize etc.
public class SecurityConfig {
    // your SecurityFilterChain bean etc.
}
```

---

### 2️⃣ Use method-level annotations

#### ✅ `@PreAuthorize`

Runs **before** the method executes.

```java
@PreAuthorize("hasRole('ADMIN')")
public void deleteUser(Long userId) {
    userRepository.deleteById(userId);
}
```

➡ Only users with role `ADMIN` can call this method.

You can also use expressions like:

```java
@PreAuthorize("#id == authentication.principal.id")
public User getUser(Long id) { ... }
```

— checks that the current user’s ID matches the method parameter.

---

#### ✅ `@PostAuthorize`

Runs **after** the method executes — useful when you need to make a decision based on the return value.

```java
@PostAuthorize("returnObject.username == authentication.name")
public User getUser(Long id) {
    return userRepository.findById(id).orElseThrow();
}
```

— allows access only if the returned user belongs to the current logged-in user.

---

#### ✅ `@PreFilter` and `@PostFilter`

Used for filtering collections before or after method execution.

```java
@PreFilter("filterObject.owner == authentication.name")
public void saveAll(List<Document> docs) { ... }

@PostFilter("filterObject.owner == authentication.name")
public List<Document> getAllDocuments() { ... }
```

---

## ⚙️ How it works internally

When `prePostEnabled = true`:

- Spring wraps your beans in **AOP proxies**.
    
- When you call a method annotated with `@PreAuthorize` or `@PostAuthorize`,  
    Spring’s **MethodSecurityInterceptor** intercepts the call.
    
- It evaluates the **Spring Expression Language (SpEL)** condition.
    
- If the condition fails → `AccessDeniedException` is thrown.
    

---

## 🧩 Advantages

✅ Fine-grained control at method level (beyond just URL rules)  
✅ Works for service-layer security (not just controllers)  
✅ Supports dynamic, expression-based access control  
✅ Integrates with authentication object, roles, and custom data

---

## ⚠️ Disadvantages

❌ Adds AOP overhead (slightly slower than plain method calls)  
❌ Can confuse developers if security rules are scattered across services  
❌ Requires clear documentation to maintain consistency

---

## 🧭 Example Summary

```java
@Configuration
@EnableMethodSecurity(prePostEnabled = true)
public class SecurityConfig {}

@Service
public class UserService {
  
  @PreAuthorize("hasRole('ADMIN')")
  public void deleteUser(Long id) { ... }

  @PostAuthorize("returnObject.username == authentication.name")
  public User getUser(Long id) { ... }
}
```

---

### 🧠 TL;DR

|Property|Purpose|
|---|---|
|`prePostEnabled = true`|Enables `@PreAuthorize`, `@PostAuthorize`, `@PreFilter`, `@PostFilter`|
|`@PreAuthorize`|Check permissions before method runs|
|`@PostAuthorize`|Check permissions after method runs|
|`@PreFilter` / `@PostFilter`|Filter input/output collections|

---

Would you like me to show a **real example** using `@PreAuthorize` and `@PostAuthorize` in a **Spring Boot REST API** (like restricting certain endpoints to logged-in users or owners only)?