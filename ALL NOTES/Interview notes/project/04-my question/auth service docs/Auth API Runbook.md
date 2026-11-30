# Auth API Runbook

## Start

```powershell
docker compose -f .\infra\docker\docker-compose.local.yml up -d mysql
$env:AUTH_DB_PASSWORD="your-db-password"
$env:AUTH_JWT_SECRET="your-very-long-secret-at-least-32-characters"
cd ".\sri bank\services\auth-service"
mvn spring-boot:run
```

Use `.env.example` in `sri bank/services/auth-service/.env.example` as variable reference.

## API Docs

- Swagger UI: `http://localhost:8081/swagger-ui.html`
- OpenAPI JSON: `http://localhost:8081/api-docs`

## Postman Flow (happy path)

1. Register user
2. Login user
3. Call `/api/v1/auth/me` with access token
4. Call `/api/v1/auth/refresh` with refresh token
5. Call `/api/v1/auth/logout`

## Role Check

1. Login as normal user -> `/api/v1/auth/admin/ping` returns `403`
2. Add ADMIN role in DB
3. Login again -> `/api/v1/auth/admin/ping` returns `200`

## Lockout Check

1. Send wrong password repeatedly for same username
2. After threshold, expect `429 AUTH_LOGIN_TEMP_BLOCKED`

## Observability Check

1. Send request with/without `X-Correlation-Id`
2. Verify response always has `X-Correlation-Id`
3. Verify logs include:
   - `corr:<id>`
   - `clientIp`
   - `userAgent`

## Error Codes (current)

- `AUTH_USER_EXISTS` -> 409
- `AUTH_INVALID_CREDENTIALS` -> 401
- `AUTH_INVALID_REFRESH_TOKEN` -> 401
- `AUTH_REFRESH_TOKEN_REUSE_DETECTED` -> 401
- `AUTH_VALIDATION_ERROR` -> 400
- `AUTH_UNAUTHORIZED` -> 401
- `AUTH_FORBIDDEN` -> 403
- `AUTH_LOGIN_TEMP_BLOCKED` -> 429
- `AUTH_INTERNAL_ERROR` -> 500

## Jenkins Quality Gate

Pipeline file:
- `sri bank/Jenkinsfile`

Core gate command:
- `mvn -B -U clean verify` (module: `services/auth-service`)

Quality gate:
- JaCoCo line coverage minimum configured in `pom.xml`:
  - `coverage.minimum.line.ratio = 0.70`
