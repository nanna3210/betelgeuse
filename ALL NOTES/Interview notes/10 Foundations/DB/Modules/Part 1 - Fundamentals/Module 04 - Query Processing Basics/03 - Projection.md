---
notion_page_id: 3f5db6aa-17a8-81e3-8387-fcb73af7a402
---
# Projection

## Summary
Projection selects columns. It reduces output size but does not always reduce I/O.

## Example
```sql
SELECT user_id, email FROM users;
```

## Key Performance Insight
Projection reduces network payload but the storage engine may still read full rows unless a covering index exists.

## Covering Index Example
```sql
CREATE INDEX idx_users_email ON users(email);
SELECT email FROM users;
```
This can be index-only scan if the engine supports it.

## EXPLAIN Check
Look for "Using index" in MySQL EXPLAIN to confirm a covering index.

## Mini-Lab
1. Run SELECT email FROM users.
2. Add index on email.
3. Compare EXPLAIN and query time.

## Interview Questions
- What is an index-only scan?
- When does projection reduce disk I/O?

## Mermaid: Projection
```mermaid
flowchart LR
  A[Full Row] --> B[Select Columns]
  B --> C[Result Set]
```


