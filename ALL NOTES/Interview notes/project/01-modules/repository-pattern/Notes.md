---
notion_page_id: 3f5db6aa-17a8-81af-ac9b-ff1bb9d8a65f
---
# Repository Pattern

## What

Repository pattern hides persistence details behind domain-focused interfaces.

## In this project

- Domain interface: `AuthUserRepository`
- Adapter implementation: `JpaAuthUserRepositoryAdapter`
- Spring Data detail: `SpringDataAuthUserRepository`

## Why

- Use cases depend on business contract, not on JPA API.
- Easy to replace implementation (in-memory, JPA, external store).
- Better testing and maintainability.

## Rule

Use cases should depend on repository interfaces in `domain/repository` only.
