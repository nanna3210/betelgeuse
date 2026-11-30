---
notion_page_id: 3f5db6aa-17a8-81ce-966d-dc9754641e35
---
# Module Tracker

## Architecture and Engineering Modules

| Module | Status | Notes Path |
|---|---|---|
| Abstract Class vs Interface | Started | `01-modules/abstract-class-interface` |
| Dependency Injection Basics | Started | `01-modules/dependency-injection-basics` |
| DTO vs Entity | Started | `01-modules/dto-vs-entity` |
| SOLID in Spring services | Planned | - |
| Exception handling strategy | Started | `auth-service global exception handler` |
| Validation strategy | Started | `auth-service request DTO validations` |
| JPA mapping strategy | Started | `01-modules/entity-lifecycle` |
| Repository pattern | Started | `01-modules/repository-pattern` |
| Request to DB object flow | Started | `01-modules/request-to-db-object-flow` |
| Refresh token rotation | Started | `01-modules/refresh-token-rotation` |
| Token revocation | Started | `01-modules/token-revocation` |
| Auth exact code documentation | Started | `04-my question/auth service docs/code-steps/01..06` |
| Audit login attempts | Started | `01-modules/audit-login-attempts` |
| JWT filter chain and stateless auth | Started | `auth-service SecurityConfig + JwtAuthenticationFilter` |
| Access token protected endpoint (`/me`) | Started | `auth-service GetCurrentUserUseCase` |
| Role based authorization foundation | Started | `auth-service auth_role/user_role + JWT role claims + admin route` |
| Unit testing (use cases) | Started | `auth-service src/test/java/.../application/usecase` |
| Security testing (MockMvc) | Started | `auth-service src/test/java/.../AuthControllerSecurityTest` |
| Integration testing (Testcontainers + MySQL) | Started | `auth-service src/test/java/.../integration/AuthFlowIntegrationTest` |
| Observability (Correlation ID + error tracing) | Started | `auth-service CorrelationIdFilter + GlobalExceptionHandler logging` |
| Request source tracing (IP + user-agent) | Started | `auth-service CorrelationIdFilter request summary log` |
| Login abuse protection (temporary lockout) | Started | `auth-service LoginUseCase + LoginAttemptRepository policy checks` |
| API contract documentation (OpenAPI/Swagger) | Started | `auth-service OpenApiConfig + AuthController annotations` |
| Controller integration testing (HTTP contract) | Started | `auth-service AuthHttpContractIntegrationTest` |
| Refresh token replay defense (family revocation) | Started | `auth-service RefreshTokenUseCase token-family logic` |
| Secrets/config hardening (env-only secrets) | Started | `auth-service application.yml placeholders + .env.example` |
| CI quality gate (Jenkins + JaCoCo) | Started | `sri bank/Jenkinsfile + auth-service pom jacoco check` |
| Release baseline process (version + changelog + tag) | Started | `auth-service CHANGELOG.md + RELEASE_BASELINE.md` |
| User service foundation (profile create/get) | Started | `services/user-service + 04-my question/user service docs/code-steps/01...` |
| User service security and ownership authorization | Started | `services/user-service security config + user service docs/code-steps/02...` |
| Auth → user profile sync after registration | Started | `services/auth-service + services/user-service docs/code-steps/03...` |
| Transaction management | Planned | - |
| Idempotency | Planned | - |
| Kafka consumers and retries | Planned | - |
| Saga orchestration | Planned | - |
| Multi-tenancy | Planned | - |

## Service Build Tracker

| Service | Status | Target Phase |
|---|---|---|
| Auth Service | In Progress | Phase 1 |
| User Management Service | In Progress | Phase 1 |
| Role and Permission Service | Next | Phase 1 |
| Account Service | Planned | Phase 1 |
| Transaction Service | Planned | Phase 1 |
| Ledger Service | Planned | Phase 1-2 |
| Notification Service | Planned | Phase 1 |
| Fraud Service | Planned | Phase 3 |
| Audit Service | Planned | Phase 3 |
| Payment Orchestrator Service | Planned | Phase 2 |
| API Gateway | Planned | Phase 1 |
| Wallet Service | Planned | Phase 2 |
| Loan Service | Planned | Phase 3 |
| External Gateway Service | Planned | Phase 2 |
| Config and Discovery Service | Planned | Phase 1 |

