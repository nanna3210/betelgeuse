---
notion_page_id: 3f5db6aa-17a8-8149-be4b-d2650ba0380b
---
# Logical Execution Order

## Summary
SQL is executed in a fixed logical order. Understanding it prevents logic bugs and explains why some clauses can’t see aliases.

Logical order:
1. FROM
2. WHERE
3. GROUP BY
4. HAVING
5. SELECT
6. ORDER BY
7. LIMIT

## Logical vs Physical
- Logical: guaranteed result semantics
- Physical: how the optimizer actually executes

## Example
```sql
SELECT city, COUNT(*) AS cnt
FROM users
WHERE city IS NOT NULL
GROUP BY city
HAVING COUNT(*) > 1
ORDER BY cnt DESC
LIMIT 5;
```

## Dry Run (Logical)
1. FROM users
2. WHERE city IS NOT NULL
3. GROUP BY city
4. HAVING count > 1
5. SELECT city, cnt
6. ORDER BY cnt DESC
7. LIMIT 5

## EXPLAIN (What You Might See)
- Full scan or index scan on users
- Hash aggregate or sort aggregate
- Filesort for ORDER BY

## Common Mistake: Alias in WHERE
```sql
SELECT city AS c FROM users WHERE c = 'Delhi';
```
Fails because WHERE runs before SELECT.

Fix with subquery:
```sql
SELECT * FROM (
  SELECT city AS c FROM users
) t
WHERE c = 'Delhi';
```

## Performance Insight
- WHERE filters can be pushed down before joins.
- ORDER BY may be avoided if index order matches.

## Mini-Lab
1. Run a GROUP BY query.
2. Compare EXPLAIN before and after adding an index on the group key.

## Interview Questions
- Why can SELECT alias be used in ORDER BY but not WHERE?
- How does predicate pushdown improve performance?

## Mermaid: Execution Order
```mermaid
flowchart LR
  A[FROM] --> B[WHERE]
  B --> C[GROUP BY]
  C --> D[HAVING]
  D --> E[SELECT]
  E --> F[ORDER BY]
  F --> G[LIMIT]
```


