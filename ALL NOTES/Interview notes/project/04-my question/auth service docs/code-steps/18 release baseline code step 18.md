---
notion_page_id: 3f5db6aa-17a8-81e5-80d1-f9174a065e52
---
# 18 Release Baseline Code Step 18

This step defines the auth-service release baseline process.

## 1) Changelog introduced

Added:
- `services/auth-service/CHANGELOG.md`

Contains:
- baseline version `1.0.0-auth-foundation`
- major features delivered
- migration summary (`V1..V6`)

## 2) Release checklist and tag guide

Added:
- `services/auth-service/RELEASE_BASELINE.md`

Includes:
- pre-release checklist
- recommended git commit/tag/push commands
- rollback guidance

## 3) README updated

Updated:
- `services/auth-service/README.md`

Added release baseline references and target tag:
- `auth-service-v1.0.0-foundation`

## 4) Outcome

Auth module now has:
- implementation
- tests/CI gate
- docs
- release process baseline
