---
notion_page_id: 3f5db6aa-17a8-81e4-b9b0-c3956e024367
---
# Merge Join

## Summary
Merge join requires both inputs sorted on the join key, then walks them in order.

## Mermaid: Merge Join
```mermaid
flowchart LR
  A[Sorted Table A] --> B[Pointer A]
  C[Sorted Table B] --> D[Pointer B]
  B --> E[Compare Keys]
  D --> E
  E --> F[Advance Pointer]
```

## When It Is Good
- Inputs already sorted
- Range-friendly joins

## Interview Questions
- Why does merge join need sorted inputs?
- When is merge join better than hash join?
