---
notion_page_id: 3f5db6aa-17a8-8108-a483-c378821dc86b
---
## The Core Beans — Complete Breakdown

---

## What is a Bean?

Before diving in — a **bean** is just an object that Spring creates and manages for you. You don't do `new LoginUseCase(...)` yourself. Spring creates it, injects its dependencies, and hands it around wherever it's needed. That's the entire idea.

---

## Bean 1 — `AuthController`

**What it is:** The front door of your entire application. Every HTTP request enters here first.

**Purpose:** Translate HTTP requests into application commands, and translate application results back into HTTP responses. Nothing else.

**Dependencies it needs:**

```
AuthController
    ├── RegisterUseCase
    └── LoginUseCase
```

**Methods:**

```java
// POST /api/v1/auth/register
public AuthResponse register(@Valid @RequestBody RegisterRequest request)
```

- **Takes:** `RegisterRequest` — raw JSON deserialized from HTTP body, validated by `@Valid`
- **Does:** Converts it to `RegisterCommand`, hands to `RegisterUseCase`, converts result to `AuthResponse`
- **Produces:** `AuthResponse` as JSON, HTTP 201 Created

```java
// POST /api/v1/auth/login  
public AuthResponse login(@Valid @RequestBody LoginRequest request)
```

- **Takes:** `LoginRequest` — raw JSON from HTTP body
- **Does:** Converts to `LoginCommand`, hands to `LoginUseCase`, converts result to `AuthResponse`
- **Produces:** `AuthResponse` as JSON, HTTP 200 OK

```java
// private helper
private AuthResponse toResponse(AuthResult result)
```

- **Takes:** `AuthResult` from the use case
- **Produces:** `AuthResponse` for the HTTP response

**What it knows about:** HTTP layer only. It knows nothing about databases, JWT internals, or password hashing.

**What it doesn't do:** Any business logic. If login fails, it doesn't handle that — the exception bubbles up to `GlobalExceptionHandler`.

---

## Bean 2 — `RegisterUseCase`

**What it is:** The complete registration workflow in one class.

**Purpose:** Orchestrate every step that must happen when a new user registers.

**Dependencies it needs:**

```
RegisterUseCase
    ├── AuthUserRepository     (to check duplicates and save)
    ├── PasswordEncoder        (to hash the password)
    └── JwtTokenProvider       (to create tokens after registration)
```

**Methods:**

```java
public AuthResult execute(RegisterCommand command)
```

**Takes:** `RegisterCommand(username, email, password)` — plain data, no HTTP context

**Does — step by step:**

```
1. authUserRepository.existsByUsernameOrEmail(username, email)
        ↓
   if true → throw UserAlreadyExistsException("Username or email already exists")
        ↓
2. passwordEncoder.encode(command.password())
        ↓
   "secret"  →  "$2a$10$hashed..."   (bcrypt, irreversible)
        ↓
3. AuthUser.create(username, email, passwordHash)
        ↓
   builds a new AuthUser with fresh UUID, active=true, createdAt=now
        ↓
4. authUserRepository.save(authUser)
        ↓
   persists to DB, gets back the saved AuthUser
        ↓
5. jwtTokenProvider.createAccessToken(savedUser.getId())
   jwtTokenProvider.createRefreshToken(savedUser.getId())
        ↓
6. return new AuthResult(userId, username, accessToken, refreshToken)
```

**Produces:** `AuthResult(userId, username, accessToken, refreshToken)`

**What it knows about:** The domain model and the interfaces of its dependencies. Not HTTP, not JPA, not JWT signing details.

---

## Bean 3 — `LoginUseCase`

**What it is:** The complete login workflow in one class.

**Purpose:** Verify a user's credentials and issue tokens if valid.

**Dependencies it needs:**

```
LoginUseCase
    ├── AuthUserRepository     (to find the user)
    ├── PasswordEncoder        (to verify password)
    └── JwtTokenProvider       (to create tokens on success)
```

**Methods:**

```java
public AuthResult execute(LoginCommand command)
```

**Takes:** `LoginCommand(username, password)`

**Does — step by step:**

```
1. authUserRepository.findByUsername(command.username())
        ↓
   if empty → throw InvalidCredentialsException("Invalid username or password")
        ↓
2. passwordEncoder.matches(command.password(), user.getPasswordHash())
        ↓
   compares raw "secret" against "$2a$10$hashed..."
   if false → throw InvalidCredentialsException("Invalid username or password")
        ↓
   NOTE: both failure cases throw the SAME message intentionally
   — prevents attackers from knowing whether username exists or password is wrong
        ↓
3. jwtTokenProvider.createAccessToken(user.getId())
   jwtTokenProvider.createRefreshToken(user.getId())
        ↓
4. return new AuthResult(userId, username, accessToken, refreshToken)
```

**Produces:** `AuthResult(userId, username, accessToken, refreshToken)`

---

## Bean 4 — `JpaAuthUserRepositoryAdapter`

**What it is:** The translator between the domain world and the database world.

**Purpose:** Implement the domain's `AuthUserRepository` contract using JPA under the hood. This is the **adapter** in hexagonal architecture — it's the only class that knows both `AuthUser` (domain) and `AuthUserJpaEntity` (database).

**Dependencies it needs:**

```
JpaAuthUserRepositoryAdapter
    └── SpringDataAuthUserRepository   (the actual JPA interface)
```

**Methods:**

```java
public Optional<AuthUser> findByUsername(String username)
```

- **Takes:** `username` string
- **Does:**
    
    ```
    springDataRepo.findByUsername(username)    → Optional<AuthUserJpaEntity>      ↓if present: maps entity to domain objectAuthUser.restore(id, username, email, passwordHash, active, createdAt)      ↓return Optional<AuthUser>
    ```
    
- **Produces:** `Optional<AuthUser>` — a domain object, not a JPA entity

```java
public boolean existsByUsernameOrEmail(String username, String email)
```

- **Takes:** `username`, `email`
- **Does:** delegates straight to `springDataRepo.existsByUsernameOrEmail(username, email)`
- **Produces:** `true` or `false`

```java
public AuthUser save(AuthUser user)
```

- **Takes:** `AuthUser` domain object
- **Does:**
    
    ```
    Convert AuthUser → AuthUserJpaEntity      ↓springDataRepo.save(entity)   → AuthUserJpaEntity (with DB-confirmed data)      ↓Convert AuthUserJpaEntity → AuthUser via AuthUser.restore(...)      ↓return AuthUser
    ```
    
- **Produces:** `AuthUser` domain object (the saved version)

**Why this conversion matters:**

```
AuthUser          — pure domain, no @Entity, no Spring, no JPA annotations
AuthUserJpaEntity — @Entity, @Table, @Column, tied to Hibernate
```

These two must stay separate. The domain must never have `@Entity` on it. The adapter's entire job is to bridge them.

---

## Bean 5 — `SpringDataAuthUserRepository` (Spring's Proxy Bean)

**What it is:** An interface that Spring implements automatically at runtime. You never write the implementation — Spring generates it.

**Purpose:** Provide actual SQL operations against the `auth_users` table. Spring reads the method names and generates the queries.

**Dependencies it needs:** None — Spring Data handles everything internally using the JPA `EntityManager` and your database connection from `application.yml`.

**Methods:**

```java
// extends JpaRepository<AuthUserJpaEntity, String>
// this gives you for free:
save(entity)
findById(id)
findAll()
deleteById(id)
existsById(id)
// ...and many more

// your custom declared methods:
Optional<AuthUserJpaEntity> findByUsername(String username)
// Spring generates: SELECT * FROM auth_users WHERE username = ?

boolean existsByUsernameOrEmail(String username, String email)
// Spring generates: SELECT COUNT(*) > 0 FROM auth_users WHERE username = ? OR email = ?
```

**Takes:** Either a `String` (for lookups) or `AuthUserJpaEntity` (for saves)

**Produces:** `Optional<AuthUserJpaEntity>`, `boolean`, or `AuthUserJpaEntity`

**Important:** This bean only ever deals in `AuthUserJpaEntity`. It never sees `AuthUser`. That translation is the adapter's job.

---

## Bean 6 — `PasswordEncoder` (from `SecurityBeansConfig`)

**What it is:** A Spring Security utility bean that handles password hashing.

**Purpose:** Ensure passwords are never stored in plain text, and that comparing passwords is done securely.

**Where it's defined:**

```java
@Configuration
public class SecurityBeansConfig {
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
```

BCrypt is the algorithm — it's intentionally slow (to resist brute-force) and adds a random salt automatically (so two users with the same password get different hashes).

**Methods (from the `PasswordEncoder` interface):**

```java
String encode(CharSequence rawPassword)
```

- **Takes:** `"secret"` — the plain text password
- **Produces:** `"$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lhWy"` — a bcrypt hash
- **Used in:** `RegisterUseCase` when saving a new user
- **Key property:** One-way — you can never reverse it back to `"secret"`

```java
boolean matches(CharSequence rawPassword, String encodedPassword)
```

- **Takes:** `"secret"` (what user typed) and `"$2a$10$..."` (what's in DB)
- **Does:** Re-hashes the raw password with the same salt embedded in the stored hash and compares
- **Produces:** `true` or `false`
- **Used in:** `LoginUseCase` to verify credentials

**Why a bean?** Because both `RegisterUseCase` and `LoginUseCase` need it. Spring creates one instance and injects it into both. No duplication.

---

## Bean 7 — `JwtTokenProvider`

**What it is:** Your JWT factory and validator.

**Purpose:** Create signed tokens after successful auth, and validate/parse tokens on incoming requests.

**Dependencies it needs:** JWT secret key and expiry durations — read from `application.yml`

**Methods:**

```java
String createAccessToken(String userId)
```

- **Takes:** `userId` (the UUID of the authenticated user)
- **Does:**
    
    ```
    Build JWT with:  - subject = userId  - issuedAt = now  - expiration = now + accessTokenExpiry (e.g. 15 minutes)  - signature = HMAC-SHA256 with secret key
    ```
    
- **Produces:** `"eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiJhYmMtMTIzIn0.signature"` — the access token string

```java
String createRefreshToken(String userId)
```

- **Takes:** `userId`
- **Does:** Same as above but with longer expiry (e.g. 7 days or 30 days)
- **Produces:** A refresh token string — used to get new access tokens without re-login

```java
String getUserIdFromToken(String token)      // parses userId back out
boolean validateToken(String token)          // checks signature + expiry
```

**Produces tokens used in `AuthResult`** which flow back to the client.

---

## How All 7 Beans Connect — The Dependency Graph

```
                        HTTP Request
                             ↓
                     [ AuthController ]
                      /              \
                     ↓                ↓
            [ RegisterUseCase ]   [ LoginUseCase ]
               /      |    \        /     |     \
              ↓       ↓     ↓      ↓      ↓      ↓
       [AuthUser  [Password [Jwt]  [AuthUser  [Password  [Jwt]
        Repo]     Encoder]         Repo]      Encoder]
          ↓                           ↓
   [ JpaAuthUserRepositoryAdapter ] (same bean, injected into both use cases)
              ↓
   [ SpringDataAuthUserRepository ]
              ↓
         PostgreSQL / DB
```

Simplified — the shared beans:

```
PasswordEncoder bean  ──→ used by both RegisterUseCase AND LoginUseCase
JwtTokenProvider bean ──→ used by both RegisterUseCase AND LoginUseCase
JpaAuthUserRepositoryAdapter ──→ used by both (via AuthUserRepository interface)
SpringDataAuthUserRepository ──→ used only by JpaAuthUserRepositoryAdapter
```

---

## Quick Summary Table

| Bean                           | Layer          | Takes                          | Produces                        | Key Responsibility            |
| ------------------------------ | -------------- | ------------------------------ | ------------------------------- | ----------------------------- |
| `AuthController`               | interfaces     | HTTP Request JSON              | HTTP Response JSON              | HTTP translation only         |
| `RegisterUseCase`              | application    | `RegisterCommand`              | `AuthResult`                    | Full registration workflow    |
| `LoginUseCase`                 | application    | `LoginCommand`                 | `AuthResult`                    | Full login workflow           |
| `JpaAuthUserRepositoryAdapter` | infrastructure | `AuthUser` / `String`          | `AuthUser` / `boolean`          | Domain ↔ DB translation       |
| `SpringDataAuthUserRepository` | infrastructure | `AuthUserJpaEntity` / `String` | `AuthUserJpaEntity` / `boolean` | Raw SQL operations            |
| `PasswordEncoder`              | config         | raw password string            | hashed string or boolean        | Secure password handling      |
| `JwtTokenProvider`             | infrastructure | `userId` string                | JWT token string                | Token creation and validation |