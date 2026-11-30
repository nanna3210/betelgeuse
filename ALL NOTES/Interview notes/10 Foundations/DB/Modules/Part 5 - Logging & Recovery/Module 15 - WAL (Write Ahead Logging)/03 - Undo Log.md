---
notion_page_id: 3f5db6aa-17a8-8190-b3af-ede320432bb2
---
# Undo Log

## Summary
Undo logs record changes needed to roll back uncommitted transactions.

## Mermaid
```mermaid
flowchart LR
  A[Uncommitted Tx] --> B[Undo Log]
  B --> C[Rollback]
```

## Interview Questions
- When is undo log used?
- How does undo relate to MVCC?
