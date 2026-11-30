---
notion_page_id: 3f5db6aa-17a8-8166-bf50-f50a31e94270
---
# What Is a Full Table Scan?

## Summary
A full table scan means the database reads every row (and every page) in the table to find matches.

## Visual
```mermaid
flowchart LR
  A[Table File] --> B[Page 1]
  A --> C[Page 2]
  A --> D[Page 3]
  A --> E[Page N]
```

## Example
```sql
SELECT * FROM users WHERE city = 'Delhi';
```
If no index on `city`, the DB must scan all rows.

## Dry Run
1. Read page 1
2. Read page 2
3. Continue until last page
4. Return matching rows

## Why It Happens
- No index exists
- Optimizer estimates most rows match anyway

## Mini-Lab
1. Create users table with 1M rows.
2. Run a filter without index.
3. Observe time.

## Interview Questions
- When is a full table scan acceptable?
- Why does a scan still happen with an index sometimes?
