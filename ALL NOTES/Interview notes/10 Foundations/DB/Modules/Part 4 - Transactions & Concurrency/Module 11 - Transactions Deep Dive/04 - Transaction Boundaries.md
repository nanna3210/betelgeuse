---
notion_page_id: 3f5db6aa-17a8-81e7-8640-d511afec5447
---
# Transaction Boundaries

## Summary
Transaction boundaries define when a transaction starts and ends.

## Example
```sql
BEGIN;
-- statements
COMMIT;
```

## Key Points
- Autocommit mode wraps each statement in its own transaction.
- Explicit BEGIN/COMMIT groups multiple statements.

## Mermaid: Boundaries
```mermaid
flowchart LR
  A[BEGIN] --> B[Statements]
  B --> C[COMMIT/ROLLBACK]
```

## Interview Questions
- What is autocommit?
- Why should boundaries be explicit in some cases?
