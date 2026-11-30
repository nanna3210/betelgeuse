---
notion_page_id: 3f5db6aa-17a8-81e7-bbc2-f81e909be309
---
# DTO vs Entity - Questions

- Q: Why not return `AuthUser` directly from controller?
- Short answer: because domain model should stay internal.
- Deep answer: direct exposure leaks internal state and makes API contracts unstable.
- Example: controller returns `AuthResponse`, not `AuthUser`.
- Related code path: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/interfaces/rest/controller/AuthController.java`
- Interview framing: "DTOs isolate API contracts from domain changes and reduce security risks."
