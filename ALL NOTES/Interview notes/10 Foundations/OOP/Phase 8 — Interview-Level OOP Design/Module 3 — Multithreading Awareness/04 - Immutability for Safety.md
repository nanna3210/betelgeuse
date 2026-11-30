---
notion_page_id: 3f5db6aa-17a8-812e-bce6-c16f6b4d6bdd
---
# Immutability for Thread Safety

## Summary
Immutable objects are safe to share across threads.

## Key Ideas
- no state changes
- safe publication
- avoid locks

## Mini Lab
Share immutable config across threads.

## Diagram
```mermaid
flowchart LR
  A[Immutable] --> B[Safe Sharing]
```
