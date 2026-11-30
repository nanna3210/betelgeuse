---
notion_page_id: 3f5db6aa-17a8-8173-bc8d-d79abdd404f0
---
# Storage Engine

## Summary
The storage engine handles physical data access: reading pages, writing rows, and maintaining indexes.

## Responsibilities
- Read/write pages
- Manage indexes
- Handle transactions and locking

## Mermaid: Storage Engine
```mermaid
flowchart LR
  A[Execution Engine] --> B[Storage Engine]
  B --> C[Disk/Buffer Cache]
```

## Mini-Lab
1. Run a query twice and observe cache effect.
2. Run EXPLAIN to see if index is used.

## Interview Questions
- How does storage engine differ from execution engine?
- What happens if data is not in cache?
