---
notion_page_id: 3f5db6aa-17a8-81cd-9804-e10631e149c9
---
# Tree Height

## Summary
Tree height determines how many page reads are needed to find a row.

## Example
If height = 3:
- Root → Internal → Leaf
= 3 page reads (ignoring cache).

## Mermaid: Height Example
```mermaid
flowchart TD
  A[Root] --> B[Level 2]
  B --> C[Leaf]
```

## Why It Matters
- Shorter trees = faster searches
- Page size affects fan-out and height

## Interview Questions
- Why does larger page size reduce height?
- What factors increase tree height?
