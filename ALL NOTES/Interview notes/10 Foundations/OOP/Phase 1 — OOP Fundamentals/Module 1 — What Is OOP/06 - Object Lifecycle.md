---
notion_page_id: 3f5db6aa-17a8-8199-b497-f882187e721c
---
# Object Lifecycle

## Summary
Objects are created, used, become unreachable, and collected.

## Key Ideas
- new allocates
- references keep alive
- GC frees unreachable

## Mini Lab
Create object inside a block and drop reference; force GC conceptually.

## Diagram
```mermaid
flowchart LR
  A[new] --> B[reachable]
  B --> C[unreachable]
  C --> D[GC]
```
