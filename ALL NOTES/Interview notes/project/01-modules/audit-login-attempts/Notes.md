---
notion_page_id: 3f5db6aa-17a8-815b-874b-d133500e0318
---
# Audit Login Attempts

## What

Record every login attempt (success and failure) with timestamp and reason.

## Why

- Security monitoring and incident investigation.
- Basis for lockout/rate-limit policies.
- Helps detect brute-force behavior.

## Implemented behavior

- On unknown user -> save failure with reason `USER_NOT_FOUND`.
- On wrong password -> save failure with reason `PASSWORD_MISMATCH`.
- On success -> save success record.

## Code references

- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/LoginUseCase.java`
- `sri bank/services/auth-service/src/main/java/com/sribank/authservice/domain/model/LoginAttempt.java`
- `sri bank/services/auth-service/src/main/resources/db/migration/V3__create_login_attempt.sql`
