---
notion_page_id: 3f5db6aa-17a8-813c-9230-fac7b1907cca
---
# Token Revocation

## What

Token revocation marks a previously issued refresh token unusable before its natural expiry.

## Why

- Supports logout semantics.
- Allows immediate session invalidation.
- Prevents continued token use after suspicious activity.

## Implemented Flow

- `/api/v1/auth/logout` receives refresh token.
- Service marks token revoked in DB.
- Subsequent `/refresh` with same token fails.

## Code References

- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/LogoutUseCase.java`
- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/repository/SpringDataRefreshTokenRepository.java`
