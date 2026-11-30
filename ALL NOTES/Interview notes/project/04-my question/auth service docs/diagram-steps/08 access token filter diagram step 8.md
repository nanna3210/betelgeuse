---
notion_page_id: 3f5db6aa-17a8-8107-b7c5-d10a8de5ff34
---
# 08 Access Token Filter Diagram Step 8

## JWT Access Token Security Flow (`/api/v1/auth/me`)

```mermaid
flowchart TD
    A[Client GET /api/v1/auth/me] --> B{Authorization header present?}
    B -->|No| C[SecurityFilterChain -> unauthenticated]
    C --> D[AuthenticationEntryPoint]
    D --> E[401 AUTH_UNAUTHORIZED]

    B -->|Yes Bearer token| F[JwtAuthenticationFilter]
    F --> G{Token signature/exp valid?}
    G -->|No| C
    G -->|Yes| H[Extract subject userId]
    H --> I[Set Authentication in SecurityContext]
    I --> J[AuthController.me]
    J --> K[GetCurrentUserUseCase.execute(userId)]
    K --> L[AuthUserRepository.findById]
    L --> M{User exists?}
    M -->|No| N[InvalidCredentialsException -> 401]
    M -->|Yes| O[CurrentUserResponse]
    O --> P[HTTP 200]
```

## Filter-Chain Sequence

```mermaid
sequenceDiagram
    participant C as Client
    participant F as JwtAuthenticationFilter
    participant SC as SecurityContext
    participant CTRL as AuthController
    participant U as GetCurrentUserUseCase
    participant R as AuthUserRepository

    C->>F: GET /api/v1/auth/me + Bearer accessToken
    F->>F: validate token + extract subject
    alt token invalid/missing
      F-->>C: 401 via entry point
    else token valid
      F->>SC: set Authentication(principal=userId)
      F->>CTRL: continue filter chain
      CTRL->>U: execute(userId)
      U->>R: findById(userId)
      R-->>U: AuthUser
      U-->>CTRL: CurrentUserResult
      CTRL-->>C: 200 CurrentUserResponse
    end
```

## 401 vs 403 Decision

```mermaid
flowchart LR
    A[Request hits protected endpoint] --> B{Authenticated?}
    B -->|No| C[401 AUTH_UNAUTHORIZED]
    B -->|Yes| D{Has required authority?}
    D -->|No| E[403 AUTH_FORBIDDEN]
    D -->|Yes| F[Allow controller execution]
```
