---
notion_page_id: 3f5db6aa-17a8-81f6-8063-cd381ba14396
---
# Partial Index

## Summary
A partial index indexes only rows that satisfy a predicate. This is common in PostgreSQL.

## Example
```sql
CREATE INDEX idx_active_users ON users(email) WHERE active = 1;
```

## Mermaid: Partial Index
```mermaid
flowchart LR
  A[All Rows] --> B[Predicate: active=1]
  B --> C[Indexed Subset]
```

## Why It Matters
- Smaller index
- Faster lookups for common predicates

## Mini-Lab
1. Create a partial index on active users.
2. Query active users and check EXPLAIN.

## Interview Questions
- When should you use partial indexes?
- Why are partial indexes smaller?
