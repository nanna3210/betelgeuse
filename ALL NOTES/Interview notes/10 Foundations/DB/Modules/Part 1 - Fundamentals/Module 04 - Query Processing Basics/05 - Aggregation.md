---
notion_page_id: 3f5db6aa-17a8-81e1-99ee-cc74587f965d
---
# Aggregation

## Summary
Aggregation collapses many rows into summary values.

## Example
```sql
SELECT COUNT(*) FROM users;
```

## Performance Note
Aggregation may use:
- Hash aggregate (fast, memory-heavy)
- Sort aggregate (slower, can spill to disk)

## NULL Behavior
- COUNT(*) counts all rows
- COUNT(column) ignores NULL

## Mini-Lab
1. Run GROUP BY with large dataset.
2. Check EXPLAIN for temp tables or filesort.

## Interview Questions
- When does aggregation spill to disk?
- Why is COUNT(*) different from COUNT(column)?

## Mermaid: Aggregation
```mermaid
flowchart LR
  A[Rows] --> B[Aggregate Function]
  B --> C[Single Value]
```


