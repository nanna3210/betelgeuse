---
notion_page_id: 3f5db6aa-17a8-81c6-93a7-e62139303cab
---
# Entity Lifecycle - Questions

- Q: Why do we create separate JPA entity and domain model?
- Short answer: to keep domain independent of persistence framework.
- Deep answer: domain model should hold business intent while persistence concerns (annotations/table mapping) stay in infrastructure.
- Example: `AuthUser` vs `AuthUserJpaEntity`.
- Related code path: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/repository/JpaAuthUserRepositoryAdapter.java`
- Interview framing: "We isolate ORM concerns to infrastructure and map to domain for clean boundaries."
