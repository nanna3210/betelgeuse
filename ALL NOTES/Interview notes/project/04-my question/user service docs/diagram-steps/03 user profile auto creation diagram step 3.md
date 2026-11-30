---
notion_page_id: 3f5db6aa-17a8-813f-b464-f23c1b6bfa17
---
# 03 User Profile Auto Creation Diagram Step 3

## Register flow with profile sync

```mermaid
sequenceDiagram
    autonumber
    participant C as Client (Register)
    participant AC as AuthController
    participant RU as RegisterUseCase
    participant UPC as UserProfileCreator
    participant USC as UserServiceClient
    participant US as user-service /api/v1/users/profiles

    C->>AC: POST /api/v1/auth/register
    AC->>RU: execute(RegisterCommand)
    RU->>RU: create user, assign USER role
    RU->>UPC: createFor(command, user)
    UPC->>USC: createProfile(userId, inferred names, null)
    USC->>US: POST + JSON
    US-->>USC: 201 created
    USC-->>UPC: success
    RU-->>AC: AuthResult (includes tokens)
    AC-->>C: 201 AuthResponse (Access + Refresh)
```
