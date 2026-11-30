# 10 Refresh Logout Exact Code

This note records the exact code added/changed for refresh token rotation and logout.

## A) New files (exact code)

### 1) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/command/RefreshTokenCommand.java`
```java
package com.sribank.authservice.application.command;

public record RefreshTokenCommand(String refreshToken) {
}
```

### 2) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/command/LogoutCommand.java`
```java
package com.sribank.authservice.application.command;

public record LogoutCommand(String refreshToken) {
}
```

### 3) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/domain/model/RefreshToken.java`
```java
package com.sribank.authservice.domain.model;

import java.time.Instant;
import java.util.UUID;

public class RefreshToken {

    private final String id;
    private final String userId;
    private final String token;
    private final Instant expiryDate;
    private final boolean revoked;

    private RefreshToken(String id, String userId, String token, Instant expiryDate, boolean revoked) {
        this.id = id;
        this.userId = userId;
        this.token = token;
        this.expiryDate = expiryDate;
        this.revoked = revoked;
    }

    public static RefreshToken issue(String userId, String token, Instant expiryDate) {
        return new RefreshToken(UUID.randomUUID().toString(), userId, token, expiryDate, false);
    }

    public static RefreshToken restore(String id, String userId, String token, Instant expiryDate, boolean revoked) {
        return new RefreshToken(id, userId, token, expiryDate, revoked);
    }

    public String getId() { return id; }
    public String getUserId() { return userId; }
    public String getToken() { return token; }
    public Instant getExpiryDate() { return expiryDate; }
    public boolean isRevoked() { return revoked; }
}
```

### 4) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/domain/repository/RefreshTokenRepository.java`
```java
package com.sribank.authservice.domain.repository;

import com.sribank.authservice.domain.model.RefreshToken;

import java.util.Optional;

public interface RefreshTokenRepository {

    RefreshToken save(RefreshToken refreshToken);

    Optional<RefreshToken> findActiveByToken(String token);

    void revokeByToken(String token);
}
```

### 5) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/domain/exception/InvalidRefreshTokenException.java`
```java
package com.sribank.authservice.domain.exception;

public class InvalidRefreshTokenException extends RuntimeException {

    public InvalidRefreshTokenException(String message) {
        super(message);
    }
}
```

### 6) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/entity/RefreshTokenJpaEntity.java`
```java
package com.sribank.authservice.infrastructure.persistence.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;

@Entity
@Table(name = "refresh_token")
public class RefreshTokenJpaEntity {

    @Id
    @Column(name = "id", nullable = false, length = 36)
    private String id;

    @Column(name = "user_id", nullable = false, length = 36)
    private String userId;

    @Column(name = "token", nullable = false, length = 512, unique = true)
    private String token;

    @Column(name = "expiry_date", nullable = false)
    private Instant expiryDate;

    @Column(name = "revoked", nullable = false)
    private boolean revoked;

    protected RefreshTokenJpaEntity() {}

    public RefreshTokenJpaEntity(String id, String userId, String token, Instant expiryDate, boolean revoked) {
        this.id = id;
        this.userId = userId;
        this.token = token;
        this.expiryDate = expiryDate;
        this.revoked = revoked;
    }

    public String getId() { return id; }
    public String getUserId() { return userId; }
    public String getToken() { return token; }
    public Instant getExpiryDate() { return expiryDate; }
    public boolean isRevoked() { return revoked; }
}
```

### 7) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/repository/SpringDataRefreshTokenRepository.java`
```java
package com.sribank.authservice.infrastructure.persistence.repository;

import com.sribank.authservice.infrastructure.persistence.entity.RefreshTokenJpaEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface SpringDataRefreshTokenRepository extends JpaRepository<RefreshTokenJpaEntity, String> {

    Optional<RefreshTokenJpaEntity> findByTokenAndRevokedFalse(String token);

    @Modifying
    @Query("update RefreshTokenJpaEntity t set t.revoked = true where t.token = :token and t.revoked = false")
    void revokeByToken(@Param("token") String token);
}
```

### 8) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/repository/JpaRefreshTokenRepositoryAdapter.java`
```java
package com.sribank.authservice.infrastructure.persistence.repository;

import com.sribank.authservice.domain.model.RefreshToken;
import com.sribank.authservice.domain.repository.RefreshTokenRepository;
import com.sribank.authservice.infrastructure.persistence.entity.RefreshTokenJpaEntity;
import jakarta.transaction.Transactional;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public class JpaRefreshTokenRepositoryAdapter implements RefreshTokenRepository {

    private final SpringDataRefreshTokenRepository springDataRefreshTokenRepository;

    public JpaRefreshTokenRepositoryAdapter(SpringDataRefreshTokenRepository springDataRefreshTokenRepository) {
        this.springDataRefreshTokenRepository = springDataRefreshTokenRepository;
    }

    @Override
    public RefreshToken save(RefreshToken refreshToken) {
        RefreshTokenJpaEntity saved = springDataRefreshTokenRepository.save(toEntity(refreshToken));
        return toDomain(saved);
    }

    @Override
    public Optional<RefreshToken> findActiveByToken(String token) {
        return springDataRefreshTokenRepository.findByTokenAndRevokedFalse(token).map(this::toDomain);
    }

    @Override
    @Transactional
    public void revokeByToken(String token) {
        springDataRefreshTokenRepository.revokeByToken(token);
    }

    private RefreshTokenJpaEntity toEntity(RefreshToken refreshToken) {
        return new RefreshTokenJpaEntity(
                refreshToken.getId(),
                refreshToken.getUserId(),
                refreshToken.getToken(),
                refreshToken.getExpiryDate(),
                refreshToken.isRevoked()
        );
    }

    private RefreshToken toDomain(RefreshTokenJpaEntity entity) {
        return RefreshToken.restore(
                entity.getId(),
                entity.getUserId(),
                entity.getToken(),
                entity.getExpiryDate(),
                entity.isRevoked()
        );
    }
}
```

### 9) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/AuthTokenIssueService.java`
```java
package com.sribank.authservice.application.usecase;

import com.sribank.authservice.application.dto.AuthResult;
import com.sribank.authservice.domain.model.AuthUser;
import com.sribank.authservice.domain.model.RefreshToken;
import com.sribank.authservice.domain.repository.RefreshTokenRepository;
import com.sribank.authservice.infrastructure.security.JwtTokenProvider;
import org.springframework.stereotype.Service;

import java.time.Instant;

@Service
public class AuthTokenIssueService {

    private final JwtTokenProvider jwtTokenProvider;
    private final RefreshTokenRepository refreshTokenRepository;

    public AuthTokenIssueService(JwtTokenProvider jwtTokenProvider, RefreshTokenRepository refreshTokenRepository) {
        this.jwtTokenProvider = jwtTokenProvider;
        this.refreshTokenRepository = refreshTokenRepository;
    }

    public AuthResult issueForUser(AuthUser user) {
        String accessToken = jwtTokenProvider.createAccessToken(user.getId());
        String refreshToken = jwtTokenProvider.createRefreshToken(user.getId());
        Instant expiry = jwtTokenProvider.extractExpiration(refreshToken).toInstant();

        refreshTokenRepository.save(RefreshToken.issue(user.getId(), refreshToken, expiry));

        return new AuthResult(user.getId(), user.getUsername(), accessToken, refreshToken);
    }
}
```

### 10) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/RefreshTokenUseCase.java`
```java
package com.sribank.authservice.application.usecase;

import com.sribank.authservice.application.command.RefreshTokenCommand;
import com.sribank.authservice.application.dto.AuthResult;
import com.sribank.authservice.domain.exception.InvalidRefreshTokenException;
import com.sribank.authservice.domain.model.AuthUser;
import com.sribank.authservice.domain.model.RefreshToken;
import com.sribank.authservice.domain.repository.AuthUserRepository;
import com.sribank.authservice.domain.repository.RefreshTokenRepository;
import com.sribank.authservice.infrastructure.security.JwtTokenProvider;
import org.springframework.stereotype.Service;

import java.time.Instant;

@Service
public class RefreshTokenUseCase {
    private final RefreshTokenRepository refreshTokenRepository;
    private final AuthUserRepository authUserRepository;
    private final JwtTokenProvider jwtTokenProvider;
    private final AuthTokenIssueService authTokenIssueService;

    public RefreshTokenUseCase(RefreshTokenRepository refreshTokenRepository,
                               AuthUserRepository authUserRepository,
                               JwtTokenProvider jwtTokenProvider,
                               AuthTokenIssueService authTokenIssueService) {
        this.refreshTokenRepository = refreshTokenRepository;
        this.authUserRepository = authUserRepository;
        this.jwtTokenProvider = jwtTokenProvider;
        this.authTokenIssueService = authTokenIssueService;
    }

    public AuthResult execute(RefreshTokenCommand command) {
        String token = command.refreshToken();
        RefreshToken storedToken = refreshTokenRepository.findActiveByToken(token)
                .orElseThrow(() -> new InvalidRefreshTokenException("Refresh token is invalid or revoked"));

        if (storedToken.getExpiryDate().isBefore(Instant.now())) {
            refreshTokenRepository.revokeByToken(token);
            throw new InvalidRefreshTokenException("Refresh token has expired");
        }

        String userIdFromToken = jwtTokenProvider.extractSubject(token);
        if (!storedToken.getUserId().equals(userIdFromToken)) {
            refreshTokenRepository.revokeByToken(token);
            throw new InvalidRefreshTokenException("Refresh token subject mismatch");
        }

        AuthUser user = authUserRepository.findById(storedToken.getUserId())
                .orElseThrow(() -> new InvalidRefreshTokenException("User not found for refresh token"));

        refreshTokenRepository.revokeByToken(token);
        return authTokenIssueService.issueForUser(user);
    }
}
```

### 11) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/LogoutUseCase.java`
```java
package com.sribank.authservice.application.usecase;

import com.sribank.authservice.application.command.LogoutCommand;
import com.sribank.authservice.domain.repository.RefreshTokenRepository;
import org.springframework.stereotype.Service;

@Service
public class LogoutUseCase {
    private final RefreshTokenRepository refreshTokenRepository;

    public LogoutUseCase(RefreshTokenRepository refreshTokenRepository) {
        this.refreshTokenRepository = refreshTokenRepository;
    }

    public void execute(LogoutCommand command) {
        refreshTokenRepository.revokeByToken(command.refreshToken());
    }
}
```

### 12) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/interfaces/rest/request/RefreshTokenRequest.java`
```java
package com.sribank.authservice.interfaces.rest.request;

import jakarta.validation.constraints.NotBlank;

public record RefreshTokenRequest(@NotBlank String refreshToken) {
}
```

### 13) `sri bank/services/auth-service/src/main/java/com/sribank/authservice/interfaces/rest/request/LogoutRequest.java`
```java
package com.sribank.authservice.interfaces.rest.request;

import jakarta.validation.constraints.NotBlank;

public record LogoutRequest(@NotBlank String refreshToken) {
}
```

### 14) `sri bank/services/auth-service/src/main/resources/db/migration/V2__create_refresh_token.sql`
```sql
CREATE TABLE IF NOT EXISTS refresh_token (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(36) NOT NULL,
    token VARCHAR(512) NOT NULL,
    expiry_date TIMESTAMP NOT NULL,
    revoked BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT uk_refresh_token_token UNIQUE (token),
    CONSTRAINT fk_refresh_token_user FOREIGN KEY (user_id) REFERENCES auth_user (id)
);

CREATE INDEX idx_refresh_token_user_id ON refresh_token (user_id);
CREATE INDEX idx_refresh_token_revoked ON refresh_token (revoked);
```

## B) Existing files changed

### 1) `AuthController.java`
Added endpoints:
- `POST /api/v1/auth/refresh`
- `POST /api/v1/auth/logout`

### 2) `RegisterUseCase.java` and `LoginUseCase.java`
Both now call `AuthTokenIssueService.issueForUser(...)` so refresh tokens are persisted whenever tokens are issued.

### 3) `JwtTokenProvider.java`
Added:
- `extractSubject(String token)`
- `extractExpiration(String token)`

### 4) `AuthUserRepository.java` + `JpaAuthUserRepositoryAdapter.java`
Added `findById(String id)` for refresh flow user lookup.

### 5) `GlobalExceptionHandler.java`
Added handling for:
- `InvalidRefreshTokenException`
- invalid token parsing (`IllegalArgumentException`)

### 6) `README.md`
Auth endpoints list updated with refresh/logout.

### 7) Postman collection updated
- `Interview notes/project/99-postman-collections/Sri-Bank-Auth-Day1.postman_collection.json`
- Added refresh/logout requests and `refreshToken` variable handling.

## C) Why token column changed to 512

Original was 2048. For MySQL, unique index on very large `VARCHAR` can fail with key length limits depending on charset and row format. 512 is safe and sufficient for JWT refresh token storage.

## D) Tracking references

- Module tracker updated:
  - `Interview notes/project/00-roadmap/Module Tracker.md`
  - modules added: `refresh-token-rotation`, `token-revocation`
- Daily log entry for this change:
  - `Interview notes/project/02-daily-log/2026-02-23-02.md`
