---
notion_page_id: 3f5db6aa-17a8-81d1-ae55-ef478531c426
---
# Token Revocation - Decision Log

- Date: 2026-02-23
- Feature/Module: Auth logout endpoint
- Decision: persist refresh tokens and revoke by token value.
- Alternatives: stateless refresh token without DB record.
- Why chosen: explicit logout control and replay prevention.
- Why not alternatives: cannot reliably invalidate already issued token.
- Impact: DB storage required, but better control over sessions.
- Code references: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/LogoutUseCase.java`
