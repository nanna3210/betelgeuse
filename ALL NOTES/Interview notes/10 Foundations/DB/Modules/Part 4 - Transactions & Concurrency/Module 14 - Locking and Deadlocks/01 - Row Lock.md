---
notion_page_id: 3f5db6aa-17a8-8155-b314-de07dcdb138a
---
# Row Lock

## Summary
A row lock protects a single row so concurrent transactions cannot write it at the same time.

## Mermaid
```mermaid
flowchart LR
  A[T1 locks row] --> B[Row Locked]
  B --> C[T2 waits]
```

## Why It Matters
- High concurrency
- Minimal blocking

## Interview Questions
- When does a row lock get released?
- Why are row locks better than table locks?
