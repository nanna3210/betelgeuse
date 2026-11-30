---
notion_page_id: 3f5db6aa-17a8-8139-83f7-c30fa40431f0
---
# Buffer Pool

## Summary
Buffer pool stores frequently accessed pages in memory.

## Mermaid
```mermaid
flowchart LR
  A[Disk Pages] --> B[Buffer Pool]
  B --> C[Queries]
```

## Interview Questions
- Why is buffer pool size important?
- What happens on cache miss?
