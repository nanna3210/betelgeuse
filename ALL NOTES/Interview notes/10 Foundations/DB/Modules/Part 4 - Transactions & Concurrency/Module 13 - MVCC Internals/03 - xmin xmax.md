---
notion_page_id: 3f5db6aa-17a8-814c-88c5-cbc9e38eda54
---
# xmin / xmax

## Summary
Row versions carry transaction IDs: xmin (created by) and xmax (deleted by).

## Mermaid: Version Metadata
```mermaid
flowchart TD
  A[Row Version] --> B[xmin = creator]
  A --> C[xmax = deleter]
```

## Interview Questions
- What does xmin represent?
- When is xmax NULL?
