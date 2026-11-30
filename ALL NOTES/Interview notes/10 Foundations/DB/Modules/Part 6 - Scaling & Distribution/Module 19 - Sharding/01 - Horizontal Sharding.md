---
notion_page_id: 3f5db6aa-17a8-818d-9229-fbc77ecc851a
---
# Horizontal Sharding

## Summary
Horizontal sharding splits rows across multiple databases by a shard key.

## Mermaid
```mermaid
flowchart LR
  A[Shard Key] --> B[Shard 1]
  A --> C[Shard 2]
  A --> D[Shard 3]
```

## Interview Questions
- Why is sharding used for scaling?
- What are downsides of sharding?
