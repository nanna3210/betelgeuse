---
notion_page_id: 3f5db6aa-17a8-81b2-b836-e7cde25831be
---
# 05 Startup Wiring Diagram Step 5

## Spring Boot Startup and DB Init

```mermaid
flowchart TD
    A[AuthServiceApplication.main] --> B[Spring Boot Context Init]
    B --> C[Read application.yml]
    C --> D[Datasource config]
    C --> E[JWT config]

    B --> F[Flyway auto-run]
    F --> G[V1 auth_user]
    F --> H[V2 refresh_token]
    F --> I[V3 login_attempt]

    B --> J[JPA EntityManagerFactory]
    J --> K[AuthUserJpaEntity mapping]
    J --> L[RefreshTokenJpaEntity mapping]
    J --> M[LoginAttemptJpaEntity mapping]

    B --> N[Bean wiring]
    N --> O[Controllers]
    N --> P[UseCases]
    N --> Q[Adapters]
    N --> R[Spring Data repositories]

    O --> P
    P --> Q
    Q --> R
    R --> S[(MySQL)]
```
