---
notion_page_id: 3f5db6aa-17a8-8146-b49d-eaf34822cb9d
---
# Sorting

## Summary
Sorting orders results and can be expensive due to memory and disk usage.

## Example
```sql
SELECT full_name, city
FROM users
ORDER BY full_name;
```

## Performance Note
- If an index matches ORDER BY, sorting is avoided.
- If not, MySQL uses filesort and may spill to disk.

## Mini-Lab
1. Run ORDER BY without index.
2. Add index on full_name.
3. Compare EXPLAIN and temp table usage.

## Interview Questions
- Why does ORDER BY cause filesort?
- How can LIMIT reduce sort cost?

## Mermaid: Sorting
```mermaid
flowchart LR
  A[Unsorted Rows] --> B[Sort]
  B --> C[Sorted Rows]
```


