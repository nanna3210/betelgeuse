---
notion_page_id: 3f5db6aa-17a8-81a0-9ba8-f4bd4d5b9c40
---
# Refresh Token Rotation - Questions

- Q: Why revoke old refresh token after refresh success?
- Short answer: to prevent token replay.
- Deep answer: one-time use token strategy ensures a stolen old token cannot be reused after legitimate refresh.
- Example: `RefreshTokenUseCase` revokes incoming token then issues new one.
- Related code path: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/RefreshTokenUseCase.java`
- Interview framing: "Rotation converts refresh token into a single-use credential."
