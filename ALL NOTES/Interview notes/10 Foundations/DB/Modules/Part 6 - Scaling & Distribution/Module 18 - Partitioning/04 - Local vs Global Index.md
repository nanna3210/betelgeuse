---
notion_page_id: 3f5db6aa-17a8-817a-8647-df22a6ea6fdf
---
# Local vs Global Index

## Summary
Local indexes are per-partition. Global indexes span all partitions.

## Mermaid
```mermaid
flowchart LR
  A[Partition] --> B[Local Index]
  C[All Partitions] --> D[Global Index]
```

## Interview Questions
- Why are global indexes harder to maintain?
- When are local indexes preferred?
