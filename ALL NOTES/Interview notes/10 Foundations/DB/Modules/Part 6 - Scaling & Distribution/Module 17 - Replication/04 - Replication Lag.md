---
notion_page_id: 3f5db6aa-17a8-8190-b38f-d93243f74b85
---
# Replication Lag

## Summary
Replication lag is the delay between changes on primary and their appearance on replicas.

## Mermaid
```mermaid
flowchart LR
  A[Write on Primary] --> B[Apply on Replica]
  B --> C[Lag Time]
```

## Interview Questions
- What causes replication lag?
- How does lag affect read consistency?
