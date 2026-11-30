---
notion_page_id: 3f5db6aa-17a8-8137-b88e-d6657b5713f5
---
Perfect, Nanna. Let’s break this down clearly — I’ll explain **both scenarios step by step** with **all the necessary classes** in a Spring Security setup.

We’ll assume a typical Spring Boot + Spring Security setup.

---

## **Scenario 1: `AppUser` with extra fields**

### Use case

Your user has **extra fields** like `email`, `phoneNumber`, or `active`. You want Spring Security to use these fields but you also need to provide your own implementation of `UserDetails`.

### **Classes You Need**

1. **Entity class**: `AppUser` — implements `UserDetails`
    
2. **Repository**: `AppUserRepository` — fetch users from DB
    
3. **Service**: `AppUserDetailsService` — implements `UserDetailsService`
    
4. **Security configuration**: `SecurityConfig` — configures `SecurityFilterChain`
    

---

### **1. Entity Class**

```java
package com.example.security.model;

import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;
import jakarta.persistence.*;
import java.util.Collection;
import java.util.List;

@Entity
public class AppUser implements UserDetails {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String username;
    private String password;
    private String email;
    private String phoneNumber;
    private boolean active;
    private String role;

    // Getters for custom fields
    public String getEmail() { return email; }
    public String getPhoneNumber() { return phoneNumber; }

    // UserDetails interface methods
    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return List.of(new SimpleGrantedAuthority(role));
    }

    @Override
    public String getPassword() { return password; }

    @Override
    public String getUsername() { return username; }

    @Override
    public boolean isAccountNonExpired() { return true; }

    @Override
    public boolean isAccountNonLocked() { return true; }

    @Override
    public boolean isCredentialsNonExpired() { return true; }

    @Override
    public boolean isEnabled() { return active; }
}
```

---

### **2. Repository**

```java
package com.example.security.repository;

import com.example.security.model.AppUser;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface AppUserRepository extends JpaRepository<AppUser, Long> {
    Optional<AppUser> findByUsername(String username);
}
```

---

### **3. Service**

```java
package com.example.security.service;

import com.example.security.model.AppUser;
import com.example.security.repository.AppUserRepository;
import org.springframework.security.core.userdetails.*;
import org.springframework.stereotype.Service;

@Service
public class AppUserDetailsService implements UserDetailsService {

    private final AppUserRepository repo;

    public AppUserDetailsService(AppUserRepository repo) {
        this.repo = repo;
    }

    @Override
    public UserDetails loadUserByUsername(String username)
            throws UsernameNotFoundException {
        AppUser user = repo.findByUsername(username)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));
        return user; // Return your custom UserDetails
    }
}
```

---

### **4. Security Configuration**

```java
package com.example.security.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
            .formLogin();
        return http.build();
    }
}
```

✅ **Summary**: You implement `UserDetails` because your entity has extra fields. Spring Security will use your `AppUser` directly for authentication.

---

## **Scenario 2: `SimpleAppUser` with only username and password**

### Use case

Your user **only has `username` and `password`**, no extra fields. You can use Spring Security’s **built-in `User` class**, so you don’t need to implement `UserDetails`.

### **Classes You Need**

1. **Repository**: `SimpleUserRepository` (optional if fetching from DB)
    
2. **Service**: `SimpleUserDetailsService` — implements `UserDetailsService`
    
3. **Security configuration**: `SecurityConfig` — configures `SecurityFilterChain`
    

No custom entity is required — you can map directly to Spring Security’s `User`.

---

### **1. Service**

```java
package com.example.security.service;

import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.*;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class SimpleUserDetailsService implements UserDetailsService {

    @Override
    public UserDetails loadUserByUsername(String username)
            throws UsernameNotFoundException {

        // Hardcoded example (replace with DB fetch if needed)
        if (!"nanna".equals(username)) {
            throw new UsernameNotFoundException("User not found");
        }

        return new User(
                "nanna",
                "{noop}password123", // no encoding for simplicity
                List.of(new SimpleGrantedAuthority("ROLE_USER"))
        );
    }
}
```

---

### **2. Security Configuration**

Same as scenario 1:

```java
@Configuration
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
            .formLogin();
        return http.build();
    }
}
```

✅ **Summary**: You **don’t need a custom User class** if only username and password exist — just return Spring’s `User`.

---

### **Comparison Table**

|Aspect|`AppUser` (Extra Fields)|`SimpleAppUser` (Username + Password)|
|---|---|---|
|Entity class|Yes, implements `UserDetails`|No, optional|
|Repository|Yes|Optional|
|UserDetailsService|Returns `AppUser`|Returns Spring `User`|
|SecurityConfig|Same|Same|
|Custom fields|`email`, `phoneNumber`, `active`, etc.|None|

---

If you want, I can now **draw a single Mermaid diagram** showing **both scenarios** in the Spring Security flow so it’s easy to visualize the difference.

Do you want me to do that?
Perfect! Let’s create a **complete working example** for Scenario 2 (**SimpleUser with only username and password**).

Here, even though Spring’s built-in `User` can be used directly, I’ll include a **SimpleUser entity** and **repository** so it works with a database. This is a typical Spring Boot + JPA + Spring Security setup.

---

## **1️⃣ Entity Class: `SimpleUser`**

```java
package com.example.security.model;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class SimpleUser {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(unique = true)
    private String username;

    private String password;

    private String role; // e.g., ROLE_USER
}
```

> Here, the entity only has `username`, `password`, and `role`. No need to implement `UserDetails`.

---

## **2️⃣ Repository: `SimpleUserRepository`**

```java
package com.example.security.repository;

import com.example.security.model.SimpleUser;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface SimpleUserRepository extends JpaRepository<SimpleUser, Long> {

    Optional<SimpleUser> findByUsername(String username);
}
```

---

## **3️⃣ Service: `SimpleUserDetailsService`**

```java
package com.example.security.service;

import com.example.security.model.SimpleUser;
import com.example.security.repository.SimpleUserRepository;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.*;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class SimpleUserDetailsService implements UserDetailsService {

    private final SimpleUserRepository repository;

    public SimpleUserDetailsService(SimpleUserRepository repository) {
        this.repository = repository;
    }

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        SimpleUser simpleUser = repository.findByUsername(username)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));

        // Return Spring Security's built-in User
        return new User(
                simpleUser.getUsername(),
                simpleUser.getPassword(),
                List.of(new SimpleGrantedAuthority(simpleUser.getRole()))
        );
    }
}
```

✅ **Notes:**

- We **wrap our SimpleUser into Spring Security’s User**.
    
- This way, you can use `SimpleUser` in DB, but Spring Security gets a `UserDetails` object.
    

---

## **4️⃣ Security Configuration**

```java
package com.example.security.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
            .formLogin()
            .and()
            .httpBasic(); // optional
        return http.build();
    }
}
```

---

### ✅ Summary

|Class|Purpose|
|---|---|
|`SimpleUser`|JPA entity with only username, password, and role|
|`SimpleUserRepository`|Fetch user from DB|
|`SimpleUserDetailsService`|Loads user from DB, converts to `User` for Spring Security|
|`SecurityConfig`|Configures filter chain, login, and authorization|

---

If you want, I can **draw a simple Mermaid diagram** showing **how the DB `SimpleUser` flows into Spring Security via `UserDetailsService` → User → AuthenticationManager** — Obsidian-compatible.

Do you want me to do that?