# 10 Observability Hardening Code Step 10

This step adds request traceability with correlation ID and centralized error logging.

## 1) Correlation ID filter added

### File
- `src/main/java/com/sribank/authservice/interfaces/rest/CorrelationIdFilter.java`

### Behavior
- Reads `X-Correlation-Id` from request (or generates UUID)
- Puts it in MDC as `correlationId`
- Echoes header back in response
- Logs request summary:
  - method
  - path
  - status
  - duration ms
- Clears MDC in `finally`

## 2) Global exception logging hardened

### File
- `src/main/java/com/sribank/authservice/interfaces/rest/GlobalExceptionHandler.java`

### Changes
- Added structured logs for all mapped errors:
  - `AUTH_USER_EXISTS`
  - `AUTH_INVALID_CREDENTIALS`
  - `AUTH_INVALID_REFRESH_TOKEN`
  - `AUTH_VALIDATION_ERROR`
- Added fallback handler:
  - catches `Exception`
  - returns `500 AUTH_INTERNAL_ERROR`
  - logs full stack trace

## 3) Logging pattern and probes

### File
- `src/main/resources/application.yml`

### Added
- Correlation ID in log level pattern:
  - `logging.pattern.level: "%5p [corr:%X{correlationId:-}]"`
- Liveness/readiness probes:
  - `management.endpoint.health.probes.enabled: true`
