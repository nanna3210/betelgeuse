---
notion_page_id: 3f5db6aa-17a8-81a4-a68a-c7d1dd196ae6
---
# Entity Lifecycle - Decision Log

- Date: 2026-02-22
- Feature/Module: Auth Service persistence migration
- Decision: Introduce JPA entity `AuthUserJpaEntity` and keep domain model separate.
- Alternatives: use domain model as JPA entity directly.
- Why chosen: preserves clean architecture boundaries.
- Why not alternatives: framework leakage into domain layer.
- Impact: clearer separation and better maintainability.
- Code references: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/entity/AuthUserJpaEntity.java`
