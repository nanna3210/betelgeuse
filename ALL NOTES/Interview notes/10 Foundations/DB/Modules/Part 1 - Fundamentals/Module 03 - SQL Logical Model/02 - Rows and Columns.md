---
notion_page_id: 3f5db6aa-17a8-81b3-af92-daf52bc3e9d8
---
# Rows & Columns

## Summary
Rows are records. Columns are attributes. SQL works on sets of rows, not one row at a time.

## Beginner Visual
| user_id | full_name | city |
| --- | --- | --- |
| 1 | Asha Nair | Chennai |
| 2 | Rohan Iyer | Bengaluru |

Row = `1 | Asha Nair | Chennai`
Column = `city`

## Mermaid: Row vs Column
```mermaid
flowchart LR
  A[Table] --> B[Row = One Record]
  A --> C[Column = One Attribute]
```

## Dry Run Example
Query:
```sql
SELECT city FROM users;
```
Logical steps:
1. Read all rows from `users`.
2. Return only the `city` column.

## Why It Matters
- Aggregates (SUM, AVG) operate over sets of rows.
- Filtering (WHERE) reduces sets.

## Mini-Lab
1. Insert 5 rows into `users`.
2. Run `SELECT city FROM users;`.
3. Count number of rows returned vs number of columns returned.

## Common Mistake
Thinking SQL reads one row at a time like a loop. It does not.

## Interview Questions
1. Why is SQL set-based?
2. What is the difference between row and column?
3. Does selecting one column reduce storage I/O?
