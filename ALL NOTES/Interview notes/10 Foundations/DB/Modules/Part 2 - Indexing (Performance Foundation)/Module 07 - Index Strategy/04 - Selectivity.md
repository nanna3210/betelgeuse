---
notion_page_id: 3f5db6aa-17a8-8103-bc55-d2992ab548c8
---
# Selectivity

## Summary
Selectivity is how well an index filters rows. High selectivity = fewer rows.

## Example
- Email: high selectivity
- Status: low selectivity

## Mermaid: Selectivity
```mermaid
flowchart LR
  A[High Selectivity] --> B[Few Rows]
  C[Low Selectivity] --> D[Many Rows]
```

## Why It Matters
Low selectivity indexes are often ignored by the optimizer.

## Mini-Lab
1. Index `status` column with 3 values.
2. Index `email` column with unique values.
3. Compare EXPLAIN usage.

## Interview Questions
- Why do low selectivity indexes get ignored?
- How do you estimate selectivity?
