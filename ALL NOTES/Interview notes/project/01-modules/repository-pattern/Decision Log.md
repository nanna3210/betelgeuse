---
notion_page_id: 3f5db6aa-17a8-8159-92dd-ccf1570331d5
---
# Repository Pattern - Decision Log

- Date: 2026-02-22
- Feature/Module: Auth Service persistence migration
- Decision: Keep domain repository + JPA adapter layering.
- Alternatives: call Spring Data repository directly from use-case.
- Why chosen: stronger architecture boundaries and cleaner tests.
- Why not alternatives: use-case would become persistence-aware.
- Impact: easier refactoring and technology changes.
- Code references: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/domain/repository/AuthUserRepository.java`
