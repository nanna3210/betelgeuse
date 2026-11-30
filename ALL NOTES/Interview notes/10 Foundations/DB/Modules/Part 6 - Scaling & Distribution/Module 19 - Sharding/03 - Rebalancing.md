---
notion_page_id: 3f5db6aa-17a8-8163-bbf8-fb4e172b8d29
---
# Rebalancing

## Summary
Rebalancing redistributes data when adding or removing shards.

## Mermaid
```mermaid
flowchart LR
  A[New Shard] --> B[Move Data]
  B --> C[Balanced Load]
```

## Interview Questions
- Why is rebalancing expensive?
- How do systems reduce rebalancing impact?
