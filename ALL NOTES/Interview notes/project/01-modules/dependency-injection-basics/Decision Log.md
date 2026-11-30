---
notion_page_id: 3f5db6aa-17a8-813a-914d-e20a6a9bcfc0
---
# Dependency Injection Basics - Decision Log

- Date: 2026-02-22
- Feature/Module: Auth Service Day 1
- Decision: Use constructor injection across controller/use-case/config classes.
- Alternatives: field injection, setter injection.
- Why chosen: explicit dependencies and testability.
- Why not alternatives: hidden coupling and weaker invariants.
- Impact: cleaner architecture and easier unit testing.
- Code references: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/interfaces/rest/controller/AuthController.java`
