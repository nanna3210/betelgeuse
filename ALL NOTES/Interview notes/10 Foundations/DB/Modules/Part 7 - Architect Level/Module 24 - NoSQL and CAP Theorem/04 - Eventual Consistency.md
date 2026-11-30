---
notion_page_id: 3f5db6aa-17a8-81be-9f0b-c3b1c329c182
---
# Eventual Consistency

## Summary
Eventual consistency means replicas converge over time instead of immediately.

## Mermaid
```mermaid
flowchart LR
  A[Write] --> B[Replica Lag]
  B --> C[Converged State]
```

## Interview Questions
- Why is eventual consistency common in NoSQL?
- How do applications handle stale reads?
