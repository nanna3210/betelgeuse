---
notion_page_id: 3f5db6aa-17a8-8152-85c7-f5e5869fc1c3
---
# 17 Refresh Replay Defense Diagram Step 17

## Token Family Rotation Model

```mermaid
flowchart LR
    A[Token T1 family=F parent=null] --> B[Refresh with T1]
    B --> C[T1 revoked]
    C --> D[Issue T2 family=F parent=T1]
    D --> E[Refresh with T2]
    E --> F[T2 revoked]
    F --> G[Issue T3 family=F parent=T2]
```

## Replay Detection Flow

```mermaid
flowchart TD
    A[Incoming refresh token] --> B[findByToken(token)]
    B --> C{found?}
    C -->|No| X[401 AUTH_INVALID_REFRESH_TOKEN]
    C -->|Yes| D{revoked?}
    D -->|Yes| E[revokeByFamilyId(familyId)]
    E --> Y[401 AUTH_REFRESH_TOKEN_REUSE_DETECTED]
    D -->|No| F{expired or subject mismatch?}
    F -->|Yes| G[revoke token or family]
    G --> X
    F -->|No| H[revoke current token]
    H --> I[issue next token in same family]
    I --> J[200 new token pair]
```

## Blast Radius Control

```mermaid
flowchart LR
    A[Replay one revoked token in family F] --> B[revoke all active tokens in F]
    B --> C[Attacker cannot continue refresh chain]
    C --> D[User must re-authenticate]
```
