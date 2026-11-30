---
notion_page_id: 3f5db6aa-17a8-8116-9964-f169121e348f
---
# Nested Loop Join

## Summary
Nested loop join compares each row in one table to rows in the other. It is simple and works well when one table is small or indexed.

## Mermaid: Nested Loop
```mermaid
flowchart LR
  A[Outer Table Rows] --> B[Loop]
  B --> C[Probe Inner Table]
  C --> D[Match]
```

## When It Is Good
- Small outer table
- Index on join column in inner table

## Example
```sql
SELECT * FROM users u
JOIN orders o ON u.user_id = o.user_id;
```

## Interview Questions
- Why is nested loop slow for large tables?
- How does an index improve it?
