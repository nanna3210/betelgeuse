---
notion_page_id: 3f5db6aa-17a8-818f-9531-f9ca4d7e0826
---
# Sort Aggregation

## Summary
Sort aggregation sorts rows by group key, then aggregates sequentially.

## Mermaid: Sort Aggregation
```mermaid
flowchart LR
  A[Rows] --> B[Sort by Group Key]
  B --> C[Scan and Aggregate]
  C --> D[Result]
```

## When It Is Used
- Input already sorted
- Hash aggregation not possible

## Interview Questions
- Why does sort aggregation need less memory?
- When is sort aggregation slower than hash?
