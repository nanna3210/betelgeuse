---
notion_page_id: 3f5db6aa-17a8-81ee-91f4-f63c850c83b3
---
# What Is Cardinality?

## Summary
Cardinality is the number of distinct values in a column. It strongly affects index usefulness.

## Example
- `city` column has 5 distinct values → low cardinality
- `email` column has 1,000,000 distinct values → high cardinality

## Mermaid: Cardinality Impact
```mermaid
flowchart LR
  A[Low Cardinality] --> B[Less Selective]
  C[High Cardinality] --> D[More Selective]
```

## Why It Matters
- Low-cardinality indexes are often ignored
- High-cardinality indexes are very useful

## Mini-Lab
1. Create table with a `status` column (few values).
2. Index it and check EXPLAIN.
3. Compare with index on `email`.

## Interview Questions
- Why are low-cardinality indexes less useful?
- How does cardinality affect query plans?
