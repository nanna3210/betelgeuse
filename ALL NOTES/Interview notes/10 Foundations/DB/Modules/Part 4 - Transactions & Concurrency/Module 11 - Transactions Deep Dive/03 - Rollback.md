---
notion_page_id: 3f5db6aa-17a8-818d-b7f6-cb6a1b39582f
---
# Rollback

## Summary
ROLLBACK cancels all changes in a transaction.

## Example
```sql
BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
ROLLBACK;
```

## Mermaid: Rollback Flow
```mermaid
flowchart LR
  A[Transaction] --> B[ROLLBACK]
  B --> C[Changes Discarded]
```

## Interview Questions
- What happens to locks after rollback?
- How does rollback affect WAL?
