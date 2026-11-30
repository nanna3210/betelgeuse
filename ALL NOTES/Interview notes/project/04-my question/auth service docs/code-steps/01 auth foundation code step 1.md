# 11 Auth Foundation Exact Code

This note records the exact code snippets for the auth foundation (before and including JPA baseline).

## 1) App bootstrap

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/AuthServiceApplication.java`
```java
package com.sribank.authservice;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class AuthServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(AuthServiceApplication.class, args);
    }
}
```

## 2) Security bean

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/config/SecurityBeansConfig.java`
```java
package com.sribank.authservice.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

@Configuration
public class SecurityBeansConfig {

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
```

## 3) Domain model and repository contract

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/domain/model/AuthUser.java`
```java
package com.sribank.authservice.domain.model;

import java.time.Instant;
import java.util.UUID;

public class AuthUser {

    private final String id;
    private final String username;
    private final String email;
    private final String passwordHash;
    private final boolean active;
    private final Instant createdAt;

    private AuthUser(String id, String username, String email, String passwordHash, boolean active, Instant createdAt) {
        this.id = id;
        this.username = username;
        this.email = email;
        this.passwordHash = passwordHash;
        this.active = active;
        this.createdAt = createdAt;
    }

    public static AuthUser create(String username, String email, String passwordHash) {
        return new AuthUser(UUID.randomUUID().toString(), username, email, passwordHash, true, Instant.now());
    }

    public static AuthUser restore(String id, String username, String email, String passwordHash, boolean active, Instant createdAt) {
        return new AuthUser(id, username, email, passwordHash, active, createdAt);
    }

    public String getId() { return id; }
    public String getUsername() { return username; }
    public String getEmail() { return email; }
    public String getPasswordHash() { return passwordHash; }
    public boolean isActive() { return active; }
    public Instant getCreatedAt() { return createdAt; }
}
```

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/domain/repository/AuthUserRepository.java`
```java
package com.sribank.authservice.domain.repository;

import com.sribank.authservice.domain.model.AuthUser;

import java.util.Optional;

public interface AuthUserRepository {

    Optional<AuthUser> findById(String id);

    Optional<AuthUser> findByUsername(String username);

    boolean existsByUsernameOrEmail(String username, String email);

    AuthUser save(AuthUser user);
}
```

## 4) Core use cases

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/RegisterUseCase.java`
```java
package com.sribank.authservice.application.usecase;

import com.sribank.authservice.application.command.RegisterCommand;
import com.sribank.authservice.application.dto.AuthResult;
import com.sribank.authservice.domain.exception.UserAlreadyExistsException;
import com.sribank.authservice.domain.model.AuthUser;
import com.sribank.authservice.domain.repository.AuthUserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
public class RegisterUseCase {

    private final AuthUserRepository authUserRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthTokenIssueService authTokenIssueService;

    public RegisterUseCase(AuthUserRepository authUserRepository,
                           PasswordEncoder passwordEncoder,
                           AuthTokenIssueService authTokenIssueService) {
        this.authUserRepository = authUserRepository;
        this.passwordEncoder = passwordEncoder;
        this.authTokenIssueService = authTokenIssueService;
    }

    public AuthResult execute(RegisterCommand command) {
        if (authUserRepository.existsByUsernameOrEmail(command.username(), command.email())) {
            throw new UserAlreadyExistsException("Username or email already exists");
        }

        String passwordHash = passwordEncoder.encode(command.password());
        AuthUser savedUser = authUserRepository.save(AuthUser.create(command.username(), command.email(), passwordHash));

        return authTokenIssueService.issueForUser(savedUser);
    }
}
```

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/LoginUseCase.java`
```java
package com.sribank.authservice.application.usecase;

import com.sribank.authservice.application.command.LoginCommand;
import com.sribank.authservice.application.dto.AuthResult;
import com.sribank.authservice.domain.exception.InvalidCredentialsException;
import com.sribank.authservice.domain.model.AuthUser;
import com.sribank.authservice.domain.repository.AuthUserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;

@Service
public class LoginUseCase {

    private final AuthUserRepository authUserRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthTokenIssueService authTokenIssueService;

    public LoginUseCase(AuthUserRepository authUserRepository,
                        PasswordEncoder passwordEncoder,
                        AuthTokenIssueService authTokenIssueService) {
        this.authUserRepository = authUserRepository;
        this.passwordEncoder = passwordEncoder;
        this.authTokenIssueService = authTokenIssueService;
    }

    public AuthResult execute(LoginCommand command) {
        AuthUser user = authUserRepository.findByUsername(command.username())
                .orElseThrow(() -> new InvalidCredentialsException("Invalid username or password"));

        if (!passwordEncoder.matches(command.password(), user.getPasswordHash())) {
            throw new InvalidCredentialsException("Invalid username or password");
        }

        return authTokenIssueService.issueForUser(user);
    }
}
```

## 5) Controller + error handling

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/interfaces/rest/controller/AuthController.java`
```java
// current controller includes register/login/refresh/logout
// register and login foundation endpoints:
// POST /api/v1/auth/register
// POST /api/v1/auth/login
```

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/interfaces/rest/GlobalExceptionHandler.java`
```java
// handles AUTH_USER_EXISTS, AUTH_INVALID_CREDENTIALS,
// AUTH_INVALID_REFRESH_TOKEN, AUTH_VALIDATION_ERROR
```

## 6) JPA baseline persistence

### `sri bank/services/auth-service/src/main/resources/db/migration/V1__init.sql`
```sql
CREATE TABLE IF NOT EXISTS auth_user (
    id VARCHAR(36) PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uk_auth_user_username UNIQUE (username),
    CONSTRAINT uk_auth_user_email UNIQUE (email)
);
```

### `sri bank/services/auth-service/src/main/resources/application.yml`
```yml
server:
  port: 8081

spring:
  application:
    name: auth-service
  datasource:
    url: jdbc:mysql://localhost:3306/sribank_auth?createDatabaseIfNotExist=true&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC
    username: root
    password: root
  jpa:
    hibernate:
      ddl-auto: validate
    properties:
      hibernate:
        format_sql: true
    open-in-view: false
  flyway:
    enabled: true
    locations: classpath:db/migration
```

## 7) Build configuration baseline

### `sri bank/services/auth-service/pom.xml`
Key dependencies used for foundation:
- spring-boot-starter-web
- spring-boot-starter-validation
- spring-boot-starter-data-jpa
- mysql-connector-j
- flyway-core
- flyway-mysql
- spring-security-crypto
- jjwt-api/jjwt-impl/jjwt-jackson

## Tracking

- Refresh/logout exact code note:
  - `Interview notes/project/04-my question/auth service docs/code-steps/02 refresh logout code step 2.md`
- Session log:
  - `Interview notes/project/02-daily-log/2026-02-23-02.md`
- Tracker:
  - `Interview notes/project/00-roadmap/Module Tracker.md`

