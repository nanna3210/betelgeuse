---
notion_page_id: 3f5db6aa-17a8-815e-b566-fa6c2d675754
---
Perfect, Nanna! I’ll create a **full Obsidian-ready note** with your `UserEntity`, `CustomUserDetails`, `JpaUserDetailsService`, detailed explanations, and a **Mermaid diagram** showing the flow from database → security → authentication.

Here’s the note:

---

# Spring Security — Custom UserDetails and JPA Integration

## 🗨️ Query

> Explain `CustomUserDetails` and `JpaUserDetailsService` in detail.

---

## 🧩 1. `UserEntity` — Database Model

```java
public class UserEntity {
    @Id
    private String username;
    private String password;
    private String roles; // e.g., "ROLE_USER,ROLE_ADMIN"
    private String email;
    private String fullName;
    private boolean enabled;

    // getters and setters
}
```

- Represents the **user table in the database**.
    
- Stores username, password, roles, email, full name, and enabled status.
    
- Used by JPA repository to query users.
    

---

## 🧩 2. `CustomUserDetails` — Security Adapter

```java
package com.example.myapp.security;

import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.User;
import java.util.Arrays;
import java.util.stream.Collectors;

public class CustomUserDetails extends User {
    private final String email;
    private final String fullName;

    public CustomUserDetails(UserEntity userEntity) {
        super(userEntity.getUsername(), userEntity.getPassword(),
              userEntity.isEnabled(), true, true, true,
              Arrays.stream(userEntity.getRoles().split(","))
                    .map(SimpleGrantedAuthority::new)
                    .collect(Collectors.toList()));
        this.email = userEntity.getEmail();
        this.fullName = userEntity.getFullName();
    }

    public String getEmail() { return email; }
    public String getFullName() { return fullName; }
}
```

**Explanation:**

|Part|Purpose|
|---|---|
|`extends User`|Reuses Spring Security’s implementation of `UserDetails`.|
|`email` / `fullName`|Extra user info beyond username/password/roles.|
|Constructor|Converts `UserEntity` → `CustomUserDetails`.|
|`super(...)`|Provides username, password, enabled status, and authorities to Spring Security.|
|`SimpleGrantedAuthority`|Converts roles string into `GrantedAuthority` objects for Spring Security.|
|Getters|Access extra fields after login.|

**Usage in app:**

```java
CustomUserDetails user = (CustomUserDetails) SecurityContextHolder
    .getContext().getAuthentication().getPrincipal();

String email = user.getEmail();
String fullName = user.getFullName();
```

---

## 🧩 3. `JpaUserDetailsService` — Loading Users from DB

```java
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class JpaUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    public JpaUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String username) 
            throws UsernameNotFoundException {
        UserEntity userEntity = userRepository.findByUsername(username);
        if (userEntity == null) {
            throw new UsernameNotFoundException("User not found: " + username);
        }
        return new CustomUserDetails(userEntity);
    }
}
```

**Explanation:**

|Step|Description|
|---|---|
|Implements `UserDetailsService`|Spring Security interface for loading user info.|
|`loadUserByUsername`|Called automatically during login.|
|`UserRepository`|Fetches `UserEntity` from the database.|
|Throws `UsernameNotFoundException`|Signals login failure if user not found.|
|Returns `CustomUserDetails`|Wraps DB entity for Spring Security to authenticate.|

---

## 🧩 4. Authentication Flow (Mermaid Diagram)

```mermaid
flowchart TD
    A[Login Request] --> B[Spring Security Filter]
    B --> C[JpaUserDetailsService.loadUserByUsername]
    C --> D{User found in DB?}
    D -- No --> E[Throw UsernameNotFoundException]
    D -- Yes --> F[CustomUserDetails created]
    F --> G[Spring Security validates password]
    G --> H{Password match?}
    H -- No --> I[Authentication Failed]
    H -- Yes --> J[Authentication Success]
    J --> K[Store CustomUserDetails in SecurityContext]
    K --> L[User info available in app via SecurityContextHolder]

```

**Explanation:**

1. User sends login request.
    
2. Spring Security filter intercepts and calls `loadUserByUsername()`.
    
3. `JpaUserDetailsService` fetches `UserEntity` from the DB.
    
4. If found, it creates `CustomUserDetails`.
    
5. Spring validates the password and roles.
    
6. On success, `CustomUserDetails` is stored in `SecurityContext`.
    
7. Extra info like `email` and `fullName` is now accessible in your application.
    

---

## 🧩 5. Key Notes

- `UserEntity` = Database model.
    
- `CustomUserDetails` = Security adapter.
    
- `JpaUserDetailsService` = Bridge between DB and Spring Security.
    
- `SimpleGrantedAuthority` = Converts roles string into Spring Security authorities.
    
- After login, `CustomUserDetails` can be retrieved via `SecurityContextHolder` or `@AuthenticationPrincipal`.
    

---

This note is **ready for Obsidian**, fully structured with code blocks, explanations, and Mermaid diagram.

---

If you want, I can also make a **single diagram showing all three classes (`UserEntity` → `CustomUserDetails` → `JpaUserDetailsService`) together with the flow** — this is even easier for visual memory.

Do you want me to create that enhanced diagram?