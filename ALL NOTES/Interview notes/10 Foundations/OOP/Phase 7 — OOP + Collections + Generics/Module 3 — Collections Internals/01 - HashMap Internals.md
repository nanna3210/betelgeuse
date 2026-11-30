---
notion_page_id: 3f5db6aa-17a8-8145-bee1-dbaf0dbdd26e
---
# HashMap Internals

## Summary
HashMap uses buckets with hashing and collision handling.

## Key Ideas
- hash -> index
- buckets store nodes
- resize at load factor

## Mini Lab
Create custom key with constant hash and observe collisions.

## Diagram
```mermaid
flowchart LR
  A[Hash] --> B[Bucket] --> C[Node/List]
```
