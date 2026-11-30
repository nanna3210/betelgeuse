---
notion_page_id: 3f5db6aa-17a8-8129-ab77-f1dc37e5271b
---
# 03 Login-attempt audit code step 3

## New files added

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/domain/model/LoginAttempt.java`
```java
package com.sribank.authservice.domain.model;

import java.time.Instant;
import java.util.UUID;

public class LoginAttempt {

    private final String id;
    private final String username;
    private final boolean success;
    private final String failureReason;
    private final Instant attemptTime;

    private LoginAttempt(String id, String username, boolean success, String failureReason, Instant attemptTime) {
        this.id = id;
        this.username = username;
        this.success = success;
        this.failureReason = failureReason;
        this.attemptTime = attemptTime;
    }

    public static LoginAttempt success(String username) {
        return new LoginAttempt(UUID.randomUUID().toString(), username, true, null, Instant.now());
    }

    public static LoginAttempt failure(String username, String failureReason) {
        return new LoginAttempt(UUID.randomUUID().toString(), username, false, failureReason, Instant.now());
    }

    public static LoginAttempt restore(String id, String username, boolean success, String failureReason, Instant attemptTime) {
        return new LoginAttempt(id, username, success, failureReason, attemptTime);
    }

    public String getId() { return id; }
    public String getUsername() { return username; }
    public boolean isSuccess() { return success; }
    public String getFailureReason() { return failureReason; }
    public Instant getAttemptTime() { return attemptTime; }
}
```

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/domain/repository/LoginAttemptRepository.java`
```java
package com.sribank.authservice.domain.repository;

import com.sribank.authservice.domain.model.LoginAttempt;

public interface LoginAttemptRepository {

    LoginAttempt save(LoginAttempt loginAttempt);
}
```

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/entity/LoginAttemptJpaEntity.java`
```java
package com.sribank.authservice.infrastructure.persistence.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;

@Entity
@Table(name = "login_attempt")
public class LoginAttemptJpaEntity {

    @Id
    @Column(name = "id", nullable = false, length = 36)
    private String id;

    @Column(name = "username", nullable = false, length = 50)
    private String username;

    @Column(name = "success", nullable = false)
    private boolean success;

    @Column(name = "failure_reason", length = 255)
    private String failureReason;

    @Column(name = "attempt_time", nullable = false)
    private Instant attemptTime;

    protected LoginAttemptJpaEntity() {}

    public LoginAttemptJpaEntity(String id, String username, boolean success, String failureReason, Instant attemptTime) {
        this.id = id;
        this.username = username;
        this.success = success;
        this.failureReason = failureReason;
        this.attemptTime = attemptTime;
    }

    public String getId() { return id; }
    public String getUsername() { return username; }
    public boolean isSuccess() { return success; }
    public String getFailureReason() { return failureReason; }
    public Instant getAttemptTime() { return attemptTime; }
}
```

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/repository/SpringDataLoginAttemptRepository.java`
```java
package com.sribank.authservice.infrastructure.persistence.repository;

import com.sribank.authservice.infrastructure.persistence.entity.LoginAttemptJpaEntity;
import org.springframework.data.jpa.repository.JpaRepository;

public interface SpringDataLoginAttemptRepository extends JpaRepository<LoginAttemptJpaEntity, String> {
}
```

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/repository/JpaLoginAttemptRepositoryAdapter.java`
```java
package com.sribank.authservice.infrastructure.persistence.repository;

import com.sribank.authservice.domain.model.LoginAttempt;
import com.sribank.authservice.domain.repository.LoginAttemptRepository;
import com.sribank.authservice.infrastructure.persistence.entity.LoginAttemptJpaEntity;
import org.springframework.stereotype.Repository;

@Repository
public class JpaLoginAttemptRepositoryAdapter implements LoginAttemptRepository {

    private final SpringDataLoginAttemptRepository springDataLoginAttemptRepository;

    public JpaLoginAttemptRepositoryAdapter(SpringDataLoginAttemptRepository springDataLoginAttemptRepository) {
        this.springDataLoginAttemptRepository = springDataLoginAttemptRepository;
    }

    @Override
    public LoginAttempt save(LoginAttempt loginAttempt) {
        LoginAttemptJpaEntity saved = springDataLoginAttemptRepository.save(toEntity(loginAttempt));
        return toDomain(saved);
    }

    private LoginAttemptJpaEntity toEntity(LoginAttempt loginAttempt) {
        return new LoginAttemptJpaEntity(
                loginAttempt.getId(),
                loginAttempt.getUsername(),
                loginAttempt.isSuccess(),
                loginAttempt.getFailureReason(),
                loginAttempt.getAttemptTime()
        );
    }

    private LoginAttempt toDomain(LoginAttemptJpaEntity entity) {
        return LoginAttempt.restore(
                entity.getId(),
                entity.getUsername(),
                entity.isSuccess(),
                entity.getFailureReason(),
                entity.getAttemptTime()
        );
    }
}
```

### `sri bank/services/auth-service/src/main/resources/db/migration/V3__create_login_attempt.sql`
```sql
CREATE TABLE IF NOT EXISTS login_attempt (
    id VARCHAR(36) PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    success BOOLEAN NOT NULL,
    failure_reason VARCHAR(255),
    attempt_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_login_attempt_username_time ON login_attempt (username, attempt_time);
CREATE INDEX idx_login_attempt_success_time ON login_attempt (success, attempt_time);
```

## Existing files changed

### `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/LoginUseCase.java`
Behavior added:
- Save failure attempt with `USER_NOT_FOUND` when username missing.
- Save failure attempt with `PASSWORD_MISMATCH` when password is wrong.
- Save success attempt when login succeeds.

### `sri bank/services/auth-service/README.md`
Updated notes to include `login_attempt` table.

## Chronology

- Step 1: `01 auth foundation code step 1.md`
- Step 2: `02 refresh logout code step 2.md`
- Step 3: this file
