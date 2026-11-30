---
notion_page_id: 3f5db6aa-17a8-81ea-8415-c71909098d01
---
```java
package com.security.nSecurity.config;  
//package com.example.securingrest;  
  
import com.fasterxml.jackson.databind.ObjectMapper;  
import com.security.nSecurity.service.JpaUserDetailsService;  
import org.springframework.context.annotation.Bean;  
import org.springframework.context.annotation.Configuration;  
import org.springframework.http.HttpStatus;  
import org.springframework.security.config.annotation.web.builders.HttpSecurity;  
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;  
import org.springframework.security.core.userdetails.User;  
import org.springframework.security.core.userdetails.UserDetails;  
import org.springframework.security.core.userdetails.UserDetailsService;  
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;  
import org.springframework.security.crypto.password.PasswordEncoder;  
import org.springframework.security.provisioning.InMemoryUserDetailsManager;  
import org.springframework.security.web.SecurityFilterChain;  
import org.springframework.security.web.authentication.logout.HttpStatusReturningLogoutSuccessHandler;  
  
import jakarta.servlet.http.HttpServletResponse;  
import java.util.HashMap;  
import java.util.Map;  
  
@Configuration  
@EnableWebSecurity  
public class SecurityConfig {  
    @Bean  
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {  
       http  
             .authorizeHttpRequests(authz -> authz  
                   .requestMatchers("/login").permitAll()  
                   .requestMatchers("/admin").hasRole("ADMIN")  
                   .requestMatchers("/", "/hello").authenticated()  
                   .anyRequest().denyAll()  
             )  
             .formLogin(form -> form  
                   .loginProcessingUrl("/login")  
                   .permitAll()  
             )  
             .logout(logout -> logout  
                   .logoutUrl("/logout")  
                   .permitAll()  
             )  
             .httpBasic(basic -> basic.disable())  
             .csrf(csrf -> csrf.disable());  
       return http.build();  
    }  
    @Bean  
    public UserDetailsService userDetailsService() {  
       return new JpaUserDetailsService(userRepository); // Inject UserRepository  
    }  
    @Bean  
    public PasswordEncoder passwordEncoder() {  
       return new BCryptPasswordEncoder();  
    }  
}
```

CustomUserDetails
```java
package com.security.nSecurity.entity;  
  
  
import org.springframework.security.core.userdetails.User;  
import org.springframework.security.core.authority.SimpleGrantedAuthority;  
import java.util.Arrays;  
import java.util.Collection;  
import java.util.stream.Collectors;  
  
public class CustomUserDetails  extends User {  
    private final String email;  
    private final String fullName;  
    public CustomUserDetails ( UserEntity userEntity) {  
       super(userEntity.getUsername(), userEntity.getPassword(),  
             userEntity.isEnabled(), true, true, true,  
             Arrays.stream(userEntity.getRoles().split(","))  
                   .map(SimpleGrantedAuthority::new)  
                   .collect( Collectors.toList()));  
       this.email = userEntity.getEmail();  
       this.fullName = userEntity.getFullName();  
    }  
    public String getEmail() {  
       return email;  
    }  
    public String fullName() {  
       return fullName;  
    }  
}
```

JpaUserDetailsService
```java
package com.security.nSecurity.service;  
  
import com.security.nSecurity.entity.CustomUserDetails;  
import com.security.nSecurity.entity.UserEntity;  
import com.security.nSecurity.repo.UserRepository;  
import org.springframework.security.core.userdetails.User;  
import org.springframework.security.core.userdetails.UserDetails;  
import org.springframework.security.core.userdetails.UserDetailsService;  
import org.springframework.security.core.userdetails.UsernameNotFoundException;  
import org.springframework.stereotype.Service;  
  
import java.util.Arrays;  
import java.util.stream.Collectors;  
  
@Service  
public class JpaUserDetailsService implements UserDetailsService {  
    private final UserRepository userRepository;  
    public JpaUserDetailsService(UserRepository userRepository) {  
       this.userRepository = userRepository;  
    }  
    @Override  
    public UserDetails loadUserByUsername ( String username ) throws UsernameNotFoundException {  
       UserEntity userEntity = userRepository.findByUsername(username);  
       if (userEntity == null) {  
          throw new UsernameNotFoundException("User not found: " + username);  
       }       return new CustomUserDetails (userEntity);  
    }  
    }
```

explanation of JpaUserDetailsService 
Excellent, Nanna 👏 — this class is the **core link** between your database and Spring Security’s authentication system.

Let’s break down **exactly what your `JpaUserDetailsService` does**, step by step.

---

## 🧩 Purpose of `JpaUserDetailsService`

It **fetches user details from your database** and converts them into a format that Spring Security understands (`UserDetails`).

Spring Security never talks directly to your database — it always calls a `UserDetailsService` to look up users.

That’s what this class provides.

---

## 🔍 Line-by-Line Explanation

```java
public class JpaUserDetailsService implements UserDetailsService {
```

- `UserDetailsService` is a **Spring Security interface**.
    
- It defines one method:
    
    ```java
    UserDetails loadUserByUsername(String username)
    ```
    
    which Spring Security uses when someone tries to log in.
    

Your class implements that interface — meaning Spring will use **this service** to find and validate users.

---

```java
private final UserRepository userRepository;
```

- This is your **data access layer** (JPA repository).
    
- It lets you find users in your database table (e.g., `users`).
    
- It’s declared `final` because it’s injected once and never changes.
    

---

```java
public JpaUserDetailsService(UserRepository userRepository) {
    this.userRepository = userRepository;
}
```

- This is a **constructor injection**.
    
- Spring automatically injects the `UserRepository` bean when creating this service.
    
- Cleaner and safer than field injection (`@Autowired`).
    

---

```java
@Override
public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
```

- This method is automatically called by Spring Security when a login request is made.
    
- The parameter `username` is whatever the user typed into the login form (or was passed via API).
    

---

```java
UserEntity userEntity = userRepository.findByUsername(username);
```

- You ask the database for a `UserEntity` with that username.
    
- This uses your custom repository method (e.g. `findByUsername(String username)`).
    

---

```java
if (userEntity == null) {
    throw new UsernameNotFoundException("User not found: " + username);
}
```

- If no record exists in the database, Spring Security must be told the login failed.
    
- Throwing `UsernameNotFoundException` signals to Spring that authentication failed.
    

---

```java
return new CustomUserDetails(userEntity);
```

- If the user **exists**, you wrap your JPA entity in a `CustomUserDetails` object.
    
- That object implements `UserDetails`, which Spring Security understands.
    
- From this, Spring retrieves:
    
    - username
        
    - password
        
    - roles/authorities
        
    - whether the account is enabled
        
- It then compares the password from the request with the one in your DB (using your configured password encoder).
    

---

## 🔐 In Short

|Step|What Happens|
|---|---|
|1️⃣|User tries to log in (`/login` or API endpoint)|
|2️⃣|Spring Security calls `loadUserByUsername()`|
|3️⃣|Your service queries the DB via `UserRepository`|
|4️⃣|If found → wraps it in `CustomUserDetails`|
|5️⃣|Spring checks password, roles, and account state|
|6️⃣|If all good → authentication success ✅|

---

## 🧠 Summary

|Component|Role|
|---|---|
|`UserRepository`|Talks to the database|
|`UserEntity`|Represents stored user data|
|`JpaUserDetailsService`|Fetches the entity and returns `UserDetails`|
|`CustomUserDetails`|Adapts entity to Spring Security format|
|Spring Security|Uses that `UserDetails` for authentication|

---

If you’d like, I can make this explanation and your code into an **Obsidian-ready note** (like the one before), so you can keep it together with your `CustomUserDetails` notes.  
Would you like me to format it that way?

***CustomUserDetails***
Absolutely, Nanna — let’s go **deep into your `CustomUserDetails` class**, line by line, and explain everything in detail so you fully understand how it works within Spring Security. I’ll also explain why each piece exists and how it interacts with your JPA entity and Spring Security.

---

## **1. Class Declaration**

```java
public class CustomUserDetails extends User {
```

- `CustomUserDetails` **extends** Spring Security’s built-in `User` class (`org.springframework.security.core.userdetails.User`).
    
- `User` already implements the `UserDetails` interface.
    
    - `UserDetails` defines methods like:
        
        - `getUsername()`
            
        - `getPassword()`
            
        - `getAuthorities()`
            
        - `isEnabled()`, etc.
            
- By extending `User`, we **don’t have to implement all methods manually** — we just add extra fields for application-specific data.
    

---

## **2. Extra Fields**

```java
private final String email;
private final String fullName;
```

- Spring Security’s `User` only knows username, password, enabled status, and roles.
    
- But in your app, you also want **email** and **full name** to be available after login.
    
- These fields are **final**, meaning they are set once in the constructor and cannot be changed.
    

---

## **3. Constructor**

```java
public CustomUserDetails(UserEntity userEntity) {
```

- This constructor accepts your `UserEntity` (the JPA entity representing a database user).
    
- Its job: **convert a database entity into a Spring Security user**.
    

---

### **4. Superclass Call**

```java
super(userEntity.getUsername(), userEntity.getPassword(),
      userEntity.isEnabled(), true, true, true,
      Arrays.stream(userEntity.getRoles().split(","))
            .map(SimpleGrantedAuthority::new)
            .collect(Collectors.toList()));
```

Here’s what each parameter does:

|Parameter|Purpose|Value in this code|
|---|---|---|
|`username`|The login name|`userEntity.getUsername()`|
|`password`|Encrypted password|`userEntity.getPassword()`|
|`enabled`|Is the account active?|`userEntity.isEnabled()`|
|`accountNonExpired`|Is the account expired?|`true` (we’re not using expiration)|
|`credentialsNonExpired`|Are credentials expired?|`true`|
|`accountNonLocked`|Is the account locked?|`true`|
|`authorities`|List of roles/permissions|`userEntity.getRoles()` split into `SimpleGrantedAuthority` objects|

---

### **5. Authorities Conversion**

```java
Arrays.stream(userEntity.getRoles().split(","))
      .map(SimpleGrantedAuthority::new)
      .collect(Collectors.toList())
```

- Your `roles` field in `UserEntity` is a **comma-separated string**, e.g., `"ROLE_USER,ROLE_ADMIN"`.
    
- This splits the string into individual roles.
    
- Each role is converted into a `SimpleGrantedAuthority`, which Spring Security understands.
    
- Then it’s collected into a `List<GrantedAuthority>` — the format Spring Security requires for role checking.
    

---

## **6. Custom Fields Assignment**

```java
this.email = userEntity.getEmail();
this.fullName = userEntity.getFullName();
```

- After calling `super()`, we store the extra fields in the `CustomUserDetails` instance.
    
- This allows you to access email and full name later, e.g., for displaying user info in your app.
    

---

## **7. Getter Methods**

```java
public String getEmail() {
    return email;
}

public String fullName() {
    return fullName;
}
```

- `getEmail()` provides access to the email.
    
- **Note:** The method `fullName()` should ideally be named `getFullName()` for standard JavaBean conventions. Otherwise, some frameworks may not recognize it automatically.
    

✅ Suggested fix:

```java
public String getFullName() {
    return fullName;
}
```

---

## **8. How It Fits Into Spring Security**

1. A user attempts login (`/login` or `/api/login`).
    
2. Spring Security calls your `JpaUserDetailsService.loadUserByUsername()`.
    
3. The service fetches the `UserEntity` from the database.
    
4. The service creates a `CustomUserDetails` from the entity.
    
5. Spring Security uses the username, password, enabled status, and authorities to **authenticate** the user.
    
6. After successful login, the `CustomUserDetails` object is stored in the **SecurityContext**.
    
7. You can retrieve it anywhere in your app:
    

```java
CustomUserDetails userDetails = 
    (CustomUserDetails) SecurityContextHolder.getContext()
        .getAuthentication().getPrincipal();

String email = userDetails.getEmail();
String fullName = userDetails.getFullName();
```

---

## **9. Summary Table**

|Part|Purpose|
|---|---|
|`extends User`|Reuses Spring Security’s implementation of `UserDetails`|
|`email` / `fullName`|Extra fields beyond username/password/roles|
|Constructor|Converts `UserEntity` → `CustomUserDetails`|
|`super(...)` call|Provides username, password, enabled, roles to Spring Security|
|`SimpleGrantedAuthority`|Converts roles string into Spring Security authorities|
|Getter methods|Allows access to custom fields after login|

---

### ✅ Key Takeaways

- `CustomUserDetails` is an **adapter** between your database entity and Spring Security.
    
- `UserEntity` = persistence model (database).
    
- `CustomUserDetails` = security model (used during authentication & authorization).
    
- You can store any extra information (email, full name, etc.) in `CustomUserDetails` for later use in the app.
    

---

If you want, I can now **combine this with your `JpaUserDetailsService` explanation** and `UserEntity` into a **single Obsidian-ready note**, with all your queries, answers, and code together for easy reference.

Do you want me to do that?
---
Project Link: ../04-Insurance-Project-Examples/Insurance Project Template.md

