---
notion_page_id: 3f5db6aa-17a8-8185-b4a9-c83bbe460dc8
---
# DTO vs Entity - Decision Log

- Date: 2026-02-22
- Feature/Module: Auth Service Day 1
- Decision: Keep separate request/response DTOs and domain model.
- Alternatives: use entity as request/response directly.
- Why chosen: cleaner boundaries and security.
- Why not alternatives: contract leakage and accidental data exposure.
- Impact: better versioning and safer APIs.
- Code references: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/interfaces/rest/request/RegisterRequest.java`
