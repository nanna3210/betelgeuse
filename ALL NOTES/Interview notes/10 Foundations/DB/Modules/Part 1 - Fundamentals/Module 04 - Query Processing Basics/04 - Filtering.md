---
notion_page_id: 3f5db6aa-17a8-8120-bf2c-d036cb5509b5
---
# Filtering

## Summary
Filtering removes rows early and is the biggest lever for performance.

## Example
```sql
SELECT * FROM users WHERE city = 'Delhi';
```

## Index Impact
- Without index: full scan
- With index: range or ref lookup

```sql
CREATE INDEX idx_users_city ON users(city);
```

## Predicate Pushdown
Optimizer pushes filters as low as possible to reduce data before joins or aggregations.

## Mini-Lab
1. Run filter without index.
2. Add index.
3. Compare EXPLAIN plan and number of rows scanned.

## Interview Questions
- Why does filtering early help aggregation?
- What is predicate pushdown?

## Mermaid: Filtering
```mermaid
flowchart LR
  A[All Rows] --> B[WHERE Condition]
  B --> C[Matched Rows]
```


