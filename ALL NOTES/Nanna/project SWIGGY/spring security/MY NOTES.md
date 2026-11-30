---
notion_page_id: 3f5db6aa-17a8-817b-88a7-fa2653f7b5e0
---
**`UserEntity`:** Implements `UserDetails` to represent user credentials and authorities.
***when UserEntity Implements UserDetails then what happens**


When **`UserEntity` implements `UserDetails`**, it allows Spring Security to directly use the **user entity** from your database as the representation of the authenticated user.

When Spring Security attempts to authenticate a user:

- It calls the `UserDetailsService` implementation (e.g., `CustomUserDetailsService`) to load the user by their username.
- The `UserDetailsService` implementation retrieves the `UserEntity` object from the database.
- Since the `UserEntity` implements `UserDetails`, it is returned directly to Spring Security as the authenticated user's details.

### **2. User Information Mapping**

The `UserDetails` interface requires certain methods to provide information about the user. When `UserEntity` implements this interface, it must implement these methods:

- **`getUsername()`**: Returns the username for authentication.
- **`getPassword()`**: Returns the hashed password for authentication.
- **`getAuthorities()`**: Returns the user's roles or permissions as a `Collection` of `GrantedAuthority` objects.
- **Other methods (e.g., `isAccountNonExpired`, `isAccountNonLocked`)**: Provide additional security checks.

By implementing these methods in `UserEntity`, Spring Security uses your entity directly to determine:

- Whether the user is authorized.
- Whether the account is active, locked, or expired.

### **3. Simplified User Representation**

When `UserEntity` implements `UserDetails`, there is no need for an intermediate class to wrap or adapt your entity into a `UserDetails` object. It acts as both:

- The entity that interacts with the database.
- The user representation for authentication.

### **4. Code Flow Example**

Here’s how it works in practice:

#### **`CustomUserDetailsService` Implementation:**

```java
@Service
public class CustomUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    public CustomUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        // Directly return UserEntity since it implements UserDetails
        return userRepository.findByUsername(username)
                .orElseThrow(() -> new UsernameNotFoundException("User not found: " + username));
    }
}

```

#### **Authentication Flow:**

1. User submits their credentials (username and password).
2. Spring Security invokes `CustomUserDetailsService.loadUserByUsername(username)` to retrieve the user.
3. `UserEntity` is returned (since it implements `UserDetails`).
4. Spring Security:
    - Retrieves the password via `getPassword()` to match it against the submitted password.
    - Retrieves authorities via `getAuthorities()` to check permissions.
    - Checks account status using methods like `isAccountNonLocked()`.

---

### **5. Benefits of `UserEntity` Implementing `UserDetails`**

- **Direct Integration:** Eliminates the need for a separate `UserDetails` wrapper class.
- **Code Simplicity:** Reduces boilerplate code since your entity serves as both the database model and the authentication model.
- **Custom Behavior:** You can customize how roles, authorities, and other user properties are handled.





If you want to maintain **separation of concerns** by keeping your `UserEntity` focused on database persistence and having a separate class to handle authentication, you can implement a **custom `UserDetails` class**. This approach allows you to keep the two responsibilities distinct while still integrating seamlessly with Spring Security.

---

### **Steps to Use a Separate `UserDetails` Class**

#### **1. Create a Custom `UserDetails` Implementation**

Define a class that implements `UserDetails` and maps relevant fields from `UserEntity`.

```java
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.userdetails.UserDetails;

import java.util.Collection;
import java.util.stream.Collectors;

public class CustomUserDetails implements UserDetails {

    private String username;
    private String password;
    private boolean isAccountNonLocked;
    private boolean isEnabled;
    private Collection<? extends GrantedAuthority> authorities;

    public CustomUserDetails(UserEntity userEntity) {
        this.username = userEntity.getUsername();
        this.password = userEntity.getPassword();
        this.isAccountNonLocked = true; // You can add custom logic for locking
        this.isEnabled = true;          // You can add custom logic for enabling
        this.authorities = userEntity.getRoles().stream()
                .map(role -> new SimpleGrantedAuthority(role.getRoleName()))
                .collect(Collectors.toList());
    }

    @Override
    public Collection<? extends GrantedAuthority> getAuthorities() {
        return authorities;
    }

    @Override
    public String getPassword() {
        return password;
    }

    @Override
    public String getUsername() {
        return username;
    }

    @Override
    public boolean isAccountNonExpired() {
        return true;
    }

    @Override
    public boolean isAccountNonLocked() {
        return isAccountNonLocked;
    }

    @Override
    public boolean isCredentialsNonExpired() {
        return true;
    }

    @Override
    public boolean isEnabled() {
        return isEnabled;
    }
}
```

---

#### **2. Modify Your `UserDetailsService` Implementation**

The `UserDetailsService` implementation (`CustomUserDetailsService`) will map the `UserEntity` to the `CustomUserDetails` object.

```java
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class CustomUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    public CustomUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        UserEntity userEntity = userRepository.findByUsername(username)
                .orElseThrow(() -> new UsernameNotFoundException("User not found: " + username));
        return new CustomUserDetails(userEntity); // Map to CustomUserDetails
    }
}
```

---

#### **3. Advantages of This Approach**

1. **Separation of Concerns:**
    
    - `UserEntity`: Focuses only on database persistence.
    - `CustomUserDetails`: Handles authentication-related logic and security integration.
2. **Flexibility:**
    
    - You can customize the `CustomUserDetails` class to include fields or methods specifically for Spring Security.
3. **Reduced Coupling:**
    
    - Changes to the persistence layer (`UserEntity`) won't directly affect the authentication layer (`CustomUserDetails`).

---

#### **4. Optional: Add Custom Fields to `CustomUserDetails`**

If you need to expose additional fields (e.g., first name, last name) to the security context, you can include them in the `CustomUserDetails` class.

```java
private String firstName;
private String lastName;

public CustomUserDetails(UserEntity userEntity) {
    this.username = userEntity.getUsername();
    this.password = userEntity.getPassword();
    this.firstName = userEntity.getFirstName();
    this.lastName = userEntity.getLastName();
    this.authorities = userEntity.getRoles().stream()
            .map(role -> new SimpleGrantedAuthority(role.getRoleName()))
            .collect(Collectors.toList());
}
```

These custom fields can then be retrieved in your application wherever the `UserDetails` is available.

---

#### **5. Security Context Access Example**

If you need to access the custom user details in your application:

```java
import org.springframework.security.core.context.SecurityContextHolder;

CustomUserDetails userDetails = (CustomUserDetails) SecurityContextHolder.getContext().getAuthentication().getPrincipal();
System.out.println("Logged in user: " + userDetails.getFirstName() + " " + userDetails.getLastName());
```

---

### **Conclusion**

By separating `UserEntity` from `UserDetails`:

- You achieve better modularity and maintainability.
- Your authentication-related logic remains isolated from persistence concerns.
- This approach is especially useful for complex applications where the user entity may have many fields irrelevant to authentication.


### **Steps to Complete the Authentication Flow**

1. **Configure `DaoAuthenticationProvider`**:
    
    - Use the `UserDetailsService` and a `PasswordEncoder` to create a `DaoAuthenticationProvider`.
2. **Set Up the `AuthenticationManager`**:
    
    - Use the `DaoAuthenticationProvider` to configure an `AuthenticationManager`.
3. **Define Security Configuration**:
    
    - Use Spring Security to protect your application endpoints.
4. **Implement Login Logic**:
    
    - Use the `AuthenticationManager` to authenticate users programmatically or allow Spring Security to handle login automatically.

__________________________________________
### **Signup Flow in a JWT-Based Stateless Authentication System**

---

### **Step-by-Step Flow**

#### **1. User Requests Signup**

- **Endpoint**: `POST /users/signup`
- **Request Body**: Contains user registration details like username, email, and password.
    
    ```json
    {
      "username": "john",
      "email": "john@example.com",
      "password": "password123"
    }
    ```
    

---

#### **2. Backend Processes Signup Request**

1. **Controller**:
    
    - Method: `signupUser(@RequestBody UserDto userDto)`
    - Validates input and calls the service layer to create a new user.
2. **Service Layer**:
    
    - Service: `UserService`
    - Method: `createUser(UserDto userDto)`
        - Hashes the password using the `PasswordEncoder` (e.g., BCryptPasswordEncoder).
        - Converts `UserDto` to `UserEntity` and saves it to the database using the `UserRepository`.
3. **Repository Layer**:
    
    - Repository: `UserRepository`
    - Method: `save(UserEntity userEntity)`
        - Saves the user entity to the database with the hashed password.
4. **Response**:
    
    - Returns a success message (e.g., `User registered successfully`) or the created user’s data (without sensitive information like the password).

---

#### **Example Code**

```java
@PostMapping("/signup")
public ResponseEntity<?> signupUser(@RequestBody UserDto userDto) {
    userService.createUser(userDto);
    return ResponseEntity.status(HttpStatus.CREATED).body("User registered successfully");
}
```

---

#### **3. How Data is Stored in the Database**

- **User Table Schema**:
    
    ```sql
    CREATE TABLE users (
        id INT AUTO_INCREMENT PRIMARY KEY,
        username VARCHAR(50) UNIQUE NOT NULL,
        email VARCHAR(100) UNIQUE NOT NULL,
        password VARCHAR(255) NOT NULL,
        roles VARCHAR(255)
    );
    ```
    
- Passwords are stored as hashed strings:
    
    ```
    Password: password123
    Hashed: $2a$10$DOWSSm1.XN3JnKiAKxoKIuL8.cswQlH9QaXj.0ghK9nOaX9IRtZWK
    ```
    

---

#### **4. User Login Flow**

---

##### **Login Request**

- **Endpoint**: `POST /users/login`
- **Request Body**:
    
    ```json
    {
      "username": "john",
      "password": "password123"
    }
    ```
    

---

##### **Login Authentication Process**

1. **Controller**:
    
    - Calls the `loginUser` method of the `AuthService` and passes the username and password.
2. **Service Layer**:
    
    - Method: `login(String username, String password)`
    - Steps:
        1. Calls the `CustomUserDetailsService` to load user details.
        2. Compares the raw password with the hashed password in the database using `PasswordEncoder`.
        3. If valid, generates a JWT token using the `JwtEncoder`.
3. **JWT Token Generation**:
    
    - **Signing Key**: Uses the RSA private key to sign the JWT.
    - **Claims**: Includes user information (e.g., username, roles).
    - **Expiration**: Sets a validity period for the token (e.g., 1 hour).
4. **Response**:
    
    - Returns the JWT token to the user.
        
        ```json
        {
          "token": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9..."
        }
        ```
        

---

#### **5. Token Storage**

- Tokens are **not stored in the database**. They are generated dynamically and validated using the RSA public key.

---

#### **6. Protecting Endpoints**

- All endpoints (except public ones like `/signup` and `/login`) require a valid JWT token in the `Authorization` header:
    
    ```
    Authorization: Bearer <JWT_TOKEN>
    ```
    
- Spring Security validates the token using the `JwtDecoder`.

---

### **Resource Server**

- The application acts as a **resource server**.
    
- A **resource server** is responsible for:
    
    - Validating JWT tokens.
    - Authorizing access to protected endpoints based on the claims in the token (e.g., roles).
    - Handling requests after authentication.
- In this setup, the resource server uses:
    
    - `JwtDecoder`: To decode and verify tokens using the RSA public key.
    - `JwtAuthenticationConverter`: To convert token claims into `GrantedAuthority` objects for access control.

---

### **Authorization Server**

- In this setup, there is **no external authorization server** like Keycloak or Okta.
- **JWT generation and signing are done internally** using the `JwtEncoder` in the application.
    - The application serves both as an **authorization server** (for issuing tokens) and a **resource server** (for validating tokens).

---

### **Complete Flow Overview**

1. **Signup**:
    
    - User submits registration details.
    - Password is hashed and stored in the database.
2. **Login**:
    
    - User submits login credentials.
    - Backend validates the credentials and generates a JWT token.
3. **Token Validation**:
    
    - User includes the JWT in requests to protected endpoints.
    - Backend validates the token and grants or denies access based on its claims.
4. **Resource Server Role**:
    
    - Handles token validation and access control for protected resources.

---

### **Advantages of this Flow**

- **Stateless**: No sessions or server-side token storage.
- **Secure**: Passwords are hashed; tokens are signed and validated with RSA keys.
- **Scalable**: Stateless design supports horizontal scaling.

When you want to include the JWT token with every request from a browser (or any client application) after it has been issued, you need to store the token securely on the client side and send it in the `Authorization` header for subsequent requests. Here's how it can work in practice:

---

### **1. Token Handling on the Client Side**

#### **Token Storage**

- **Browser-based Applications (e.g., Single Page Applications - SPAs like Angular, React):**
    - Store the token in:
        - **Local Storage** (easier to use but vulnerable to XSS attacks if your site is not secured).
        - **Session Storage** (cleared on browser tab close, but safer than local storage).
        - **HTTP-only Secure Cookies** (most secure but requires server configuration for setting cookies).

#### **Example: Storing the Token**

After receiving the token from the `/login` endpoint:

```javascript
// Example in JavaScript
const loginResponse = await fetch('/login', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ username: 'john', password: 'password123' })
});

if (loginResponse.ok) {
  const data = await loginResponse.json();
  localStorage.setItem('authToken', data.token); // Store token securely
}
```

---

### **2. Sending the Token with Each Request**

- Attach the token to the `Authorization` header for every API request.

#### **Example: Sending Token**

```javascript
const authToken = localStorage.getItem('authToken');

const response = await fetch('/protected-endpoint', {
  method: 'GET',
  headers: {
    'Authorization': `Bearer ${authToken}`, // Send token
    'Content-Type': 'application/json'
  }
});

if (response.ok) {
  const data = await response.json();
  console.log(data);
} else {
  console.error('Unauthorized or expired token');
}
```

---

### **3. Handling Token Expiry**

- **Token Expiry Logic**:
    - The backend sets an expiration time for the JWT when generating it.
    - If a request includes an expired token, the backend responds with a `401 Unauthorized` status.
- **Client Handling**:
    - Check if the token has expired before making requests (if expiration time is encoded in the JWT).
    - Redirect the user to the login page or refresh the token.

#### **Example: Decoding Token (Optional for Expiry Check)**

Use libraries like `jwt-decode` to parse the token and check its expiry.

```javascript
import jwtDecode from 'jwt-decode';

const authToken = localStorage.getItem('authToken');
if (authToken) {
  const decoded = jwtDecode(authToken);
  const currentTime = Date.now() / 1000;
  if (decoded.exp < currentTime) {
    console.log('Token expired, redirecting to login');
    localStorage.removeItem('authToken');
    // Redirect to login page
  }
}
```

---

### **4. Securing the Token in the Browser**

- **Prefer HTTP-only Secure Cookies for Storage**:
    - This prevents access to the token by JavaScript, mitigating XSS attacks.
    - The backend sets the cookie, and the browser sends it automatically with requests.

#### **Setting Token in Secure Cookies**

Backend modifies the `/login` response:

```java
@PostMapping("/login")
public ResponseEntity<?> authenticateUser(@RequestBody AuthRequest authRequest) {
    Authentication authentication = this.authenticationManager.authenticate(
            new UsernamePasswordAuthenticationToken(authRequest.getUsername(), authRequest.getPassword()));

    SecurityContextHolder.getContext().setAuthentication(authentication);

    String token = this.authenticationService.generateToken(authentication);
    ResponseCookie jwtCookie = ResponseCookie.from("authToken", token)
            .httpOnly(true)
            .secure(true)
            .path("/")
            .maxAge(24 * 60 * 60) // 1 day
            .build();

    return ResponseEntity.ok()
            .header(HttpHeaders.SET_COOKIE, jwtCookie.toString())
            .body(Map.of("username", authRequest.getUsername()));
}
```

With this approach, the token is automatically sent by the browser with every request.

---

### **5. How Browser Sends the Token**

- For tokens in storage (`localStorage`/`sessionStorage`):
    
    - The application manually attaches the token to the `Authorization` header for API requests.
- For tokens in cookies:
    
    - The browser includes the `authToken` cookie automatically with each request.

---

### **6. Backend Handling of Incoming Requests**

- For every request to a protected endpoint:
    1. The **JWT Filter** or Spring Security parses the `Authorization` header or reads the token from cookies.
    2. It decodes the token using the public key.
    3. It validates claims (e.g., `exp`, `iss`) and roles.
    4. If valid, it creates an `Authentication` object and populates the `SecurityContext`.
    5. The request is then passed to the intended controller.

---

### **7. Resource Server’s Role**

- The resource server:
    
    - Validates JWT tokens using the RSA public key (`JwtDecoder` in your case).
    - Extracts user information and roles.
    - Manages authorization for protected resources.
- Example of Token Validation in Spring Security:
    
    ```java
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        return http
                .authorizeHttpRequests(auth -> auth
                    .anyRequest().authenticated())
                .oauth2ResourceServer(oauth2 -> oauth2.jwt())
                .build();
    }
    ```
    

---

### **Summary**

- **Token Generation**: Done during login and sent to the client in the response.
- **Token Storage**: Use local storage, session storage, or secure cookies.
- **Token Transmission**: Include in `Authorization` header or automatically send via cookies.
- **Token Validation**: Handled by the resource server, which decodes and validates the JWT on each request.
- **Security Enhancements**: Prefer HTTP-only cookies for secure token handling.