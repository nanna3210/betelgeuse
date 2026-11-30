---
notion_page_id: 3f5db6aa-17a8-8165-be54-ec37b2b96df6
---
## `AuthTokenIssueService` — Complete Explanation

---

## What It Is and Why It Exists

Previously, both `LoginUseCase` and `RegisterUseCase` were directly calling `JwtTokenProvider` to create tokens. That works, but it means token issuance logic is **duplicated** across two use cases. If you ever add a third flow — like "login with Google" or "refresh token" — you'd duplicate it again.

This service **extracts token issuance into one place**. Now both use cases just call `issueForUser(user)` and get back an `AuthResult`. One place to change if token logic ever changes.

This is the **Single Responsibility Principle** — this class has exactly one job: issue tokens for a user and persist the refresh token.

---

## Dependencies

```java
private final JwtTokenProvider jwtTokenProvider;
private final RefreshTokenRepository refreshTokenRepository;
```

**`JwtTokenProvider`** — creates the JWT strings and can parse them back (to extract expiry)

**`RefreshTokenRepository`** — the domain repository interface for the `refresh_token` table. Same pattern as `AuthUserRepository` — it's an interface, fulfilled by an infrastructure adapter.

---

## The Method — Line by Line

```java
public AuthResult issueForUser(AuthUser user)
```

**Takes:** A fully authenticated `AuthUser` domain object — someone who has already been verified (password checked or just registered)

**Produces:** `AuthResult` with both tokens ready

---

### Line 1 — Create Access Token

```java
String accessToken = jwtTokenProvider.createAccessToken(user.getId());
```

Creates a short-lived JWT — typically 15 minutes. Signed with your secret key. Contains the `userId` as the subject. **Not stored in the database** — stateless, validated by signature alone on every request.

---

### Line 2 — Create Refresh Token

```java
String refreshToken = jwtTokenProvider.createRefreshToken(user.getId());
```

Creates a long-lived JWT — typically 30 days. Same structure as the access token but different expiry. This one **will** be stored in the database so it can be revoked.

---

### Line 3 — Extract Expiry From the Token Itself

```java
Instant expiry = jwtTokenProvider.extractExpiration(refreshToken).toInstant();
```

This is subtle and worth understanding. The refresh token JWT already has the expiry baked into it (the `exp` claim). Rather than recalculating `now + 30 days` separately, it **parses the expiry directly out of the token you just created**.

Why? Because the token is the source of truth. If you calculated expiry independently in two places, they could theoretically drift out of sync. This way the `expiry_date` column in your database always exactly matches what's inside the JWT — guaranteed consistency.

```
refreshToken = "eyJhbGci..."
                    ↓
extractExpiration() parses the JWT
                    ↓
returns Date → converted to Instant
                    ↓
stored in DB as expiry_date
```

---

### Line 4 — Persist the Refresh Token

```java
refreshTokenRepository.save(RefreshToken.issue(user.getId(), refreshToken, expiry));
```

Two things happening here:

**`RefreshToken.issue(...)`** — a static factory method on the domain model (same pattern as `AuthUser.create(...)`). It builds a new `RefreshToken` domain object:

```java
// what RefreshToken.issue() likely does internally:
new RefreshToken(
    UUID.randomUUID().toString(),  // id
    userId,                         // user_id
    refreshToken,                   // the JWT string
    expiry,                         // expiry_date
    false                           // revoked = false
)
```

**`refreshTokenRepository.save(...)`** — persists it to the `refresh_token` table:

```sql
INSERT INTO refresh_token (id, user_id, token, expiry_date, revoked)
VALUES (?, ?, ?, ?, false)
```

Now the token exists in the database and can be revoked at any time.

---

### Line 5 — Return the Result

```java
return new AuthResult(user.getId(), user.getUsername(), accessToken, refreshToken);
```

Bundles everything the caller needs. Both tokens travel back up through the use case → controller → HTTP response → client.

---

## How It Plugs Into the Existing Flow

**Before this service existed:**

```
LoginUseCase
    ├── authUserRepository.findByUsername()
    ├── passwordEncoder.matches()
    ├── jwtTokenProvider.createAccessToken()    ← duplicated
    ├── jwtTokenProvider.createRefreshToken()   ← duplicated
    └── return AuthResult                       ← no DB persistence
```

**After:**

```
LoginUseCase
    ├── authUserRepository.findByUsername()
    ├── passwordEncoder.matches()
    └── authTokenIssueService.issueForUser(user)  ← one call does everything
            ├── createAccessToken()
            ├── createRefreshToken()
            ├── extractExpiration()
            ├── refreshTokenRepository.save()
            └── return AuthResult
```

```
RegisterUseCase
    ├── authUserRepository.existsByUsernameOrEmail()
    ├── passwordEncoder.encode()
    ├── authUserRepository.save()
    └── authTokenIssueService.issueForUser(savedUser)  ← same call
```

Both use cases now delegate token issuance entirely to this service. If tomorrow you want to add rate limiting on token issuance, or fire an event when tokens are created, or add a device fingerprint to the refresh token — you change **one class**, not two or five.

---

## The Complete Picture for This Service

```
LoginUseCase / RegisterUseCase
          ↓
          passes verified AuthUser
          ↓
    AuthTokenIssueService.issueForUser(user)
          ↓
    ┌─────────────────────────────────────┐
    │  JwtTokenProvider                   │
    │  .createAccessToken(userId)         │  → "eyJ..." (15 min JWT)
    │  .createRefreshToken(userId)        │  → "eyJ..." (30 day JWT)
    │  .extractExpiration(refreshToken)   │  → Instant
    └─────────────────────────────────────┘
          ↓
    RefreshToken.issue(userId, token, expiry)
          ↓ builds domain object with revoked=false
    RefreshTokenRepository.save(refreshToken)
          ↓ adapter converts to JPA entity → INSERT into refresh_token table
          ↓
    return AuthResult(userId, username, accessToken, refreshToken)
          ↓
    back to use case → controller → HTTP response
```

Clean, single responsibility, no duplication, database-backed refresh tokens with exact expiry alignment.