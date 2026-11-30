---
notion_page_id: 3f5db6aa-17a8-8168-8cc8-c8b5d2914866
---
# Covering Index

## Summary
A covering index includes all columns needed by a query so the database can answer using only the index.

## Example
```sql
CREATE INDEX idx_users_email_city ON users(email, city);
SELECT email, city FROM users WHERE email LIKE 'a%';
```

## Mermaid: Covering Index
```mermaid
flowchart LR
  A[Index] --> B[Contains all needed columns]
  B --> C[No table lookup]
```

## Why It Matters
- Avoids extra table reads
- Faster for read-heavy queries

## Mini-Lab
1. Run a query with SELECT columns not in index.
2. Add covering index and re-run.
3. Compare EXPLAIN for "Using index".

## Interview Questions
- What is a covering index?
- When does index-only scan happen?
