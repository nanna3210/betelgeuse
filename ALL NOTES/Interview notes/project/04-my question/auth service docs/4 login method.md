---
notion_page_id: 3f5db6aa-17a8-8184-a690-cdf8f4208700
---
Perfect 👊  
Now we walk through your **login method** slowly and clearly — like you’re building understanding from zero.

Here is your method:

```java
@PostMapping("/login")
@ResponseStatus(HttpStatus.OK)
public AuthResponse login(@Valid @RequestBody LoginRequest request) {
    AuthResult result = loginUseCase.execute(new LoginCommand(
            request.username(),
            request.password()
    ));

    return toResponse(result);
}
```

---

# 🧠 First: What Layer Is This?

This is inside:

```plaintext
interfaces/rest/controller/AuthController.java
```

This means:

> This is the DELIVERY layer (HTTP layer)

It is responsible for:

- Receiving HTTP request
    
- Converting input
    
- Calling use case
    
- Returning response
    

It is NOT responsible for:

- Validating credentials logic
    
- Checking password
    
- Generating JWT
    
- Accessing database
    

That happens deeper.

---

# 🏗 Step-by-Step Flow

Let’s trace exactly what happens.

```mermaid
flowchart TD
    A[Client sends POST /login] --> B[AuthController.login()]
    B --> C[Create LoginCommand]
    C --> D[LoginUseCase.execute()]
    D --> E[AuthUserRepository]
    E --> F[JpaAdapter]
    F --> G[SpringDataRepository]
    G --> H[(Database)]
    H --> G
    G --> F
    F --> D
    D --> I[Generate JWT]
    I --> J[AuthResult]
    J --> B
    B --> K[AuthResponse returned]
```

Now let’s zoom in.

---

# 🟢 STEP 1 — HTTP Request Comes In

Client sends:

```json
POST /login
{
  "username": "nanna",
  "password": "123456"
}
```

Spring automatically:

- Converts JSON → `LoginRequest`
    
- Runs validation because of `@Valid`
    

---

# 🟡 STEP 2 — Controller Receives DTO

```java
public AuthResponse login(@Valid @RequestBody LoginRequest request)
```

Here:

- `@RequestBody` → JSON → Java object
    
- `@Valid` → runs validation annotations inside `LoginRequest`
    

Example inside `LoginRequest`:

```java
@NotBlank
String username;

@NotBlank
String password;
```

If validation fails → Spring throws exception before your logic runs.

---

# 🟢 STEP 3 — Convert DTO → Command

```java
new LoginCommand(request.username(), request.password())
```

Why convert?

Because:

- DTO belongs to HTTP layer
    
- Command belongs to Application layer
    

This protects your business logic from HTTP concerns.

You’re saying:

> “Application does not know about REST.”

---

# 🟡 STEP 4 — Call Use Case

```java
loginUseCase.execute(command);
```

Now we leave the controller.

We enter:

```plaintext
application/usecase/LoginUseCase.java
```

---

# 🧠 What Happens Inside LoginUseCase?

It probably looks like this:

```java
public AuthResult execute(LoginCommand command) {

    AuthUser user = repository.findByUsername(command.username())
            .orElseThrow(InvalidCredentialsException::new);

    if (!passwordEncoder.matches(command.password(), user.passwordHash())) {
        throw new InvalidCredentialsException();
    }

    String token = jwtTokenProvider.generateToken(user);

    return new AuthResult(token);
}
```

Let’s break it.

---

# 🟢 STEP 5 — Fetch User

UseCase calls:

```java
repository.findByUsername(username)
```

But remember:

`repository` is:

```java
AuthUserRepository (interface)
```

UseCase does NOT know about:

- JPA
    
- Hibernate
    
- SQL
    

---

# 🔵 STEP 6 — Adapter Layer Activated

Spring injects:

```java
JpaAuthUserRepositoryAdapter
```

Inside adapter:

```java
@Override
public Optional<AuthUser> findByUsername(String username) {
    return springDataRepo.findByUsername(username)
            .map(this::toDomain);
}
```

This converts:

`AuthUserJpaEntity → AuthUser`

Domain object is returned.

---

# 🗄 STEP 7 — Database Lookup

Spring Data executes SQL like:

```sql
SELECT * FROM auth_users WHERE username = ?
```

Returns entity.

Adapter converts to domain.

---

# 🔐 STEP 8 — Password Verification

Back inside UseCase:

```java
passwordEncoder.matches(rawPassword, user.passwordHash())
```

Important:

- You NEVER compare raw password directly
    
- You compare hash safely
    

This keeps security correct.

---

# 🎟 STEP 9 — Generate JWT

If password matches:

```java
jwtTokenProvider.generateToken(user)
```

JWT contains:

- user id
    
- username
    
- maybe roles
    
- expiry
    

---

# 📦 STEP 10 — Return AuthResult

```java
return new AuthResult(token);
```

Now we go back to controller.

---

# 🟢 STEP 11 — Convert to Response

```java
return toResponse(result);
```

`AuthResult` → `AuthResponse`

Again separation:

- AuthResult = Application layer
    
- AuthResponse = REST layer
    

---

# 🎯 Why So Many Transformations?

Let’s list object flow:

|Layer|Object Type|
|---|---|
|HTTP|JSON|
|Controller|LoginRequest (DTO)|
|Application|LoginCommand|
|Domain|AuthUser|
|Infrastructure|AuthUserJpaEntity|
|Response|AuthResponse|

Each layer has its own object.

That is intentional isolation.

---

# 🧠 Why This Is Powerful

Because:

- You can test LoginUseCase without HTTP.
    
- You can test LoginUseCase without DB.
    
- You can replace JWT provider.
    
- You can replace persistence.
    

LoginUseCase only depends on:

- AuthUserRepository (interface)
    
- PasswordEncoder (interface)
    
- JwtTokenProvider (interface)
    

That’s Dependency Inversion Principle.

---

# 🏗 What Would Beginner Version Look Like?

Beginner version:

```java
@Autowired
SpringDataAuthUserRepository repo;
```

Inside controller:

```java
var user = repo.findByUsername(...)
```

Problems:

- Controller now has business logic
    
- Harder to test
    
- Harder to change architecture
    
- Tight coupling
    

---

# 🔥 Final Mental Model

Think of your login flow like a bank security checkpoint:

1. Front desk receives ID (Controller)
    
2. Officer checks identity (UseCase)
    
3. Database confirms record (Repository)
    
4. Password verified (Security)
    
5. Access card issued (JWT)
    

Each person has defined responsibility.

---

# 💎 Big Picture

Your login method is:

- Clean
    
- Layered
    
- Decoupled
    
- Testable
    
- Enterprise-ready
    

Even if you copied it —  
You copied a strong architecture.

Now you understand it.

---

If you want next, we can:

- 🔥 Show how to test LoginUseCase properly
    
- 🧠 Show how Spring wires the adapter automatically
    
- ⚡ Show common login security mistakes
    
- 🏗 Improve your login with refresh tokens & token rotation
    

What do you want to dive into next?