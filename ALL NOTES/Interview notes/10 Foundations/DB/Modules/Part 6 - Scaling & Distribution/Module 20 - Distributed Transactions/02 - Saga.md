---
notion_page_id: 3f5db6aa-17a8-8119-b138-fc2a10d79e3c
---
# Saga

## Summary
Saga breaks a large transaction into smaller steps with compensating actions.

## Mermaid
```mermaid
flowchart LR
  A[Step 1] --> B[Step 2]
  B --> C[Step 3]
  C --> D[Success]
  C --> E[Compensate Step 2]
  E --> F[Compensate Step 1]
```

## Interview Questions
- Why are sagas used instead of 2PC?
- What is a compensating transaction?
