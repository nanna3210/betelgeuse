# 07 Tests Code Step 7

This step adds automated tests for core auth logic and security behavior.

## 1) Unit tests added

### `src/test/java/com/sribank/authservice/application/usecase/RegisterUseCaseTest.java`

Covered:
- throws `UserAlreadyExistsException` when username/email exists
- successful register path:
  - password encoded
  - user saved
  - default `USER` role assigned
  - tokens issued

### `src/test/java/com/sribank/authservice/application/usecase/LoginUseCaseTest.java`

Covered:
- user not found -> `InvalidCredentialsException` + `USER_NOT_FOUND` attempt saved
- password mismatch -> `InvalidCredentialsException` + `PASSWORD_MISMATCH` attempt saved
- success -> success attempt saved + token issue flow called

### `src/test/java/com/sribank/authservice/application/usecase/RefreshTokenUseCaseTest.java`

Covered:
- missing token -> `InvalidRefreshTokenException`
- expired token -> token revoked + exception
- subject mismatch -> token revoked + exception
- valid refresh -> token revoked + new tokens issued

## 2) Security/controller test added

### `src/test/java/com/sribank/authservice/interfaces/rest/controller/AuthControllerSecurityTest.java`

Using `@WebMvcTest` + `SecurityConfig` + `JwtAuthenticationFilter` with mocked dependencies.

Covered:
- `GET /api/v1/auth/me` without token -> `401 AUTH_UNAUTHORIZED`
- `GET /api/v1/auth/me` with valid user token -> `200`
- `GET /api/v1/auth/admin/ping` with `USER` role -> `403 AUTH_FORBIDDEN`
- `GET /api/v1/auth/admin/ping` with `ADMIN` role -> `200`

## 3) Why this test split

- Unit tests keep business rules deterministic and fast.
- WebMvc security test validates filter-chain + endpoint authorization behavior.
