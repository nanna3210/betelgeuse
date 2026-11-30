---
notion_page_id: 3f5db6aa-17a8-819b-a8e4-ef6666eb564c
---
# 04 Logout Revocation Diagram Step 4

## Logout Token Revocation

```mermaid
sequenceDiagram
    participant C as Client
    participant Ctrl as AuthController
    participant U as LogoutUseCase
    participant Port as RefreshTokenRepository
    participant Ad as JpaRefreshTokenRepositoryAdapter
    participant SD as SpringDataRefreshTokenRepository
    participant DB as refresh_token table

    C->>Ctrl: POST /api/v1/auth/logout {refreshToken}
    Ctrl->>U: execute(LogoutCommand)
    U->>Port: revokeByToken(token)
    Port->>Ad: interface dispatch
    Ad->>SD: revokeByToken(token)
    SD->>DB: UPDATE refresh_token SET revoked=true
    DB-->>SD: rows updated
    SD-->>Ad: done
    Ad-->>U: done
    U-->>Ctrl: done
    Ctrl-->>C: 204 No Content
```

## Effect After Logout

```mermaid
flowchart LR
    A[Old refresh token] --> B[revoked=true in DB]
    B --> C[Future /refresh]
    C --> D[findActiveByToken returns empty]
    D --> E[401 AUTH_INVALID_REFRESH_TOKEN]
```
