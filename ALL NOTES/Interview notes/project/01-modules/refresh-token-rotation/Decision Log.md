---
notion_page_id: 3f5db6aa-17a8-8157-a98f-e56171b1afde
---
# Refresh Token Rotation - Decision Log

- Date: 2026-02-23
- Feature/Module: Auth refresh endpoint
- Decision: use refresh token rotation with DB-backed revocation.
- Alternatives: long-lived reusable refresh token.
- Why chosen: stronger security and replay resistance.
- Why not alternatives: compromised token remains usable for too long.
- Impact: slightly more DB writes, better token hygiene.
- Code references: `sri bank/services/auth-service/src/main/resources/db/migration/V2__create_refresh_token.sql`
