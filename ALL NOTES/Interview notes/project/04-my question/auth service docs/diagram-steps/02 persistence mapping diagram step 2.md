---
notion_page_id: 3f5db6aa-17a8-81ea-9f38-e6f6d24b33a8
---
# 02 Persistence Mapping Diagram Step 2

## Domain to JPA Mapping Path

```mermaid
flowchart LR
    A[UseCase] --> B[Domain Repository Interface]
    B --> C[Jpa Adapter]
    C --> D[Spring Data Repository]
    D --> E[Hibernate EntityManager]
    E --> F[(MySQL)]

    C -.maps.-> G[Domain Model]
    C -.maps.-> H[JPA Entity]
```

## LoginAttempt Save Mapping

```mermaid
sequenceDiagram
    participant U as LoginUseCase
    participant Port as LoginAttemptRepository
    participant Ad as JpaLoginAttemptRepositoryAdapter
    participant SD as SpringDataLoginAttemptRepository
    participant DB as login_attempt table

    U->>Port: save(LoginAttempt.failure/success)
    Port->>Ad: interface dispatch
    Ad->>Ad: toEntity(LoginAttempt -> LoginAttemptJpaEntity)
    Ad->>SD: save(LoginAttemptJpaEntity)
    SD->>DB: INSERT login_attempt
    DB-->>SD: persisted row
    SD-->>Ad: LoginAttemptJpaEntity
    Ad->>Ad: toDomain(entity -> LoginAttempt)
    Ad-->>U: LoginAttempt
```
