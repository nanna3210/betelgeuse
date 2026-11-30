---
notion_page_id: 3f5db6aa-17a8-81c8-b47b-f2f81b6512e6
---
# Dynamic Method Dispatch

## Summary
JVM chooses the overridden method based on actual instance.

## Key Ideas
- enables polymorphism
- base APIs
- loose coupling

## Mini Lab
Store different subclasses in a list and call common method.

## Diagram
```mermaid
flowchart LR
  A[Call] --> B[Runtime target]
```
