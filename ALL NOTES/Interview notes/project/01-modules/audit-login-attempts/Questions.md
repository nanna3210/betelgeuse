---
notion_page_id: 3f5db6aa-17a8-8198-a5a3-defa37e7dc6a
---
# Audit Login Attempts - Questions

- Q: Why track successful logins too?
- Short answer: for complete timeline and anomaly detection.
- Deep answer: success data helps compare suspicious failure bursts against normal login patterns and identify compromised accounts.
- Example: repeated failures followed by success from same username.
- Related code path: `sri bank/services/auth-service/src/main/java/com/sribank/authservice/application/usecase/LoginUseCase.java`
- Interview framing: "We persist both failed and successful attempts for better security observability and policy enforcement."
