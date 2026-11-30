---
notion_page_id: 3f5db6aa-17a8-81ff-9264-c5d6311c886d
---
# Dependency Inversion Principle (DIP)

## Summary
Depend on abstractions, not concrete classes.

## Key Ideas
- constructor injection
- mockable
- loose coupling

## Mini Lab
Inject NotificationSender into OrderService.

## Diagram
```mermaid
flowchart LR
  A[High-level] --> B[Abstraction] --> C[Low-level]
```
