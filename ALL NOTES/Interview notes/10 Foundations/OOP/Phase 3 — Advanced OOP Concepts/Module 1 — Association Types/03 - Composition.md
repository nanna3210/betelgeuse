---
notion_page_id: 3f5db6aa-17a8-816a-b341-e2de207f17a8
---
# Composition

## Summary
Strong ownership; part lifecycle tied to whole.

## Key Ideas
- part cannot exist alone
- strong coupling
- use for invariants

## Mini Lab
Order owns OrderLine objects.

## Diagram
```mermaid
flowchart LR
  A[Order] *-- B[OrderLine]
```
