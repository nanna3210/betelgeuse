---
notion_page_id: 3f5db6aa-17a8-815a-953e-e132821fe06f
---
# 03 User Profile Auto Creation Step 3

## Goal

Wire auth-service registration to call user-service so a profile row exists immediately after signup.

## Key files touched

- `sri bank/services/auth-service/application/usecase/RegisterUseCase.java`
- `sri bank/services/auth-service/application/service/UserProfileCreator.java`
- `sri bank/services/auth-service/infrastructure/client/UserServiceClient.java`
- `sri bank/services/auth-service/infrastructure/client/UserProfileCreationRequest.java`
- `sri bank/services/auth-service/src/main/resources/application.yml`
- `sri bank/services/auth-service/.env.example`
- `sri bank/services/auth-service/README.md`
- `sri bank/services/auth-service/src/test/java/.../RegisterUseCaseTest.java`
- `sri bank/services/auth-service/src/test/java/.../integration/AuthFlowIntegrationTest.java`

## Flow summary

1. `RegisterUseCase` produces `AuthUser`, assigns `USER` role, and delegates to `UserProfileCreator`.
2. `UserProfileCreator` infers first/last name from the username and requests `UserServiceClient` to `POST /api/v1/users/profiles`.
3. `UserServiceClient` builds a JSON payload and retries? (currently only logs on failure) so registration stays non-blocking.

## Config

```yaml
user-service:
  base-url: ${AUTH_USER_SERVICE_BASE_URL:http://localhost:8082}
```

`AUTH_USER_SERVICE_BASE_URL` points at the user-service instance that exposes the profile REST contract.
