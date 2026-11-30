---
notion_page_id: 3f5db6aa-17a8-81c9-8c8c-da217062ede0
---
# Request to DB Object Flow (Auth Service)

This note explains exactly how objects travel from API request to MySQL and back.

## Register Flow - Step by Step

1. Client sends JSON to `POST /api/v1/auth/register`.
2. Spring MVC + Jackson convert JSON to `RegisterRequest`.
3. Bean validation runs on `RegisterRequest`.
4. Controller creates `RegisterCommand` and calls `RegisterUseCase.execute(...)`.
5. Use case calls domain port `AuthUserRepository.existsByUsernameOrEmail(...)`.
6. `JpaAuthUserRepositoryAdapter` delegates to `SpringDataAuthUserRepository`.
7. Spring Data/JPA executes SQL query to check duplicates.
8. If no duplicate, password is hashed by `PasswordEncoder` (BCrypt).
9. Domain object `AuthUser` is created via `AuthUser.create(...)`.
10. Use case calls `AuthUserRepository.save(domainUser)`.
11. Adapter maps `AuthUser -> AuthUserJpaEntity`.
12. Spring Data `save(...)` persists entity into `auth_user` table.
13. Saved entity comes back from JPA.
14. Adapter maps `AuthUserJpaEntity -> AuthUser`.
15. Use case generates access and refresh JWT via `JwtTokenProvider`.
16. Use case returns `AuthResult`.
17. Controller maps `AuthResult -> AuthResponse`.
18. Spring serializes `AuthResponse` into HTTP JSON response.

## Login Flow - Step by Step

1. Client sends JSON to `POST /api/v1/auth/login`.
2. Spring MVC + Jackson convert JSON to `LoginRequest`.
3. Bean validation runs.
4. Controller creates `LoginCommand` and calls `LoginUseCase.execute(...)`.
5. Use case calls `AuthUserRepository.findByUsername(...)`.
6. Adapter delegates to Spring Data repository.
7. JPA fetches `auth_user` row and returns `AuthUserJpaEntity`.
8. Adapter maps entity to domain `AuthUser`.
9. Use case verifies password with BCrypt `matches(...)`.
10. If valid, use case creates JWT access + refresh token.
11. Returns `AuthResult`.
12. Controller maps to `AuthResponse`.
13. Response serialized to JSON (200 OK).

## Runtime Wiring (Bean Graph)

`AuthController -> RegisterUseCase/LoginUseCase -> AuthUserRepository (port) -> JpaAuthUserRepositoryAdapter -> SpringDataAuthUserRepository -> JPA/Hibernate -> MySQL`

## Why We Use This Flow

- Use case stays independent from Spring Data/JPA details.
- Domain model (`AuthUser`) is not polluted by persistence annotations.
- Adapter layer controls mapping and isolates framework changes.

## Sequence Diagram - Register

```mermaid
sequenceDiagram
    participant C as Client
    participant Ctrl as AuthController
    participant U as RegisterUseCase
    participant Port as AuthUserRepository (interface)
    participant A as JpaAuthUserRepositoryAdapter
    participant SD as SpringDataAuthUserRepository
    participant DB as MySQL

    C->>Ctrl: POST /api/v1/auth/register (JSON)
    Ctrl->>U: execute(RegisterCommand)
    U->>Port: existsByUsernameOrEmail
    Port->>A: interface dispatch
    A->>SD: existsByUsernameOrEmail
    SD->>DB: SELECT check duplicate
    DB-->>SD: exists?
    SD-->>A: boolean
    A-->>U: boolean
    U->>U: hash password + create AuthUser
    U->>Port: save(AuthUser)
    Port->>A: interface dispatch
    A->>SD: save(AuthUserJpaEntity)
    SD->>DB: INSERT auth_user
    DB-->>SD: persisted row
    SD-->>A: AuthUserJpaEntity
    A-->>U: AuthUser
    U->>U: create JWT tokens
    U-->>Ctrl: AuthResult
    Ctrl-->>C: 201 AuthResponse JSON
```

## Sequence Diagram - Login

```mermaid
sequenceDiagram
    participant C as Client
    participant Ctrl as AuthController
    participant U as LoginUseCase
    participant Port as AuthUserRepository (interface)
    participant A as JpaAuthUserRepositoryAdapter
    participant SD as SpringDataAuthUserRepository
    participant DB as MySQL

    C->>Ctrl: POST /api/v1/auth/login (JSON)
    Ctrl->>U: execute(LoginCommand)
    U->>Port: findByUsername
    Port->>A: interface dispatch
    A->>SD: findByUsername
    SD->>DB: SELECT auth_user by username
    DB-->>SD: row
    SD-->>A: AuthUserJpaEntity
    A-->>U: AuthUser
    U->>U: passwordEncoder.matches
    U->>U: create JWT tokens
    U-->>Ctrl: AuthResult
    Ctrl-->>C: 200 AuthResponse JSON
```

## Code References

- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/interfaces/rest/controller/AuthController.java`
- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/RegisterUseCase.java`
- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/LoginUseCase.java`
- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/domain/repository/AuthUserRepository.java`
- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/repository/JpaAuthUserRepositoryAdapter.java`
- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/repository/SpringDataAuthUserRepository.java`
- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/entity/AuthUserJpaEntity.java`
- `sri bank/services/auth-service/src/main/resources/db/migration/V1__init.sql`
