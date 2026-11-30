---
notion_page_id: 3f5db6aa-17a8-8129-b092-fe75c0a9fd18
---
# 14 Login Abuse Protection Diagram Step 14

## Lockout Decision Flow

```mermaid
flowchart TD
    A[Login request username/password] --> B[Count failed attempts in last window]
    B --> C{count >= threshold?}
    C -->|No| D[Continue normal login]
    C -->|Yes| E[Get latest failed attempt time]
    E --> F{now < latest + lockDuration?}
    F -->|Yes| G[Throw AUTH_LOGIN_TEMP_BLOCKED 429]
    F -->|No| D
```

## Login Attempt Handling with Lockout

```mermaid
sequenceDiagram
    participant C as Client
    participant U as LoginUseCase
    participant LA as LoginAttemptRepository
    participant UR as AuthUserRepository

    C->>U: execute(username, password)
    U->>LA: countFailedAttemptsSince(username, windowStart)
    alt blocked now
      U-->>C: 429 AUTH_LOGIN_TEMP_BLOCKED
    else not blocked
      U->>UR: findByUsername
      alt password mismatch or user not found
        U->>LA: save failure
        U->>LA: re-check failed count
        alt threshold crossed
          U-->>C: 429 AUTH_LOGIN_TEMP_BLOCKED
        else below threshold
          U-->>C: 401 AUTH_INVALID_CREDENTIALS
        end
      else success
        U->>LA: save success
        U-->>C: 200 AuthResponse
      end
    end
```
