---
notion_page_id: 3f5db6aa-17a8-81b2-82b3-d5a397bf274c
---
# Admin Role Management

## Purpose
Provide a controlled, auditable way for an existing administrator to promote another user to `ROLE_ADMIN` without needing direct database access or manual SQL.

## Endpoint
- `POST /api/v1/auth/admin/users/{userId}/promote` (requires `Authorization` header with an admin JWT).

The controller simply calls `PromoteUserToAdminUseCase`, which loads the `AuthUser`, assigns the `ADMIN` role through `AuthUserRepository.assignRole`, and returns the role snapshot for verification.

## Verification
Once promoted, the same admin token can call `GET /api/v1/auth/admin/ping` or the new `/api/v1/users/profiles` search endpoint to confirm the promoted account can access admin-only flows (the PMP `Promote to Admin` request also returns the user’s roles in the response).

## Questions
- Should we log a dedicated audit entry for role escalations?
- Would `ROLE_ADMIN` ever be scoped per tenant, or is it global today?
