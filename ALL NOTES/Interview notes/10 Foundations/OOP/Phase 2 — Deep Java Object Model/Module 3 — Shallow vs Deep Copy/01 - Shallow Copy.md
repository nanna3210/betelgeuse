---
notion_page_id: 3f5db6aa-17a8-81c8-9b68-e877ebf39fd0
---
# Shallow Copy

## Summary
Copies references, not nested objects.

## Key Ideas
- fast
- unsafe for mutable fields
- shared state

## Mini Lab
Clone object with list; edit list from copy.

## Diagram
```mermaid
flowchart LR
  A[Copy] --> B[Shared Nested Ref]
```
