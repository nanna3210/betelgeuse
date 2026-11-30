# 15 Refresh Token Replay Defense Code Step 15

This step adds token-family based replay detection and containment.

## 1) Schema update

New migration:
- `src/main/resources/db/migration/V6__refresh_token_family_tracking.sql`

Adds:
- `family_id` (non-null)
- `parent_token_id` (nullable)
- index on `family_id`

Backfill:
- existing rows set `family_id = id`

## 2) Domain model enrichment

Updated:
- `RefreshToken` now includes:
  - `familyId`
  - `parentTokenId`

New constructors:
- `issueNewFamily(...)`
- `issueInFamily(...)`

## 3) Repository capabilities

`RefreshTokenRepository` now supports:
- `findByToken(...)` (includes revoked tokens)
- `revokeByFamilyId(...)`

Spring Data adapter implements both.

## 4) Rotation behavior

`AuthTokenIssueService` now supports:
- issuing token in same family when rotating
- parent token link stored in `parentTokenId`

## 5) Replay detection behavior

`RefreshTokenUseCase` changes:
- fetch by token (not only active)
- if token is already revoked:
  - revoke entire token family
  - throw `RefreshTokenReuseDetectedException`
- if subject mismatch:
  - revoke entire family
- if valid:
  - revoke used token
  - issue next token in same family

## 6) API error mapping

New exception:
- `RefreshTokenReuseDetectedException`

Mapped in `GlobalExceptionHandler` to:
- `401 AUTH_REFRESH_TOKEN_REUSE_DETECTED`

## 7) Tests updated

- `RefreshTokenUseCaseTest`:
  - added revoked-token replay test
  - updated family-aware expectations
- `AuthFlowIntegrationTest`:
  - verifies reuse of old revoked token revokes latest active token in same family
