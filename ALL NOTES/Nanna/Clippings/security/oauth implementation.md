# Complete Spring Boot OAuth 2.0 Example with Google Login

Here's a full implementation showing all OAuth 2.0 roles in a Spring Boot application with Google as the authorization server:

## 1. Project Setup

### pom.xml (Maven Dependencies)
```xml
<dependencies>
    <!-- Web Starter -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-web</artifactId>
    </dependency>
    
    <!-- OAuth2 Client (for login) -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-oauth2-client</artifactId>
    </dependency>
    
    <!-- OAuth2 Resource Server (for API protection) -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-oauth2-resource-server</artifactId>
    </dependency>
    
    <!-- Thymeleaf (for simple UI) -->
    <dependency>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-thymeleaf</artifactId>
    </dependency>
</dependencies>
```

## 2. Application Configuration

### application.properties
```properties
# Server port
server.port=8080

# Google OAuth2 Client Configuration
spring.security.oauth2.client.registration.google.client-id=your-google-client-id
spring.security.oauth2.client.registration.google.client-secret=your-google-client-secret
spring.security.oauth2.client.registration.google.scope=openid,email,profile

# Resource Server Configuration
spring.security.oauth2.resourceserver.jwt.issuer-uri=https://accounts.google.com
```

## 3. Security Configuration

### SecurityConfig.java
```java
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.Customizer;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/", "/public/**").permitAll()
                .anyRequest().authenticated()
            )
            // OAuth2 Login Configuration (Client Role)
            .oauth2Login(oauth2 -> oauth2
                .defaultSuccessUrl("/profile", true)
            )
            // OAuth2 Resource Server Configuration (Resource Server Role)
            .oauth2ResourceServer(oauth2 -> oauth2
                .jwt(Customizer.withDefaults())
            )
            .logout(logout -> logout
                .logoutSuccessUrl("/").permitAll()
            );
        
        return http.build();
    }
}
```

## 4. Controller Endpoints

### OAuthController.java
```java
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.oauth2.core.oidc.user.OidcUser;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class OAuthController {

    // Web endpoint (Client role)
    @GetMapping("/profile")
    public String profile(Model model, @AuthenticationPrincipal OidcUser user) {
        model.addAttribute("name", user.getFullName());
        model.addAttribute("email", user.getEmail());
        return "profile";
    }

    // API endpoint (Resource Server role)
    @GetMapping("/api/userinfo")
    public String apiUserInfo(@AuthenticationPrincipal JwtAuthenticationToken jwt) {
        String email = jwt.getToken().getClaim("email");
        String name = jwt.getToken().getClaim("name");
        return "API User: " + name + " (" + email + ")";
    }
}
```

## 5. Thymeleaf Templates

### src/main/resources/templates/profile.html
```html
<!DOCTYPE html>
<html xmlns:th="http://www.thymeleaf.org">
<head>
    <title>User Profile</title>
</head>
<body>
    <h1>Welcome, <span th:text="${name}">User</span>!</h1>
    <p>Email: <span th:text="${email}">email</span></p>
    
    <h2>API Test</h2>
    <button onclick="fetchUserInfo()">Get User Info via API</button>
    <div id="apiResult"></div>
    
    <script>
    function fetchUserInfo() {
        fetch('/api/userinfo')
            .then(response => response.text())
            .then(data => {
                document.getElementById('apiResult').innerText = data;
            });
    }
    </script>
    
    <a href="/logout">Logout</a>
</body>
</html>
```

## 6. How to Run and Test

1. **Set up Google OAuth Credentials**:
   - Go to [Google Cloud Console](https://console.cloud.google.com/)
   - Create credentials (OAuth Client ID)
   - Add authorized redirect URI: `http://localhost:8080/login/oauth2/code/google`

2. **Start the Application**:
   ```bash
   mvn spring-boot:run
   ```

3. **Access the Application**:
   - Open `http://localhost:8080`
   - Click "Login with Google"
   - After authentication, you'll see your profile page
   - Click the button to test the protected API endpoint

## Key Components Explained

1. **Client Role**:
   - Handled by `oauth2Login()` in security config
   - Manages the login flow with Google
   - Creates session after successful authentication

2. **Resource Server Role**:
   - Handled by `oauth2ResourceServer()` in security config
   - Validates JWT tokens for API requests
   - Stateless protection of `/api/**` endpoints

3. **Authorization Server**:
   - Google's OAuth 2.0 endpoints
   - Issues ID tokens and access tokens
   - Provides user info through OpenID Connect

This implementation shows how a single Spring Boot application can act as both an OAuth client (for web login) and resource server (for API protection) while using Google as the authorization server.