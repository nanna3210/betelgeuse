---
notion_page_id: 3f5db6aa-17a8-81e8-96f5-e8a3afb8a99c
---

Good question — let’s break it down clearly 👇

---

### 🧩 The relationship between `UserDetails` and `User` in Spring Security

#### 1. `UserDetails` (Interface)

- It’s **an interface** that defines the **core user information** that Spring Security needs for authentication and authorization.
    
- It has methods like:
    
    ```java
    String getUsername();
    String getPassword();
    Collection<? extends GrantedAuthority> getAuthorities();
    boolean isAccountNonExpired();
    boolean isAccountNonLocked();
    boolean isCredentialsNonExpired();
    boolean isEnabled();
    ```
    
- You must provide an implementation of this interface so Spring Security knows how to get user details from your domain model.
    

---

#### 2. `User` (Concrete class)

- It’s a **built-in implementation** of the `UserDetails` interface, located in:
    
    ```java
    org.springframework.security.core.userdetails.User
    ```
    
- It already provides basic implementations for all `UserDetails` methods.
    

You can use it **directly** if your application’s user data matches its structure:

```java
User user = new User("username", "password", authorities);
```

---

### ✅ Option 1: Implement `UserDetails` yourself

Use this approach when your entity has **custom fields** (like email, phone, or roles table) that don’t fit the built-in `User` model.

```java
@Entity
public class AppUser implements UserDetails {
    private String username;
    private String password;
    private boolean active;
    private String email;
    private String role;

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

### ✅ Option 2: Use `User` (no need to extend it)

If your data already fits `User` (username, password, authorities), you don’t need to extend it — just use it directly inside your `UserDetailsService`:

```java
@Service
public class MyUserDetailsService implements UserDetailsService {
    @Autowired
    private UserRepository repo;

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        AppUser user = repo.findByUsername(username)
                           .orElseThrow(() -> new UsernameNotFoundException("Not found"));
        return new User(user.getUsername(), user.getPassword(),
                        List.of(new SimpleGrantedAuthority(user.getRole())));
    }
}
```

---

### 🚀 Summary Table

|Scenario|Recommendation|
|---|---|
|You need custom fields (e.g., email, status, phone)|**Implement `UserDetails`**|
|You only need username, password, roles|**Use Spring’s built-in `User` class**|
|You’re confused between `extends` and `implements`|**Never extend `User`** — either **implement** `UserDetails` or **use** `User` directly|

---

Would you like me to generate a **diagram (Mermaid format, Obsidian compatible)** showing how `UserDetails`, `User`, and `UserDetailsService` connect in the Spring Security authentication flow?


```mermaid
flowchart TD
    A["User submits login form"] --> B["Authentication Manager"]
    B --> C["UserDetailsService: loadUserByUsername"]
    C --> D["CustomUser extends User"]
    D --> E["Authentication Provider"]
    E --> F["Authentication Success or Failure"]
    F --> G["SecurityContextHolder stores Authentication"]

```

