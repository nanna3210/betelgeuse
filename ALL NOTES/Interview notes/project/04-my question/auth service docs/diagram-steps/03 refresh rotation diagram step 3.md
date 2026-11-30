---
notion_page_id: 3f5db6aa-17a8-8199-8533-cf3836be468d
---
# 03 Refresh Rotation Diagram Step 3

## Refresh Token Rotation

```mermaid
flowchart TD
    A[Client POST /api/v1/auth/refresh] --> B[AuthController.refresh]
    B --> C[RefreshTokenUseCase.execute]
    C --> D[Find active refresh token by value]

    D --> E{Found and not revoked?}
    E -->|No| X[401 AUTH_INVALID_REFRESH_TOKEN]

    E -->|Yes| F{Expired?}
    F -->|Yes| G[Revoke token]
    G --> X

    F -->|No| H[Extract subject from JWT]
    H --> I{subject == stored userId?}
    I -->|No| J[Revoke token]
    J --> X

    I -->|Yes| K[Load user by id]
    K --> L{User exists?}
    L -->|No| X

    L -->|Yes| M[Revoke old refresh token]
    M --> N[AuthTokenIssueService.issueForUser]
    N --> O[Generate new access token]
    N --> P[Generate new refresh token]
    P --> Q[Save new refresh token row]
    O --> R[Return new token pair]
    Q --> R
    R --> S[HTTP 200]
```
