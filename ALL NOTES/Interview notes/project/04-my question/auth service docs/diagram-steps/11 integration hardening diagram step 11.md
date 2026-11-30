---
notion_page_id: 3f5db6aa-17a8-817d-a9bf-d3320a752e96
---
# 11 Integration Hardening Diagram Step 11

## Testcontainers Integration Flow

```mermaid
flowchart TD
    A[JUnit starts test] --> B[Testcontainers boots MySQL]
    B --> C[SpringBootTest context init]
    C --> D[Dynamic datasource points to container]
    D --> E[Flyway runs V1..V5]
    E --> F[Use cases and repositories wired]
    F --> G[Integration test executes auth lifecycle]
```

## End-to-End Auth Lifecycle Under Test

```mermaid
sequenceDiagram
    participant T as Integration Test
    participant R as RegisterUseCase
    participant L as LoginUseCase
    participant RF as RefreshTokenUseCase
    participant O as LogoutUseCase
    participant DB as MySQL (container)

    T->>R: register(username, email, password)
    R->>DB: insert auth_user + user_role + refresh_token
    T->>L: login(username, password)
    L->>DB: validate user + insert refresh_token
    T->>RF: refresh(oldRefreshToken)
    RF->>DB: revoke old refresh + insert new refresh
    T->>O: logout(newRefreshToken)
    O->>DB: revoke new refresh
    T->>RF: refresh(revokedToken)
    RF-->>T: InvalidRefreshTokenException
```

## Confidence Matrix

```mermaid
flowchart LR
    A[Unit tests] --> A1[Logic correctness]
    B[WebMvc security tests] --> B1[AuthZ behavior]
    C[Testcontainers integration] --> C1[DB migrations + persistence correctness]
    A1 --> D[Higher confidence release]
    B1 --> D
    C1 --> D
```
