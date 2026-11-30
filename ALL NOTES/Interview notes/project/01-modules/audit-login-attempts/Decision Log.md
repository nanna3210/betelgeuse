---
notion_page_id: 3f5db6aa-17a8-815b-9ad5-e22fd4126f30
---
# Audit Login Attempts - Decision Log

- Date: 2026-02-23
- Feature/Module: Auth login auditing
- Decision: persist every login attempt with reason and timestamp.
- Alternatives: log only failures, or no DB auditing.
- Why chosen: enables better security analytics and future lock policies.
- Why not alternatives: weaker visibility and harder forensic analysis.
- Impact: small extra write on login path, strong operational value.
- Code references: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/LoginUseCase.java`
