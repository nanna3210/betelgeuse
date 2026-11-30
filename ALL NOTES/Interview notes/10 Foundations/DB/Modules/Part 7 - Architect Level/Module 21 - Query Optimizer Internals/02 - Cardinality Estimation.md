---
notion_page_id: 3f5db6aa-17a8-81b3-905e-d4eb5bddb1c6
---
# Cardinality Estimation

## Summary
Cardinality estimation predicts how many rows will flow through each plan operator.

## Mermaid
```mermaid
flowchart LR
  A[Predicate] --> B[Estimated Rows]
  B --> C[Plan Choice]
```

## Interview Questions
- Why do wrong estimates cause bad plans?
- What data distributions break estimates?
