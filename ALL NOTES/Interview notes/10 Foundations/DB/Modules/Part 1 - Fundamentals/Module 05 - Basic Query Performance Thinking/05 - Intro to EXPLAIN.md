---
notion_page_id: 3f5db6aa-17a8-81e1-9e40-fa842a62e055
---
# Intro to EXPLAIN

## Summary
EXPLAIN shows how the database plans to execute a query.

## Example
```sql
EXPLAIN SELECT * FROM users WHERE city = 'Delhi';
```

## What to Look For (MySQL)
- `type`: scan type (ALL, range, ref)
- `rows`: estimated rows scanned
- `Extra`: Using index, Using filesort, Using temporary

## Mermaid: EXPLAIN Flow
```mermaid
flowchart LR
  A[SQL Query] --> B[EXPLAIN]
  B --> C[Execution Plan]
```

## Mini-Lab
1. Run EXPLAIN on a query.
2. Add an index.
3. Run EXPLAIN again and compare.

## Interview Questions
- What does `type = ALL` mean?
- Why is `rows` only an estimate?
