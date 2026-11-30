---
notion_page_id: 3f5db6aa-17a8-8109-9ba1-d7acd6da9167
---
# DTO vs Entity

## DTO

Data Transfer Object is used at boundaries (API requests/responses).

- Contains transport-focused fields.
- Often includes validation annotations.
- Should not hold persistence behavior.

## Entity/Domain model

Represents core business object and rules.

- Encapsulates domain state and invariants.
- Should not be tightly coupled to REST payload contracts.

## In this project

- Request DTOs: `RegisterRequest`, `LoginRequest`
- Response DTO: `AuthResponse`
- Domain model: `AuthUser`

## Why we separate DTO and entity

- API can evolve without breaking core domain.
- Internal model can change without contract breakage.
- Prevents exposing sensitive fields like password hash.

## Rule

Never expose domain/persistence objects directly in REST APIs.
