---
notion_page_id: 3f5db6aa-17a8-8168-b96a-f4aa2c2c00a9
---
# Dependency Injection Basics - Questions

- Q: Why do we avoid `new` inside controllers?
- Short answer: to keep wiring managed by Spring and preserve testability.
- Deep answer: manual object creation couples high-level modules to concrete implementations and bypasses container lifecycle.
- Example: `AuthController(RegisterUseCase, LoginUseCase)` constructor.
- Related code path: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/interfaces/rest/controller/AuthController.java`
- Interview framing: "Constructor injection makes dependencies explicit and improves maintainability."
