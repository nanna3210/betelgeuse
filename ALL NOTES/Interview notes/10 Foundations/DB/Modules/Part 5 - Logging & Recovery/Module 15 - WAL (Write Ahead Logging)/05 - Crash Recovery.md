---
notion_page_id: 3f5db6aa-17a8-8185-bff6-e523fd89b537
---
# Crash Recovery

## Summary
Crash recovery uses WAL to restore the database to a consistent state.

## Steps
1. Read last checkpoint
2. Redo committed transactions
3. Undo incomplete transactions

## Mermaid
```mermaid
flowchart TD
  A[Crash] --> B[Read Checkpoint]
  B --> C[Redo]
  C --> D[Undo]
  D --> E[Consistent DB]
```

## Interview Questions
- Why is WAL enough to recover?
- What is the difference between redo and undo?
