---
notion_page_id: 3f5db6aa-17a8-819b-ab98-e3a59e82643f
---
# Token Revocation - Questions

- Q: Why store refresh token in DB when access token is stateless?
- Short answer: to control revocation and session lifecycle.
- Deep answer: DB-backed refresh tokens allow explicit invalidation, while access tokens remain short-lived and stateless.
- Example: logout revokes refresh token record.
- Related code path: `sri bank/services/auth-service/src/main/resources/db/migration/V2__create_refresh_token.sql`
- Interview framing: "Stateful refresh + stateless access gives practical security and scalability balance."
