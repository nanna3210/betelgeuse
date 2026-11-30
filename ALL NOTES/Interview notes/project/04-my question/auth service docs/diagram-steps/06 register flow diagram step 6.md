---
notion_page_id: 3f5db6aa-17a8-81c1-b737-fef705bd6b43
---
# 06 Register Flow Diagram Step 6

## Register Success and Duplicate Username Paths

```mermaid
flowchart TD
    A[Client POST /api/v1/auth/register] --> B[AuthController.register]
    B --> C[Bean Validation on RegisterRequest]
    C --> D{Valid request?}
    D -->|No| E[MethodArgumentNotValidException]
    E --> F[GlobalExceptionHandler -> 400 AUTH_VALIDATION_FAILED]

    D -->|Yes| G[Map to RegisterCommand]
    G --> H[RegisterUseCase.execute]
    H --> I{username exists?}
    I -->|Yes| J[Throw UsernameAlreadyExistsException]
    J --> K[GlobalExceptionHandler -> 409 AUTH_USERNAME_EXISTS]

    I -->|No| L[passwordEncoder.encode]
    L --> M[Create AuthUser domain object]
    M --> N[AuthUserRepository.save]
    N --> O[AuthTokenIssueService.issueForUser]
    O --> P[Generate access token]
    O --> Q[Generate refresh token]
    Q --> R[Persist refresh token]
    P --> S[Build AuthResult]
    R --> S
    S --> T[Map to AuthResponse]
    T --> U[HTTP 201 Created]
```

## Sequence View

```mermaid
sequenceDiagram
    participant C as Client
    participant Ctrl as AuthController
    participant U as RegisterUseCase
    participant R as AuthUserRepository
    participant T as AuthTokenIssueService

    C->>Ctrl: POST /api/v1/auth/register
    Ctrl->>Ctrl: validate RegisterRequest
    alt validation fails
      Ctrl-->>C: 400 AUTH_VALIDATION_FAILED
    else validation passes
      Ctrl->>U: execute(RegisterCommand)
      U->>R: existsByUsername(username)
      alt already exists
        U-->>Ctrl: UsernameAlreadyExistsException
        Ctrl-->>C: 409 AUTH_USERNAME_EXISTS
      else available
        U->>U: encode password
        U->>R: save(AuthUser)
        U->>T: issueForUser(savedUser)
        T-->>U: AuthResult
        U-->>Ctrl: AuthResult
        Ctrl-->>C: 201 AuthResponse
      end
    end
```
