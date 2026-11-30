---
notion_page_id: 3f5db6aa-17a8-8156-a53a-f99d04541689
---
# Optimizer

## Summary
The optimizer chooses the cheapest execution plan.

## What It Decides
- Join order
- Index usage
- Join algorithms

## Mermaid: Optimizer Stage
```mermaid
flowchart LR
  A[Rewritten Query] --> B[Optimizer]
  B --> C[Execution Plan]
```

## Mini-Lab
1. Run EXPLAIN on a join query.
2. Add an index and compare plan.

## Interview Questions
- Why does join order matter?
- Why can optimizer choose a full scan even if an index exists?
