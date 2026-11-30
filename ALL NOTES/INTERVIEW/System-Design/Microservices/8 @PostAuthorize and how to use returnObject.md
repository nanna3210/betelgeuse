---
notion_page_id: 3f5db6aa-17a8-814e-ae62-ee021ef789cd
---
Excellent question again, Nanna 👏 — this is an **advanced and powerful** part of Spring Security.  
Let’s go through a **complete and clear tutorial** on `@PostAuthorize` and how to use **`returnObject`** in it.

---

## 🎯 What is `@PostAuthorize`?

`@PostAuthorize` is like the sibling of `@PreAuthorize`.

- **`@PreAuthorize`** → Runs _before_ the method executes.
    
- **`@PostAuthorize`** → Runs _after_ the method executes, meaning you can inspect the **returned object** (via `returnObject`) and decide **whether to allow or deny** access.
    

So with `@PostAuthorize`, Spring first runs your method, then evaluates the security expression on the returned value.

---

## 🧠 Why it’s useful

- When you want to **filter or validate** the result after knowing what’s returned.
    
- Ideal for **resource ownership checks** — e.g., users can only see their own data.
    
- Helps in **read-level security** (not just endpoint-level).
    

---

## 🧩 Example: `@PostAuthorize` with `returnObject`

Let’s build a mini working example.

---

### ⚙️ `SecurityConfig.java`

```java
package com.example.postauthorize.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.provisioning.InMemoryUserDetailsManager;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableMethodSecurity(prePostEnabled = true)
public class SecurityConfig {

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http.csrf(csrf -> csrf.disable())
            .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
            .formLogin(form -> form.permitAll());
        return http.build();
    }

    @Bean
    public UserDetailsService userDetailsService() {
        return new InMemoryUserDetailsManager(
                User.withUsername("nanna")
                        .password("{noop}nanna123")
                        .authorities("ROLE_USER")
                        .build(),
                User.withUsername("arya")
                        .password("{noop}arya123")
                        .authorities("ROLE_USER")
                        .build(),
                User.withUsername("admin")
                        .password("{noop}admin123")
                        .authorities("ROLE_ADMIN")
                        .build()
        );
    }
}
```

---

### 🧩 `User.java`

```java
package com.example.postauthorize.model;

public class User {
    private String username;
    private String data;

    public User(String username, String data) {
        this.username = username;
        this.data = data;
    }

    public String getUsername() {
        return username;
    }

    public String getData() {
        return data;
    }
}
```

---

### 🧠 `UserService.java`

```java
package com.example.postauthorize.service;

import com.example.postauthorize.model.User;
import org.springframework.stereotype.Service;

@Service
public class UserService {

    public User findUser(String username) {
        // Imagine this is fetched from DB
        return new User(username, "Private Data of " + username);
    }
}
```

---

### 🚀 `UserController.java`

```java
package com.example.postauthorize.controller;

import com.example.postauthorize.model.User;
import com.example.postauthorize.service.UserService;
import org.springframework.security.access.prepost.PostAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/users")
public class UserController {

    private final UserService userService;
    public UserController(UserService userService) {
        this.userService = userService;
    }

    // 👇 Using @PostAuthorize to check after method returns
    @GetMapping("/{username}")
    @PostAuthorize("returnObject.username == authentication.name or hasRole('ADMIN')")
    public User getUser(@PathVariable String username) {
        return userService.findUser(username);
    }
}
```

---

## 🧩 How this works

|Step|Description|
|---|---|
|1️⃣|Request `/api/users/{username}`|
|2️⃣|Controller executes `getUser()` and returns a `User` object.|
|3️⃣|Spring Security evaluates:|
|`returnObject.username == authentication.name or hasRole('ADMIN')`||
|4️⃣|If the current user’s name ≠ returned user’s username, access is denied.|

---

## 🔍 Example Scenarios

|Logged-in as|URL|Access|Reason|
|---|---|---|---|
|`nanna`|`/api/users/nanna`|✅|returnObject.username == authentication.name|
|`nanna`|`/api/users/arya`|❌|returnObject.username != authentication.name|
|`admin`|`/api/users/arya`|✅|hasRole('ADMIN')|

---

## ⚡ Key Notes

|Concept|Description|
|---|---|
|`returnObject`|Refers to the object returned by the method.|
|Works only for|**Methods that return a value** (not void).|
|Use cases|Ownership validation, post-processing security checks.|
|Limitation|If method throws exception → `@PostAuthorize` won’t execute.|

---

## 🔐 Summary

✅ `@PostAuthorize` = after method execution  
✅ `returnObject` = inspect returned data  
✅ Use SpEL to match returned field values with `authentication`  
✅ Great for enforcing **fine-grained access** rules on returned results

---

Would you like me to extend this same example with **a list of users** (e.g. filter which users are visible to the current user) using **`@PostFilter`** as well?  
That’s the next step after `@PostAuthorize`.