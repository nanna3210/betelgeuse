---
notion_page_id: 3f5db6aa-17a8-813e-997e-f474dd381f97
---
Ah! You’re asking about using **`@PreAuthorize`** with an **ID attribute** (like checking if a user can only access their own data) — excellent question, Nanna 👏

Let’s go through this clearly and practically.

---

## 🎯 Goal

You want to **restrict access to a resource** based on an **ID parameter** — for example:

> A user should only view or update their own profile if the `id` in the URL matches their logged-in user ID.

This is exactly what `@PreAuthorize` with **SpEL (Spring Expression Language)** is great for.

---

## 🧩 Example — Using `@PreAuthorize` with `id` Attribute

### ✅ Step 1 — Security Setup

(same `SecurityConfig.java` as before)

```java
@Configuration
@EnableMethodSecurity(prePostEnabled = true)
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http.csrf(csrf -> csrf.disable())
            .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
            .formLogin(form -> form.permitAll());
        return http.build();
    }

    @Bean
    public UserDetailsService userDetailsService() {
        UserDetails user1 = User.builder()
                .username("nanna")
                .password("{noop}nanna123")
                .authorities("ROLE_USER")
                .build();

        UserDetails user2 = User.builder()
                .username("arya")
                .password("{noop}arya123")
                .authorities("ROLE_USER")
                .build();

        return new InMemoryUserDetailsManager(user1, user2);
    }
}
```

---

### ✅ Step 2 — Service Layer

Let’s assume we have a service that fetches user info:

```java
package com.example.roleauthoritydemo.service;

import org.springframework.stereotype.Service;

@Service
public class UserService {

    public String getUserData(Long id) {
        // In a real app you’d fetch from DB
        return "User Data for ID " + id;
    }
}
```

---

### ✅ Step 3 — Controller Layer

Now we protect the endpoint using **@PreAuthorize with id**:

```java
package com.example.roleauthoritydemo.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.core.Authentication;
import com.example.roleauthoritydemo.service.UserService;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;
    public UserController(UserService userService) {
        this.userService = userService;
    }

    // 👇 Using 'id' parameter in the security expression
    @GetMapping("/{id}")
    @PreAuthorize("#id == authentication.principal.username or hasRole('ADMIN')")
    public String getUser(@PathVariable String id, Authentication authentication) {
        return "Access granted to user: " + id + " | Authenticated as: " + authentication.getName();
    }
}
```

---

## 🧠 How it works

|Part|Meaning|
|---|---|
|`#id`|Refers to the **method argument** — the `id` path variable.|
|`authentication.principal.username`|The **currently logged-in user’s username**.|
|`hasRole('ADMIN')`|Allows admin users to bypass the ID check.|
|Expression: `#id == authentication.principal.username`|Grants access only if the user’s username matches the requested ID.|

---

### 🔍 Example Scenarios

|Logged-in User|URL|Access|Reason|
|---|---|---|---|
|`nanna`|`/api/users/nanna`|✅|ID matches username|
|`nanna`|`/api/users/arya`|❌|ID doesn’t match|
|`admin`|`/api/users/arya`|✅|Has `ROLE_ADMIN`|

---

## ⚡ Advanced Use Case: Checking by Database ID

If your entity uses a **numeric user ID** in DB (e.g. `1`, `2`, `3`), you can do this:

```java
@PreAuthorize("#id == principal.id or hasRole('ADMIN')")
```

👉 For this to work, you must have a custom `UserDetails` implementation where you expose the user’s database `id` as a field (e.g., in `CustomUserDetails`).

---

## 🔐 Summary

|Feature|Description|
|---|---|
|`#id`|Refers to a method parameter|
|`authentication` / `principal`|Refers to the logged-in user’s data|
|`@PreAuthorize`|Checks access **before** method execution|
|Use case|Restrict access to resources owned by the authenticated user|
|Combine with|`hasRole()`, `hasAuthority()`, `and`, `or` for complex logic|

---

Would you like me to show you the version where the **user has a numeric database ID**, and we implement a **CustomUserDetails** class that makes this `#id == principal.id` comparison work?