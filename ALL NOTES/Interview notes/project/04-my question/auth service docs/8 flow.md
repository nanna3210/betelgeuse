---
notion_page_id: 3f5db6aa-17a8-8139-a037-ce1f11586e50
---
Let me walk you through the complete picture — folder structure, what each layer does, and exactly how data moves from an HTTP request all the way to the database and back.

---

## The Folder Structure — Why It's Shaped This Way

```
authservice/
├── interfaces/        ← Layer 1: The outside world talks to here (HTTP)
├── application/       ← Layer 2: Orchestrates what happens
├── domain/            ← Layer 3: Core business rules (knows nothing else)
├── infrastructure/    ← Layer 4: Database, JWT, external tools
└── config/            ← Spring wiring
```

Think of it as **concentric circles**. The domain is the innermost circle and knows nothing about the outside world. Each layer outside it only talks inward — never outward.

```
[ HTTP / Browser ]
       ↓
[ interfaces ]  →  [ application ]  →  [ domain ]  ←  [ infrastructure ]
```

Infrastructure implements what the domain _defines_. The domain never imports from infrastructure. This is the golden rule of this architecture.

---

## Layer by Layer — What Lives There and Why

### Layer 1 — `interfaces/rest`

```
interfaces/
└── rest/
    ├── controller/
    │   ├── AuthController.java       ← handles /api/v1/auth/login and /register
    │   └── HealthController.java     ← handles /health
    ├── request/
    │   ├── LoginRequest.java         ← shape of the JSON that comes IN
    │   └── RegisterRequest.java
    ├── response/
    │   ├── AuthResponse.java         ← shape of the JSON that goes OUT
    │   └── ApiErrorResponse.java     ← shape of error JSON
    └── GlobalExceptionHandler.java   ← catches exceptions, returns proper HTTP errors
```

This layer's only job is **HTTP translation**. It receives raw JSON, validates it, passes it inward, gets a result back, and converts it to JSON again. No business logic here at all.

`LoginRequest` looks like this:

```java
public record LoginRequest(
    @NotBlank String username,   // @NotBlank = cannot be empty
    @NotBlank String password
) {}
```

`@Valid` on the controller method triggers these annotations automatically before your code even runs.

---

### Layer 2 — `application`

```
application/
├── command/
│   ├── LoginCommand.java         ← input data for login
│   └── RegisterCommand.java      ← input data for register
├── dto/
│   └── AuthResult.java           ← output data after login/register
└── usecase/
    ├── LoginUseCase.java          ← "what happens when someone logs in"
    └── RegisterUseCase.java       ← "what happens when someone registers"
```

Commands are just plain data objects that represent **intent**:

```java
public record LoginCommand(String username, String password) {}
```

Notice — no HTTP, no annotations, no Spring. Just data. This means the use cases don't care how the request arrived.

`AuthResult` is what comes back — again plain data:

```java
public record AuthResult(String userId, String username, String accessToken, String refreshToken) {}
```

The use cases are where the **steps of an operation** are defined. `LoginUseCase` says: find the user → check password → create tokens → return result. It doesn't know about HTTP. It doesn't know about JPA. It just orchestrates.

---

### Layer 3 — `domain`

```
domain/
├── model/
│   └── AuthUser.java              ← the user as the business sees them
├── repository/
│   └── AuthUserRepository.java    ← interface: "I need to be able to do these things with users"
└── exception/
    ├── InvalidCredentialsException.java
    └── UserAlreadyExistsException.java
```

This is the most important layer — and the simplest. `AuthUser` is a pure Java object:

```java
public class AuthUser {
    private final String id;
    private final String username;
    private final String email;
    private final String passwordHash;
    private final boolean active;
    private final Instant createdAt;

    // Two factory methods:
    public static AuthUser create(...)   // for brand new users
    public static AuthUser restore(...)  // for users loaded from DB
}
```

`AuthUserRepository` is just an **interface** — a contract. The domain says "I need someone who can do these three things":

```java
public interface AuthUserRepository {
    Optional<AuthUser> findByUsername(String username);
    boolean existsByUsernameOrEmail(String username, String email);
    AuthUser save(AuthUser user);
}
```

It doesn't say _how_. That's not its concern. Someone else will fulfill this contract.

---

### Layer 4 — `infrastructure`

```
infrastructure/
├── persistence/
│   ├── entity/
│   │   └── AuthUserJpaEntity.java              ← database row as a Java object
│   └── repository/
│       ├── SpringDataAuthUserRepository.java    ← Spring Data JPA interface
│       └── JpaAuthUserRepositoryAdapter.java    ← fulfills the domain's contract
└── security/
    └── JwtTokenProvider.java                   ← creates and validates JWT tokens
```

`AuthUserJpaEntity` is tied to the database — it has `@Entity`, `@Table`, `@Column` annotations. It's not a domain object, it's a _database row_ shaped as Java.

`SpringDataAuthUserRepository` is a Spring magic interface — you just declare method names and Spring writes the SQL:

```java
public interface SpringDataAuthUserRepository extends JpaRepository<AuthUserJpaEntity, String> {
    Optional<AuthUserJpaEntity> findByUsername(String username);
    boolean existsByUsernameOrEmail(String username, String email);
}
```

`JpaAuthUserRepositoryAdapter` is the **bridge** — it implements the domain's `AuthUserRepository` interface but internally uses Spring Data JPA:

```java
public class JpaAuthUserRepositoryAdapter implements AuthUserRepository {

    private final SpringDataAuthUserRepository springDataRepo;

    @Override
    public Optional<AuthUser> findByUsername(String username) {
        return springDataRepo.findByUsername(username)
            .map(entity -> AuthUser.restore(   // convert JPA entity → domain object
                entity.getId(),
                entity.getUsername(),
                entity.getEmail(),
                entity.getPasswordHash(),
                entity.isActive(),
                entity.getCreatedAt()
            ));
    }

    @Override
    public AuthUser save(AuthUser user) {
        AuthUserJpaEntity entity = new AuthUserJpaEntity(...); // convert domain → JPA entity
        AuthUserJpaEntity saved = springDataRepo.save(entity);
        return AuthUser.restore(...); // convert saved entity back to domain object
    }
}
```

This adapter does one thing: translate between the database world and the domain world.

---

## The Complete Data Flow — Login

Let's trace a `POST /api/v1/auth/login` with body `{"username":"john","password":"secret"}` from start to finish.

```
┌─────────────────────────────────────────────────────────────────┐
│  Browser/Client sends:                                          │
│  POST /api/v1/auth/login                                        │
│  { "username": "john", "password": "secret" }                  │
└───────────────────┬─────────────────────────────────────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────────────────────────┐
│  INTERFACES LAYER                                               │
│                                                                 │
│  AuthController receives the request                           │
│  @Valid triggers — checks @NotBlank on LoginRequest            │
│  if validation fails → GlobalExceptionHandler returns 400      │
│                                                                 │
│  LoginRequest(username="john", password="secret")              │
│       ↓ controller converts it to                              │
│  LoginCommand(username="john", password="secret")              │
│       ↓ passes to                                              │
│  loginUseCase.execute(command)                                  │
└───────────────────┬─────────────────────────────────────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────────────────────────┐
│  APPLICATION LAYER                                              │
│                                                                 │
│  LoginUseCase.execute(LoginCommand)                            │
│                                                                 │
│  Step 1: authUserRepository.findByUsername("john")             │
│          → if not found: throw InvalidCredentialsException     │
│                                                                 │
│  Step 2: passwordEncoder.matches("secret", user.passwordHash)  │
│          → if wrong: throw InvalidCredentialsException         │
│                                                                 │
│  Step 3: jwtTokenProvider.createAccessToken(user.getId())      │
│  Step 4: jwtTokenProvider.createRefreshToken(user.getId())     │
│                                                                 │
│  Step 5: return AuthResult(userId, username, accessToken,      │
│                             refreshToken)                      │
└──────┬──────────────────────────────────────────┬──────────────┘
       │ calls findByUsername                      │ result comes back
       ▼                                           │
┌──────────────────────────────┐                  │
│  DOMAIN LAYER                │                  │
│                              │                  │
│  AuthUserRepository          │                  │
│  (just an interface)         │                  │
│  ← fulfilled by adapter →   │                  │
└──────┬───────────────────────┘                  │
       │                                           │
       ▼                                           │
┌─────────────────────────────────────────────────┘
│  INFRASTRUCTURE LAYER
│
│  JpaAuthUserRepositoryAdapter.findByUsername("john")
│       ↓
│  SpringDataAuthUserRepository.findByUsername("john")
│       ↓ Spring generates SQL:
│  SELECT * FROM auth_users WHERE username = 'john'
│       ↓ returns AuthUserJpaEntity
│  adapter maps it:
│  AuthUser.restore(id, username, email, passwordHash, active, createdAt)
│       ↓ returns AuthUser domain object back up to use case
│
│  JwtTokenProvider.createAccessToken(userId)
│  → signs a JWT with secret key, sets expiry, returns token string
└─────────────────────────────────────────────────────────────────
                    │
                    │ AuthResult travels back up
                    ▼
┌─────────────────────────────────────────────────────────────────┐
│  INTERFACES LAYER (again)                                       │
│                                                                 │
│  AuthController.toResponse(result)                             │
│  converts AuthResult → AuthResponse                            │
└───────────────────┬─────────────────────────────────────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────────────────────────┐
│  Browser/Client receives:                                       │
│  HTTP 200                                                       │
│  {                                                              │
│    "userId": "abc-123",                                         │
│    "username": "john",                                          │
│    "accessToken": "eyJhbGci...",                                │
│    "refreshToken": "eyJhbGci..."                                │
│  }                                                              │
└─────────────────────────────────────────────────────────────────┘
```

---

## The Complete Data Flow — Register

Register is slightly different because it _writes_ to the database.

```
POST /api/v1/auth/register
{ "username": "john", "email": "john@email.com", "password": "secret" }
        ↓
AuthController → RegisterCommand(username, email, password)
        ↓
RegisterUseCase.execute(command)

  Step 1: authUserRepository.existsByUsernameOrEmail("john", "john@email.com")
          → if true: throw UserAlreadyExistsException

  Step 2: passwordEncoder.encode("secret")
          → returns "$2a$10$..."   (bcrypt hash, one-way, irreversible)

  Step 3: AuthUser.create("john", "john@email.com", "$2a$10$...")
          → generates new UUID, sets active=true, createdAt=now()
          → returns AuthUser domain object (not yet saved)

  Step 4: authUserRepository.save(authUser)
          → goes to JpaAuthUserRepositoryAdapter
          → converts AuthUser → AuthUserJpaEntity
          → springDataRepo.save(entity) → SQL INSERT
          → converts saved entity back to AuthUser (now has DB-confirmed data)

  Step 5: create tokens and return AuthResult
        ↓
AuthController → AuthResponse → HTTP 201
```

---

## Why All These Conversions?

You might wonder: why convert `LoginRequest → LoginCommand → AuthUser → AuthUserJpaEntity → AuthUser → AuthResult → AuthResponse`? That's a lot of objects for the same data.

Each object serves a different master:

|Object|Belongs to|Purpose|
|---|---|---|
|`LoginRequest`|interfaces|HTTP JSON shape, has `@NotBlank`|
|`LoginCommand`|application|Web-agnostic intent|
|`AuthUser`|domain|Business rules, pure Java|
|`AuthUserJpaEntity`|infrastructure|Database mapping, has `@Entity`|
|`AuthResult`|application|Web-agnostic output|
|`AuthResponse`|interfaces|HTTP JSON shape|

If you change your database tomorrow — say from PostgreSQL to MongoDB — you only change `infrastructure`. The domain, application, and interfaces layers don't touch. That's the entire point of the architecture.