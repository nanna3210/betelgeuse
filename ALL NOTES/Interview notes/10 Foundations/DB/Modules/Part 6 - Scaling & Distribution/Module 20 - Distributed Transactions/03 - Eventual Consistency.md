---
notion_page_id: 3f5db6aa-17a8-8118-9391-e15193df1bd9
---
# Eventual Consistency

## Summary
Eventual consistency means replicas converge over time rather than immediately.

## Mermaid
```mermaid
flowchart LR
  A[Write on Node A] --> B[Replication Lag]
  B --> C[Consistent State Later]
```

## Interview Questions
- Why is eventual consistency common in distributed systems?
- How do applications handle stale reads?
