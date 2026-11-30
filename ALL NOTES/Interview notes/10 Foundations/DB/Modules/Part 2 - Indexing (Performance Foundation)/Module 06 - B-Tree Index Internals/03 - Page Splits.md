---
notion_page_id: 3f5db6aa-17a8-81cc-9c2f-dca14ee49cde
---
# Page Splits

## Summary
A page split happens when a page is full and a new insert needs space. The page divides into two and the tree is updated.

## Mermaid: Page Split
```mermaid
flowchart LR
  A[Full Page] --> B[Split]
  B --> C[Left Page]
  B --> D[Right Page]
```

## Why It Matters
- Page splits cause extra I/O
- Random inserts can trigger frequent splits

## Mini-Lab
1. Insert sequential keys into a B-Tree table.
2. Insert random keys and compare performance.

## Interview Questions
- Why do random inserts cause more splits?
- How do page splits affect performance?
