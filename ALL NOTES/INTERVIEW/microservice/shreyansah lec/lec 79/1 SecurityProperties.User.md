Great — `SecurityProperties.User` is the small Spring Boot abstraction that represents the built-in default user configuration (the `spring.security.user.*` properties). Below I’ll explain what it is, the common properties it exposes, how Spring Boot uses it, example configuration (properties / YAML), how to read it programmatically, and best practices (what to avoid in production).

---

# What is `SecurityProperties.User`?

`SecurityProperties.User` is the nested POJO inside Spring Boot’s `SecurityProperties` that binds to the properties under:

```
spring.security.user.*
```

It models the _default user_ Spring Boot auto-configures when Spring Security is on the classpath and you have not provided your own `UserDetailsService`/security configuration.

---

# Common properties (what you set in `application.properties` / `application.yml`)

|Property|Meaning|Typical default|
|--:|---|---|
|`spring.security.user.name`|username for the default user|`user`|
|`spring.security.user.password`|password for the default user (plain or encoded depending on configuration)|_if not set, Boot usually generates a random password at startup and logs it_|
|`spring.security.user.roles`|comma-separated roles assigned to the default user|`USER`|

Examples:

`application.properties`

```properties
spring.security.user.name=nanna
spring.security.user.password=secret123
spring.security.user.roles=USER,ADMIN
```

`application.yml`

```yaml
spring:
  security:
    user:
      name: nanna
      password: secret123
      roles:
        - USER
        - ADMIN
```

---

# How Spring Boot uses it

- If Spring Security is on the classpath and **you have not** provided a custom `UserDetailsService` (or explicit in-memory/other user configuration), Spring Boot auto-configures a default user using the `SecurityProperties.User` values.
    
- If `spring.security.user.password` is **not** set, Spring Boot (depending on version/config) will often generate a one-time random password at startup and log it to the console. This makes it safe for development but unsuitable for production.
    
- The auto-configured user is convenient for quick dev setups, smoke tests, demos.
    

---

# Programmatic access

You can inject `SecurityProperties` and read the `User` object:

```java
import org.springframework.boot.autoconfigure.security.SecurityProperties;
import org.springframework.stereotype.Component;
import org.springframework.beans.factory.annotation.Autowired;

@Component
public class MyBean {
    @Autowired
    private SecurityProperties securityProperties;

    public void printDefaultUser() {
        SecurityProperties.User user = securityProperties.getUser();
        System.out.println("Default user name = " + user.getName());
        System.out.println("Default user roles = " + user.getRoles());
        System.out.println("Default user password = " + user.getPassword()); // may be null (generated)
    }
}
```

---

# Important notes & gotchas

1. **Not for production** — the default user is convenient for development only. In production provide a proper `UserDetailsService`, OAuth2/JWT, LDAP, or JDBC authentication.
    
2. **Password encoding**:
    
    - Modern Spring Security expects passwords to be encoded. If you set a plain password in properties, you must also configure an appropriate `PasswordEncoder` or prefix the stored password with an id like `{noop}plainpassword` to indicate no encoding (not recommended outside of testing).
        
    - Example (not recommended for prod):
        
        ```properties
        spring.security.user.password={noop}secret123
        ```
        
    - Better: register a `PasswordEncoder` bean (e.g., `BCryptPasswordEncoder`) and supply an encoded password or configure an `InMemoryUserDetailsManager` programmatically.
        
3. **Automatically generated password**:
    
    - If you omit `spring.security.user.password`, Spring Boot may generate a random password at startup and log it (useful for development). This behavior depends on Boot version & starter configuration.
        
4. **Roles vs Authorities**: `spring.security.user.roles` maps to simple ROLE_ prefixed authorities (e.g., `USER` → `ROLE_USER`). If you need fine-grained authorities, prefer configuring `UserDetailsService` manually.
    
5. **If you define your own users**: the auto-configured default user will be replaced. Many apps explicitly define an `InMemoryUserDetailsManager`, `JdbcUserDetailsManager`, or a custom `UserDetailsService` and password encoder.
    

---

# Example: prefer explicit configuration (recommended)

Instead of relying on `spring.security.user.*`, create an `InMemoryUserDetailsManager` with encoded password:

```java
@Configuration
public class SecurityConfig {

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    public UserDetailsService users(PasswordEncoder encoder) {
        UserDetails user = User.builder()
            .username("nanna")
            .password(encoder.encode("verySecret"))
            .roles("USER")
            .build();
        return new InMemoryUserDetailsManager(user);
    }

    @Bean
    public SecurityFilterChain filterChain(HttpSecurity http) throws Exception {
        http.authorizeHttpRequests(auth -> auth.anyRequest().authenticated())
            .httpBasic();
        return http.build();
    }
}
```

This is explicit, secure (uses BCrypt), and production-ready for simple apps.

---

# Quick checklist

- Use `spring.security.user.*` only for quick dev/test setups.
    
- For production, create a proper `UserDetailsService` and a `PasswordEncoder`.
    
- If you must use `spring.security.user.password` in properties, either encode it or use `{noop}` only for tests.
    
- Check logs on startup if you don’t set password — Boot may print a generated password.
    

---

If you want, I can:

- show how the auto-configured user is created inside Spring Boot (code snippet),
    
- show how to safely migrate from `spring.security.user.*` to `UserDetailsService` + BCrypt,
    
- or check your `application.yml` and suggest secure configuration (e.g., encoding). Which would help you next?