---
notion_page_id: 3f5db6aa-17a8-81a0-9702-f1b0e5fe15b5
---
# Master-Slave Replication

## Summary
A single primary (master) handles writes, and replicas (slaves) apply the changes.

## Mermaid
```mermaid
flowchart LR
  A[Primary] --> B[Replica 1]
  A --> C[Replica 2]
```

## Interview Questions
- Why are writes usually only on primary?
- What happens if the primary fails?
