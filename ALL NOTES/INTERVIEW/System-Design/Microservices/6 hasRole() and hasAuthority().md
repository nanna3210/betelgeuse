---
notion_page_id: 3f5db6aa-17a8-8106-8135-e4eeefa15105
---
Sure ✅ Nanna — here’s a **complete working Spring Boot example** that shows how  
`hasRole()` and `hasAuthority()` work together in a real app.

---

## 🌱 Project: `RoleAuthorityDemo`

### 📦 Dependencies (in `pom.xml`)

Make sure you have at least:

```xml
<dependencies>
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>

    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-security</artifactId>
    </dependency>

    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-test</artifactId>
        <scope>test</scope>
    </dependency>
</dependencies>
```

---

### ⚙️ `SecurityConfig.java`

```java
package com.example.roleauthoritydemo.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.provisioning.InMemoryUserDetailsManager;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableMethodSecurity(prePostEnabled = true)
public class SecurityConfig {

    // Define security filter chain
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
                .csrf(csrf -> csrf.disable())
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers("/public/**").permitAll()
                        .anyRequest().authenticated()
                )
                .formLogin(login -> login.permitAll());

        return http.build();
    }

    // Create two users with different roles & authorities
    @Bean
    public UserDetailsService userDetailsService() {
        UserDetails admin = User.builder()
                .username("admin")
                .password("{noop}admin123") // {noop} means no password encoding
                .authorities("ROLE_ADMIN", "USER_READ", "USER_WRITE") // both role & authorities
                .build();

        UserDetails user = User.builder()
                .username("user")
                .password("{noop}user123")
                .authorities("ROLE_USER", "USER_READ")
                .build();

        return new InMemoryUserDetailsManager(admin, user);
    }
}
```

---

### 🧠 `AdminController.java`

```java
package com.example.roleauthoritydemo.controller;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class AdminController {

    @GetMapping("/public/hello")
    public String publicHello() {
        return "Public Endpoint — No Authentication Needed";
    }

    @GetMapping("/admin/dashboard")
    @PreAuthorize("hasRole('ADMIN')")
    public String adminDashboard() {
        return "✅ Admin Dashboard Access Granted!";
    }

    @GetMapping("/user/read")
    @PreAuthorize("hasAuthority('USER_READ')")
    public String readUserData() {
        return "✅ User Read Permission Granted!";
    }

    @GetMapping("/user/write")
    @PreAuthorize("hasAuthority('USER_WRITE')")
    public String writeUserData() {
        return "✅ User Write Permission Granted!";
    }
}
```

---

### 🏁 `RoleAuthorityDemoApplication.java`

```java
package com.example.roleauthoritydemo;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class RoleAuthorityDemoApplication {
    public static void main(String[] args) {
        SpringApplication.run(RoleAuthorityDemoApplication.class, args);
    }
}
```

---

### 🚀 Run the app

- Start your app
    
- Visit these URLs:
    

|URL|Access|Required Authority / Role|
|---|---|---|
|`http://localhost:8080/public/hello`|Public|None|
|`http://localhost:8080/admin/dashboard`|Only `admin`|`ROLE_ADMIN`|
|`http://localhost:8080/user/read`|`admin` or `user`|`USER_READ`|
|`http://localhost:8080/user/write`|Only `admin`|`USER_WRITE`|

---

### 👥 Credentials

|Username|Password|Authorities|
|---|---|---|
|`admin`|`admin123`|`ROLE_ADMIN`, `USER_READ`, `USER_WRITE`|
|`user`|`user123`|`ROLE_USER`, `USER_READ`|

---

Would you like me to extend this example to use **database-based users (JPA + MySQL)** instead of in-memory?  
That would show how roles/authorities are stored and loaded dynamically.