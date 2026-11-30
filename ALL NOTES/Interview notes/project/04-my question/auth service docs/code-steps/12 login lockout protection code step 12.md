# 12 Login Lockout Protection Code Step 12

This step adds temporary login blocking after repeated failures.

## 1) New exception

- `src/main/java/com/sribank/authservice/domain/exception/LoginTemporarilyBlockedException.java`

Used when failed attempts cross threshold and lock duration is still active.

## 2) Repository contract extension

### `LoginAttemptRepository.java`
Added:
- `countFailedAttemptsSince(String username, Instant since)`
- `findLatestFailedAttemptTime(String username)`

### `SpringDataLoginAttemptRepository.java`
Added derived queries:
- `countByUsernameAndSuccessFalseAndAttemptTimeAfter(...)`
- `findTopByUsernameAndSuccessFalseOrderByAttemptTimeDesc(...)`

### `JpaLoginAttemptRepositoryAdapter.java`
Implemented both new methods.

## 3) LoginUseCase lockout policy

### File
- `src/main/java/com/sribank/authservice/application/usecase/LoginUseCase.java`

### Behavior
- Before auth flow, checks if username is currently blocked.
- On password mismatch, stores failure attempt and re-checks lock state.
- If blocked, throws `LoginTemporarilyBlockedException` with retry-after minutes.

### Configurable values
- `security.login-protection.max-failed-attempts` (default 5)
- `security.login-protection.attempt-window-minutes` (default 15)
- `security.login-protection.lock-duration-minutes` (default 15)

## 4) API response mapping

### `GlobalExceptionHandler.java`
- maps `LoginTemporarilyBlockedException` to:
  - HTTP `429 Too Many Requests`
  - code: `AUTH_LOGIN_TEMP_BLOCKED`

## 5) Config update

### `application.yml`
Added:

```yaml
security:
  login-protection:
    max-failed-attempts: 5
    attempt-window-minutes: 15
    lock-duration-minutes: 15
```

## 6) Test update

### `LoginUseCaseTest.java`
- moved to explicit `LoginUseCase` construction with lock settings
- added case:
  - blocked user -> throws `LoginTemporarilyBlockedException`
