---
notion_page_id: 3f5db6aa-17a8-81cb-b01d-da26834909df
---
Perfect 👊  
Now we’ll trace **exactly what happens** when a user registers.

No theory.  
Just flow.  
Step-by-step.

---

# 🎯 Scenario

User sends:

```json
POST /api/auth/register
{
  "username": "nanna",
  "email": "nanna@mail.com",
  "password": "123456"
}
```

Now let’s follow the data through your architecture.

---

# 🏗 Full Flow Overview

```mermaid
flowchart TD
    A[HTTP Request] --> B[AuthController]
    B --> C[RegisterUseCase]
    C --> D[AuthUserRepository Interface]
    D --> E[JpaAuthUserRepositoryAdapter]
    E --> F[SpringDataAuthUserRepository]
    F --> G[(Database)]
    G --> F
    F --> E
    E --> C
    C --> B
    B --> A2[HTTP Response]
```

Now we zoom in.

---

# 🟢 STEP 1 — HTTP Layer (interfaces/rest)

### `AuthController`

Receives request:

```java
@PostMapping("/register")
public ResponseEntity<AuthResponse> register(@RequestBody RegisterRequest request) {
    RegisterCommand command = new RegisterCommand(
        request.getUsername(),
        request.getEmail(),
        request.getPassword()
    );

    AuthResult result = registerUseCase.execute(command);

    return ResponseEntity.ok(new AuthResponse(result.token()));
}
```

🔎 What happened?

- HTTP → DTO (`RegisterRequest`)
    
- DTO → Command (`RegisterCommand`)
    
- Controller calls UseCase
    

Controller does NOT:

- Hash password
    
- Access DB
    
- Apply business logic
    

Good separation.

---

# 🟡 STEP 2 — Application Layer

### `RegisterUseCase`

```java
public AuthResult execute(RegisterCommand command) {

    if (repository.existsByUsernameOrEmail(
            command.username(),
            command.email())) {
        throw new UserAlreadyExistsException();
    }

    String hashedPassword = passwordEncoder.encode(command.password());

    AuthUser user = new AuthUser(
        UUID.randomUUID().toString(),
        command.username(),
        command.email(),
        hashedPassword,
        true,
        Instant.now()
    );

    repository.save(user);

    String token = jwtTokenProvider.generateToken(user);

    return new AuthResult(token);
}
```

🔎 What happened?

1. Business validation
    
2. Password hashing
    
3. Create DOMAIN object
    
4. Call repository
    
5. Generate token
    
6. Return result
    

Important:

UseCase depends on:

```java
AuthUserRepository
```

Not Spring Data.

---

# 🟢 STEP 3 — Domain Port

```java
public interface AuthUserRepository {
    boolean existsByUsernameOrEmail(String username, String email);
    AuthUser save(AuthUser user);
}
```

This is just a contract.

UseCase doesn’t know who implements it.

---

# 🔵 STEP 4 — Adapter Layer

Now Spring injects:

```java
JpaAuthUserRepositoryAdapter
```

It implements:

```java
public class JpaAuthUserRepositoryAdapter
        implements AuthUserRepository
```

Inside it:

```java
@Override
public AuthUser save(AuthUser user) {
    AuthUserJpaEntity entity = mapToEntity(user);
    AuthUserJpaEntity saved = springDataRepo.save(entity);
    return mapToDomain(saved);
}
```

🔎 What happened?

- Domain object → JPA entity
    
- Call Spring Data
    
- DB saves it
    
- Convert back to domain
    

This is the protection layer.

---

# 🔵 STEP 5 — Spring Data

```java
public interface SpringDataAuthUserRepository
        extends JpaRepository<AuthUserJpaEntity, String> {
}
```

This talks to database.

No business logic here.

Just persistence.

---

# 🗄 STEP 6 — Database

Data stored in table:

```plaintext
auth_users
  id
  username
  email
  password_hash
  active
  created_at
```

---

# 🔁 RETURN FLOW

Database → SpringData → Adapter → UseCase → Controller → Response

Controller returns:

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

---

# 🔥 Where Mapping Happens

```mermaid
flowchart LR
  AuthUser <--> AuthUserJpaEntity
```

Why?

Because:

- Domain model is clean
    
- JPA entity has annotations
    

They are intentionally separate.

---

# 🧠 Why This Flow Is Powerful

Let’s say tomorrow:

- You switch to MongoDB.
    
- Or event sourcing.
    
- Or external user service.
    

Only this changes:

```plaintext
JpaAuthUserRepositoryAdapter
SpringDataAuthUserRepository
AuthUserJpaEntity
```

UseCase stays untouched.

That is the point.

---

# 🧪 Testing Advantage

To test RegisterUseCase:

```java
AuthUserRepository mockRepo = mock(AuthUserRepository.class);
```

No Spring.  
No database.

Just pure Java test.

That’s huge.

---

# 🎯 Summary of Data Transformation

|Layer|Object Type|
|---|---|
|Controller|DTO|
|UseCase|Command|
|Domain|AuthUser|
|Adapter|Entity|
|DB|Row|

Each layer has its own representation.

That is deliberate.

---

# 🧠 Mental Model

Think of it like airport security:

- Passenger (DTO)
    
- Ticket (Command)
    
- Identity (Domain)
    
- Passport control (Adapter)
    
- Immigration database (DB)
    

Each checkpoint transforms data.

---

# 🚀 Final Understanding

The flow ensures:

- Business logic independent of DB
    
- Clean separation
    
- Testability
    
- Replaceable persistence
    
- Clear architectural boundaries
    

This is why the structure exists.

---

If you want next, we can:

- 🔥 Trace the LoginUseCase flow
    
- 🧠 Explain how Dependency Injection wires this automatically
    
- 🏗 Show how to structure mappings cleanly
    
- ⚡ Show common beginner mistakes in this architecture
    

What do you want to dive into next?