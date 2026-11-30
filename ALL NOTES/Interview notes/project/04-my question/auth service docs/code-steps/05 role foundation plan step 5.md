---
notion_page_id: 3f5db6aa-17a8-818f-9cf7-e69dbb9919a2
---
# 05 Role Foundation Plan Step 5

Step 9 is a design/planning step. No production code changes were made yet in this step.

## Planned code changes (next implementation)

1. Add role model in domain:
- `Role` aggregate/value
- `UserRole` association

2. Add DB migrations:
- `V4__create_role.sql`
- `V5__create_user_role.sql`
- seed `USER`, `ADMIN`

3. Add persistence adapters:
- role repositories and mapping

4. Token enrichment:
- include roles in JWT access token claims

5. Authorization policies:
- map roles to `GrantedAuthority`
- admin protected sample endpoint (expect 403 for non-admin)

## Why this is a separate step

- Keeps Step 8 focused only on authentication (who are you?).
- Step 9 adds authorization (what are you allowed to do?).
