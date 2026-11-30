---
notion_page_id: 3f5db6aa-17a8-81eb-b432-fb6a1afc195f
---
# Shard Key Selection

## Summary
Shard key determines which shard stores a row. It affects balance and query performance.

## Mermaid
```mermaid
flowchart LR
  A[User ID] --> B[Hash]
  B --> C[Shard]
```

## Interview Questions
- Why is shard key choice critical?
- What makes a good shard key?
