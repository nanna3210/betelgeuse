---
notion_page_id: 3f5db6aa-17a8-81cf-8b1b-ca3a5c795de2
---
# 01 Login Flow Diagram Step 1

## Login Success and Failure Paths

```mermaid
flowchart TD
    A[Client POST /api/v1/auth/login] --> B[AuthController.login]
    B --> C[Create LoginCommand]
    C --> D[LoginUseCase.execute]

    D --> E{Find user by username}
    E -->|Not Found| F[Save LoginAttempt failure USER_NOT_FOUND]
    F --> G[Throw InvalidCredentialsException]
    G --> H[GlobalExceptionHandler -> 401 AUTH_INVALID_CREDENTIALS]

    E -->|Found| I{Password matches?}
    I -->|No| J[Save LoginAttempt failure PASSWORD_MISMATCH]
    J --> K[Throw InvalidCredentialsException]
    K --> H

    I -->|Yes| L[Save LoginAttempt success]
    L --> M[AuthTokenIssueService.issueForUser]
    M --> N[Generate access token]
    M --> O[Generate refresh token]
    O --> P[Save refresh token in DB]
    N --> Q[Build AuthResult]
    P --> Q
    Q --> R[Map to AuthResponse]
    R --> S[HTTP 200]
```

## Sequence View

```mermaid
sequenceDiagram
    participant C as Client
    participant Ctrl as AuthController
    participant U as LoginUseCase
    participant UR as AuthUserRepository
    participant AR as LoginAttemptRepository
    participant T as AuthTokenIssueService

    C->>Ctrl: POST /api/v1/auth/login
    Ctrl->>U: execute(LoginCommand)
    U->>UR: findByUsername
    UR-->>U: AuthUser | empty

    alt user not found
      U->>AR: save(failure USER_NOT_FOUND)
      U-->>Ctrl: throw InvalidCredentialsException
      Ctrl-->>C: 401
    else user found
      U->>U: passwordEncoder.matches
      alt mismatch
        U->>AR: save(failure PASSWORD_MISMATCH)
        U-->>Ctrl: throw InvalidCredentialsException
        Ctrl-->>C: 401
      else success
        U->>AR: save(success)
        U->>T: issueForUser(user)
        T-->>U: AuthResult
        U-->>Ctrl: AuthResult
        Ctrl-->>C: 200 AuthResponse
      end
    end
```
