---
notion_page_id: 3f5db6aa-17a8-8173-ab9d-e6954413b719
---
# Page Size (8KB / 16KB)

## Summary
Page size is the fixed block size the database uses for I/O. It impacts cache efficiency and performance.

## Key Tradeoffs
- Smaller pages: less wasted space, more I/O operations.
- Larger pages: fewer I/O operations, more internal waste for sparse rows.

```mermaid
flowchart LR
  A[Small Page] --> B[More I/O]
  A --> C[Less Waste]
  D[Large Page] --> E[Fewer I/O]
  D --> F[More Waste]
```

## Beginner Math
Assume:
- Page size = 8KB = 8192 bytes
- Row size = 200 bytes

Rows per page = 8192 / 200 = 40 rows
Rows per 1,000,000 row table = 1,000,000 / 40 = 25,000 pages

Full table scan = 25,000 page reads

## What Happens Internally
- Buffer cache stores pages, not rows.
- Larger pages mean fewer cache entries.
- Page size affects index node fan-out.

## Lab Exercise
1. Estimate row size for a table.
2. Compute how many rows fit per page.
3. Estimate page reads for full scan.

## Interview Questions
- Why might 16KB be better than 8KB?
- How does page size affect index depth?
- How does page size affect buffer cache?
