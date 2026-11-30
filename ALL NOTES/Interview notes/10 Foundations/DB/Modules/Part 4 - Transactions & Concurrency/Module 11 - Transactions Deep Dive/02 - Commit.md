---
notion_page_id: 3f5db6aa-17a8-819a-90e9-d282e6ea4670
---
# Commit

## Summary
COMMIT makes all changes in a transaction permanent.

## Example
```sql
BEGIN;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;
```

## Mermaid: Commit Flow
```mermaid
flowchart LR
  A[Transaction] --> B[COMMIT]
  B --> C[Changes Durable]
```

## Interview Questions
- What happens if the system crashes after COMMIT?
- Why is COMMIT not instantaneous?
