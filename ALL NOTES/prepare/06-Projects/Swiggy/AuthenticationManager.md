---
notion_page_id: 3f5db6aa-17a8-8140-8fe9-d0c364594fca
---
The `AuthenticationManager` class in Spring Security is a core component responsible for handling the **authentication process**. It is an interface that defines how authentication requests are processed and validated. Its primary role is to authenticate a user based on provided credentials (e.g., username and password) and determine whether they are valid.

---

### **Key Responsibilities**

1. **Authentication Handling**:
    
    - It processes an `Authentication` object (such as a username and password) and attempts to validate it.
    - If the authentication is successful, it returns a fully authenticated `Authentication` object, including authorities (roles/permissions).
2. **Delegation to AuthenticationProviders**:
    
    - The `AuthenticationManager` delegates the actual authentication logic to one or more `AuthenticationProvider` implementations.
    - Each `AuthenticationProvider` handles specific authentication mechanisms, such as validating credentials against a database or an external identity provider.
3. **Exception Handling**:
    
    - If authentication fails, it throws an exception such as `AuthenticationException`.

---

### **Primary Method**

The `AuthenticationManager` interface has a single method:

```java
Authentication authenticate(Authentication authentication) throws AuthenticationException;
```

- **Input**:
    - An `Authentication` object containing credentials (e.g., username and password).
- **Output**:
    - A fully authenticated `Authentication` object with user details and granted authorities.
- **Throws**:
    - `AuthenticationException` if authentication fails.

---

### **Example Usage**

#### **Default Implementation**

In most applications, the default `AuthenticationManager` is provided by Spring Security. It is typically configured automatically if you use Spring Boot and include dependencies like `spring-boot-starter-security`.

#### **Custom Configuration**

You can define a custom `AuthenticationManager` bean in your application:

```java
@Configuration
public class SecurityConfig {
    
    @Bean
    public AuthenticationManager authenticationManager(AuthenticationConfiguration authenticationConfiguration) throws Exception {
        return authenticationConfiguration.getAuthenticationManager();
    }
}
```

---

### **How It Works in a Flow**

1. **Input**: A client sends credentials (e.g., username and password) to an endpoint.
2. **Authentication Request**: The credentials are packaged into an `Authentication` object.
3. **Processing**:
    - The `AuthenticationManager` delegates the authentication request to configured `AuthenticationProvider` instances.
    - For example, `DaoAuthenticationProvider` might validate the credentials against a database.
4. **Output**:
    - If the credentials are valid, an authenticated `Authentication` object is returned.
    - If not, an `AuthenticationException` is thrown.

---

### **Common Scenarios**

#### **Login Authentication**

When a user logs in, their credentials (username and password) are processed by the `AuthenticationManager` to verify identity.

#### **Custom Authentication Logic**

You can add custom authentication logic by implementing an `AuthenticationProvider` and configuring it in your `AuthenticationManager`.

---

### **Example with Username and Password**

1. **Controller Example**:
    
    ```java
    @RestController
    public class AuthController {
    
        @Autowired
        private AuthenticationManager authenticationManager;
    
        @PostMapping("/login")
        public ResponseEntity<?> login(@RequestBody AuthRequest authRequest) {
            try {
                Authentication authentication = authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(authRequest.getUsername(), authRequest.getPassword())
                );
                return ResponseEntity.ok(authentication);
            } catch (AuthenticationException e) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body("Invalid Credentials");
            }
        }
    }
    ```
    
2. **Processing**:
    
    - The `authenticationManager.authenticate()` call checks the credentials.
    - If valid, an authenticated `Authentication` object is returned.
    - Otherwise, an `AuthenticationException` is thrown.

---

### **Conclusion**

The `AuthenticationManager` is the central interface in Spring Security for managing authentication. It provides the flexibility to handle different authentication methods and integrates seamlessly with other security components, such as `SecurityFilterChain`, for securing web applications.