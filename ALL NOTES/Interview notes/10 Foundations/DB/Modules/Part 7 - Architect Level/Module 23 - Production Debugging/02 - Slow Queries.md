---
notion_page_id: 3f5db6aa-17a8-8176-9320-c1f2f7444f4e
---
# Slow Queries

## Summary
Slow queries may be caused by scans, bad joins, or temp spills.

## Mermaid
```mermaid
flowchart LR
  A[Slow Query] --> B[EXPLAIN]
  B --> C[Bottleneck]
```

## Interview Questions
- What are the first steps in debugging a slow query?
- When is adding an index harmful?
