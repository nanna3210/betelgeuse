---
notion_page_id: 3f5db6aa-17a8-81b5-a438-fdbb67c989d3
---
Perfect 👊  
Now we will draw a **detailed object transformation diagram** for your **Login flow**, focusing only on:

> How objects change from layer to layer

This is the missing clarity piece.

---

# 🧠 First — What We’re Tracking

We track these objects:

- JSON
    
- `LoginRequest`
    
- `LoginCommand`
    
- `AuthUserJpaEntity`
    
- `AuthUser`
    
- `AuthResult`
    
- `AuthResponse`
    

---

# 🏗 FULL OBJECT TRANSFORMATION FLOW

```mermaid
flowchart TD

A["HTTP JSON Request
{
  username,
  password
}"]

A --> B["LoginRequest
(REST DTO)"]

B --> C["LoginCommand
(Application Command)"]

C --> D["LoginUseCase.execute()"]

D --> E["AuthUserRepository
(Port Interface)"]

E --> F["JpaAuthUserRepositoryAdapter"]

F --> G["AuthUserJpaEntity
(JPA Entity)"]

G --> H["Database Row"]

H --> G2["AuthUserJpaEntity"]

G2 --> F2["Mapped to Domain Model"]

F2 --> I["AuthUser
(Domain Model)"]

I --> J["Password Verification"]

J --> K["JWT Tokens Created"]

K --> L["AuthResult
(Application Output Model)"]

L --> M["AuthResponse
(REST Response DTO)"]

M --> N["HTTP JSON Response
{
  userId,
  username,
  accessToken,
  refreshToken
}"]
```

Now we explain each transformation slowly.

---

# 🔹 STEP 1 — JSON → LoginRequest

Incoming JSON:

```json
{
  "username": "nanna",
  "password": "123456"
}
```

Spring converts it into:

```java
LoginRequest(username, password)
```

Why?

Because:

- JSON belongs to HTTP world
    
- LoginRequest belongs to REST layer
    

---

# 🔹 STEP 2 — LoginRequest → LoginCommand

Controller does:

```java
new LoginCommand(request.username(), request.password())
```

Why convert?

Because:

- `LoginRequest` is REST-specific
    
- `LoginCommand` is Application-specific
    

You are isolating REST from business logic.

---

# 🔹 STEP 3 — LoginCommand → AuthUser (via Repository)

UseCase calls:

```java
repository.findByUsername(...)
```

Now something important happens:

Database returns:

```java
AuthUserJpaEntity
```

But your UseCase does NOT receive that.

Instead:

```java
AuthUserJpaEntity
        ↓ (mapping)
AuthUser
```

Why?

Because:

- Domain should not depend on JPA
    
- Entity is infrastructure detail
    
- Domain model is business representation
    

This is a protection barrier.

---

# 🔹 STEP 4 — AuthUser → Tokens

Inside UseCase:

```java
jwtTokenProvider.createAccessToken(user.getId())
jwtTokenProvider.createRefreshToken(user.getId())
```

Now we create:

- accessToken
    
- refreshToken
    

Still no HTTP.

Still pure business logic.

---

# 🔹 STEP 5 — AuthUser → AuthResult

UseCase returns:

```java
new AuthResult(
    userId,
    username,
    accessToken,
    refreshToken
)
```

AuthResult belongs to:

📦 Application layer

It represents:

> The result of login operation.

It is NOT REST-specific.

---

# 🔹 STEP 6 — AuthResult → AuthResponse

Controller converts:

```java
AuthResponse(
    userId,
    username,
    accessToken,
    refreshToken
)
```

Why another conversion?

Because:

- AuthResult = application layer
    
- AuthResponse = REST layer
    

You avoid leaking application models into REST layer.

---

# 🔹 STEP 7 — AuthResponse → JSON

Spring converts `AuthResponse` to:

```json
{
  "userId": "...",
  "username": "...",
  "accessToken": "...",
  "refreshToken": "..."
}
```

And sends HTTP 200.

---

# 🧠 Why So Many Object Types?

Let’s summarize:

|Layer|Object Type|Why Exists|
|---|---|---|
|HTTP|JSON|Client format|
|REST|LoginRequest|Input validation|
|Application|LoginCommand|Business input|
|Infrastructure|AuthUserJpaEntity|DB mapping|
|Domain|AuthUser|Business model|
|Application|AuthResult|UseCase output|
|REST|AuthResponse|API output format|

Each layer has its own model.

That prevents layer leakage.

---

# 🔥 What Would Happen If You Skipped This?

If you directly used:

```java
@Entity
class AuthUser
```

Then:

- JPA annotations leak into domain
    
- Harder to change DB
    
- Harder to test
    
- Business tied to persistence
    

If you skipped DTO:

- REST layer tied to domain
    
- API changes affect business
    

---

# 🎯 The Core Philosophy

Each layer speaks its own language.

They translate at boundaries.

Like this:

```mermaid
flowchart LR
  REST -->|Translate| Application
  Application -->|Translate| Domain
  Domain -->|Translate| Infrastructure
```

---

# 💎 The Most Important Boundary

The biggest boundary is here:

```plaintext
Domain ↔ Infrastructure
```

That is where:

Entity ↔ Domain mapping happens.

That protects your business logic.

---

# 🧠 Final Mental Model

Think of it like airport zones:

|Zone|Object|
|---|---|
|Public area|JSON|
|Check-in|LoginRequest|
|Security control|LoginCommand|
|Internal system|AuthUser|
|Database vault|AuthUserJpaEntity|
|Boarding pass|AuthResult|
|Final ticket|AuthResponse|

Each checkpoint transforms identity.

---

# 🚀 Final Clarity

You are not adding extra objects randomly.

You are creating **layer boundaries**.

Each conversion is intentional.

That’s why enterprise systems look “complicated”.

It’s structured isolation.

---

If you want next, I can:

- 🔥 Show where beginners usually break this structure
    
- 🧠 Show how to simplify it safely
    
- ⚡ Show full refresh-token flow with object transformations
    
- 🏗 Show how to structure mapping cleanly using MapStruct
    

Tell me which part still feels confusing and we’ll go even deeper.