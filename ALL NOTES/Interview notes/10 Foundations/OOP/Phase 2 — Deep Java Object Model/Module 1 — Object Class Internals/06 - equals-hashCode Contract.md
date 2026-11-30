---
notion_page_id: 3f5db6aa-17a8-81e3-88e2-cb73b4443eba
---
# equals/hashCode Contract

## Summary
Equal objects must have equal hash codes; unequal can share hash.

## Key Ideas
- hash-based collections
- contract violations break maps
- test with HashMap

## Mini Lab
Put equal objects into HashMap and retrieve by key.

## Diagram
```mermaid
flowchart LR
  A[equals] --> B[hashCode] --> C[HashMap]
```
