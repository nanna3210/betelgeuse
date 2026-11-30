---
notion_page_id: 3f5db6aa-17a8-81ad-ab28-d7aa540bb6f3
---
# 16 Secrets Config Hardening Code Step 16

This step removes hardcoded secrets and moves sensitive values to environment variables.

## 1) application.yml hardened

Updated:
- `src/main/resources/application.yml`

Changes:
- DB URL/username/password now read from env vars
- JWT secret now read from env var

Example:

```yaml
spring:
  datasource:
    url: ${AUTH_DB_URL:...}
    username: ${AUTH_DB_USERNAME:root}
    password: ${AUTH_DB_PASSWORD}

security:
  jwt:
    secret: ${AUTH_JWT_SECRET}
```

## 2) Local env template

Added:
- `sri bank/services/auth-service/.env.example`

Contains sample variable keys (non-production values only).

## 3) Test stability after hardening

Updated integration tests to inject a test-only JWT secret:
- `AuthFlowIntegrationTest`
- `AuthHttpContractIntegrationTest`

Both now set:

```java
registry.add("security.jwt.secret", () -> "test-secret-key-with-at-least-32-characters");
```

## 4) Docs/runbook updates

Updated:
- `auth-service/README.md`
- `Interview notes/project/04-my question/auth service docs/Auth API Runbook.md`

Now includes PowerShell commands to set required env vars before startup.
