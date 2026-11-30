---
notion_page_id: 3f5db6aa-17a8-8180-8697-dd804ac4b0c2
---
# What Is Cost?

## Summary
Cost is the optimizer’s estimated work for a query plan. It is not time, but a relative measure.

## What Cost Includes
- Row count estimates
- I/O operations
- CPU operations

## Mermaid: Cost Model
```mermaid
flowchart TD
  A[Rows] --> B[CPU Cost]
  A --> C[I/O Cost]
  B --> D[Total Cost]
  C --> D
```

## Example
Plan A cost = 100, Plan B cost = 40 → optimizer picks B.

## Why Cost Can Be Wrong
- Outdated statistics
- Skewed data
- Correlated columns

## Mini-Lab
1. Run ANALYZE/UPDATE STATISTICS.
2. Compare EXPLAIN before and after.

## Interview Questions
- Why does optimizer choose a higher cost plan sometimes?
- What causes cost estimates to be wrong?
