---
notion_page_id: 3f5db6aa-17a8-8178-9740-e6fa315cab8c
---
# Refresh Token Rotation

## What

Refresh token rotation means every successful refresh request invalidates the old refresh token and issues a new one.

## Why

- Limits replay risk if a refresh token leaks.
- Shrinks attack window for stolen token reuse.
- Enables stronger session control.

## Implemented Flow

1. Client sends `/api/v1/auth/refresh` with refresh token.
2. Service validates token is active + not expired + subject matches stored user.
3. Old token is revoked in DB.
4. New access token and new refresh token are generated.
5. New refresh token is saved in DB.

## Code References

- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/RefreshTokenUseCase.java`
- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/AuthTokenIssueService.java`

## Interview framing

"We implement one-time-use refresh tokens by revoking used token and issuing a fresh pair on each refresh call."
