---
notion_page_id: 3f5db6aa-17a8-813d-84a2-f3304acd8642
---
# 09 Role Based Auth Diagram Step 9

## Implemented Role Model Foundation

```mermaid
classDiagram
    class AuthUser {
      +String id
      +String username
      +String email
      +boolean active
    }

    class Role {
      +String id
      +String code
      +String name
    }

    class UserRole {
      +String userId
      +String roleId
      +Instant assignedAt
    }

    AuthUser "1" -- "0..*" UserRole
    Role "1" -- "0..*" UserRole
```

## Token Claim and Authorization Flow

```mermaid
flowchart TD
    A[Login success] --> B[Load user roles]
    B --> C[Put roles claim in access token]
    C --> D[Client calls protected endpoint]
    D --> E[JwtAuthenticationFilter parses roles claim]
    E --> F[Create Authentication with GrantedAuthorities]
    F --> G{Endpoint policy}
    G -->|hasRole USER| H[200]
    G -->|hasRole ADMIN and user lacks admin| I[403 AUTH_FORBIDDEN]
```

## Endpoints by Authorization Level

```mermaid
flowchart LR
    A[Public] --> A1[/auth/register]
    A --> A2[/auth/login]
    A --> A3[/auth/refresh]

    B[Authenticated] --> B1[/auth/me]

    C[Admin only] --> C1[/auth/admin/ping]
```

## Migration Plan (Implemented)

```mermaid
flowchart TD
    A[V4 create auth_role table] --> B[V5 create user_role join table]
    B --> C[Seed USER and ADMIN]
    C --> D[Backfill USER role for existing users]
    D --> E[Assign USER at registration in RegisterUseCase]
    E --> F[Enable role checks in SecurityConfig]
```
