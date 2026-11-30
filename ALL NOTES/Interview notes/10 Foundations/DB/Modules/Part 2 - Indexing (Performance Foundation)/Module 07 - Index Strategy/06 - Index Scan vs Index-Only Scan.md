---
notion_page_id: 3f5db6aa-17a8-8176-b007-f3bd950f0ec0
---
# Index Scan vs Index-Only Scan

## Summary
Index scan uses index to find row pointers, then fetches rows. Index-only scan uses only the index.

## Mermaid: Scan Types
```mermaid
flowchart LR
  A[Index Scan] --> B[Index Lookup]
  B --> C[Table Row Fetch]

  D[Index-Only Scan] --> E[Index Lookup]
  E --> F[Return Result]
```

## Why It Matters
Index-only scans are faster because they avoid table access.

## Mini-Lab
1. Create covering index.
2. Run EXPLAIN and check for index-only usage.

## Interview Questions
- What is the difference between index scan and index-only scan?
- When is index-only scan possible?
