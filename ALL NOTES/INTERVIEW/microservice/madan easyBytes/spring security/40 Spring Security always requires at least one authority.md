---
notion_page_id: 3f5db6aa-17a8-815f-acad-f1545415946d
---
Ah, got it! If your `SimpleUser` **does not have a `role` field**, it’s still fine — Spring Security **requires at least one `GrantedAuthority`**, but you can assign a default role when you create the `UserDetails` object in your `UserDetailsService`.

Here’s how to modify **Scenario 2**:

---

### **1️⃣ Entity: SimpleUser (no role)**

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

    // No role field
}
```

---

### **2️⃣ UserDetailsService**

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

        // Assign a default role since entity has no role field
        return new User(
                simpleUser.getUsername(),
                simpleUser.getPassword(),
                List.of(new SimpleGrantedAuthority("ROLE_USER")) // default role
        );
    }
}
```

✅ **Notes:**

- Spring Security **always requires at least one authority**, otherwise authorization will fail.
    
- You can hardcode `"ROLE_USER"` as a default for all users, or dynamically generate authorities if needed later.
    
- Everything else stays the same — you don’t need to change the SecurityConfig or repository.
    

---

If you want, I can draw a **small Mermaid diagram** showing **SimpleUser → User → Spring Security** for this no-role scenario. It will be **Obsidian-compatible**.

Do you want me to do that?