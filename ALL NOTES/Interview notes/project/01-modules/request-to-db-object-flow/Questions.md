---
notion_page_id: 3f5db6aa-17a8-81b6-ac1e-f88e4f1bb1e0
---
# Request to DB Object Flow - Questions

- Q: Where exactly does domain object become JPA entity?
- Short answer: inside `JpaAuthUserRepositoryAdapter.toEntity(...)`.
- Deep answer: use case works with `AuthUser`; adapter converts it to persistence type `AuthUserJpaEntity` before save.
- Example: register flow save path.
- Related code path: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/repository/JpaAuthUserRepositoryAdapter.java`
- Interview framing: "Domain and persistence models are separated and mapped in adapter layer."

- Q: Who executes SQL query in this architecture?
- Short answer: Spring Data/JPA via repository proxy and Hibernate.
- Deep answer: `SpringDataAuthUserRepository` method calls are translated by Spring Data into JPA operations, then Hibernate issues SQL to MySQL.
- Example: `findByUsername` query during login.
- Related code path: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/infrastructure/persistence/repository/SpringDataAuthUserRepository.java`
- Interview framing: "Spring Data proxy + JPA provider handles SQL generation from repository operations."
