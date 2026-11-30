---
notion_page_id: 3f5db6aa-17a8-81fe-a3bd-d22c608add2b
---
# Repository Pattern - Questions

- Q: Why not inject `JpaRepository` directly into use-case?
- Short answer: it couples application logic to persistence layer.
- Deep answer: repository interface in domain allows switching implementation without changing use-case code.
- Example: `LoginUseCase` depends on `AuthUserRepository`.
- Related code path: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/LoginUseCase.java`
- Interview framing: "Repository abstraction keeps business logic independent from data access frameworks."
