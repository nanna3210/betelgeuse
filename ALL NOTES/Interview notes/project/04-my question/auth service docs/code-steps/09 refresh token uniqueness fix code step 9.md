---
notion_page_id: 3f5db6aa-17a8-8146-a206-de909fd8cab7
---
# 09 Refresh Token Uniqueness Fix Code Step 9

## Issue observed

`DataIntegrityViolationException` on `refresh_token.uk_refresh_token_token` due duplicate refresh token value.

## Root cause

Refresh JWTs could be identical when generated for the same subject within the same second (same claims/timestamps), causing unique-key conflict in `refresh_token.token`.

## Fix applied

Updated `JwtTokenProvider` to include JWT ID (`jti`) for every token:

### File changed

- `src/main/java/com/sribank/authservice/infrastructure/security/JwtTokenProvider.java`

### Exact code added

```java
import java.util.UUID;
...
.id(UUID.randomUUID().toString())
```

## Why this works

- `jti` is unique per token instance.
- Even if `sub`, `iat`, `exp`, and other claims are same, final token will still differ.
- Prevents DB unique-key collisions on refresh tokens.
