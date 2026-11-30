---
notion_page_id: 3f5db6aa-17a8-8113-85b8-cd13cf81c863
---
# 02 User Security Ownership Update Diagram Step 2

## JWT and ownership flow

```mermaid
sequenceDiagram
    autonumber
    participant C as Client/Postman
    participant SF as JwtAuthenticationFilter
    participant SC as SecurityContext
    participant CTR as UserProfileController
    participant UC as Update/Get UseCase
    participant DB as MySQL

    C->>SF: HTTP request + Authorization: Bearer <access-token>
    SF->>SF: validate JWT signature + expiry
    SF->>SF: extract subject(userId) + roles claim
    SF->>SC: set Authentication(name=subject, authorities=ROLE_*)
    SF->>CTR: continue filter chain

    CTR->>CTR: ensureCanAccessUser(authentication, targetUserId)
    alt ROLE_ADMIN OR subject == targetUserId
        CTR->>UC: execute(...)
        UC->>DB: read/update user_profile
        DB-->>UC: result
        UC-->>CTR: UserProfileResult
        CTR-->>C: 200 response
    else forbidden
        CTR-->>C: 403 USER_FORBIDDEN
    end
```

## Unauthorized path

```mermaid
flowchart TD
    A[Request to /api/v1/users/profiles/**] --> B{Authorization header present?}
    B -- No --> C[SecurityConfig AuthenticationEntryPoint]
    C --> D[401 USER_UNAUTHORIZED]
    B -- Yes --> E[JwtAuthenticationFilter validates token]
    E -- Invalid --> C
    E -- Valid --> F[Controller ownership rule]
```
