---
notion_page_id: 3f5db6aa-17a8-81b4-8cb8-f75a153df413
---
# Grouping

## Summary
Grouping buckets rows before aggregation. It is a memory-intensive step.

## Example
```sql
SELECT city, COUNT(*)
FROM users
GROUP BY city;
```

## Performance Note
- Group by on indexed column is faster.
- Group by on low-cardinality columns uses small hash tables.

## HAVING vs WHERE
- WHERE filters rows before grouping
- HAVING filters groups after aggregation

## Mini-Lab
1. Group by city with and without index.
2. Compare EXPLAIN output and temp table usage.

## Interview Questions
- Why is GROUP BY expensive on high-cardinality columns?
- How does indexing help GROUP BY?

## Mermaid: Grouping
```mermaid
flowchart TD
  A[Rows] --> B[Group by Key]
  B --> C[Aggregate per Group]
```


