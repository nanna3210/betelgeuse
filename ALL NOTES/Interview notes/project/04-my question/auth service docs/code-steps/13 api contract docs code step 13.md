# 13 API Contract Docs Code Step 13

This step freezes auth API contract and documents it via OpenAPI/Swagger.

## 1) OpenAPI dependency

Added in `auth-service/pom.xml`:

```xml
<dependency>
  <groupId>org.springdoc</groupId>
  <artifactId>springdoc-openapi-starter-webmvc-ui</artifactId>
  <version>2.8.5</version>
</dependency>
```

## 2) OpenAPI config bean

New file:
- `src/main/java/com/sribank/authservice/config/OpenApiConfig.java`

Defines service title, description, version, contact/license metadata.

## 3) Controller contract annotations

Updated:
- `src/main/java/com/sribank/authservice/interfaces/rest/controller/AuthController.java`

Added:
- `@Tag`
- `@Operation`
- `@ApiResponses`

Documented responses for register/login/refresh/logout/me/admin ping including error-model mapping.

## 4) Swagger and docs paths + security allowlist

Updated:
- `src/main/resources/application.yml`
  - `/api-docs`
  - `/swagger-ui.html`
- `src/main/java/com/sribank/authservice/config/SecurityConfig.java`
  - permit `/api-docs/**`, `/swagger-ui.html`, `/swagger-ui/**`

## 5) Contract/runbook docs

Added:
- `Interview notes/project/04-my question/auth service docs/Auth API Runbook.md`

Includes startup, verification flow, role check, lockout check, observability check, and finalized `AUTH_*` error code list.
