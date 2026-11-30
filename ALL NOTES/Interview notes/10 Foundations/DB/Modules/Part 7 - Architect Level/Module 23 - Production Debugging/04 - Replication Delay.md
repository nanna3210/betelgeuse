---
notion_page_id: 3f5db6aa-17a8-812b-9684-e3ecfbca13a0
---
# Replication Delay

## Summary
Replication delay means replicas are behind the primary.

## Mermaid
```mermaid
flowchart LR
  A[Primary Writes] --> B[Replica Apply Lag]
```

## Interview Questions
- What causes lag?
- How does lag impact reads?
