---
notion_page_id: 3f5db6aa-17a8-813f-818a-f6959f76596d
---
# Distributed Queries

## Summary
Distributed queries need to fan out to multiple shards and combine results.

## Mermaid
```mermaid
flowchart LR
  A[Query] --> B[Shard 1]
  A --> C[Shard 2]
  A --> D[Shard 3]
  B --> E[Merge Results]
  C --> E
  D --> E
```

## Interview Questions
- Why are distributed queries slower?
- How can scatter-gather be reduced?
