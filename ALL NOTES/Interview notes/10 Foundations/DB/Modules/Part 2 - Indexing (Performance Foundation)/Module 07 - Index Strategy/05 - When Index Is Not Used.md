---
notion_page_id: 3f5db6aa-17a8-8171-8e49-cfdf13c0cdbe
---
# When Index Is Not Used

## Summary
Even with an index, the optimizer may choose a full table scan.

## Common Reasons
- Low selectivity
- Function on column (e.g., WHERE LOWER(email) = 'x')
- Type mismatch
- Small table
- Outdated statistics

## Mermaid: Index Skipped
```mermaid
flowchart LR
  A[Index Exists] --> B[Optimizer Checks]
  B --> C[Index Used]
  B --> D[Full Scan Chosen]
```

## Mini-Lab
1. Create index on email.
2. Query using LOWER(email).
3. Observe index is not used.

## Interview Questions
- Why does a function on a column disable index use?
- How do statistics affect index selection?
