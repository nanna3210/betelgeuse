---
notion_page_id: 3f5db6aa-17a8-81d7-96d8-e8d843917c8b
---
# Read Uncommitted

## Summary
Lowest isolation. Transactions can read uncommitted changes from others.

## Allows
- Dirty reads
- Non-repeatable reads
- Phantom reads

## Mermaid
```mermaid
flowchart LR
  A[T1 writes] --> B[T2 reads before commit]
```

## Interview Questions
- Why is Read Uncommitted rarely used?
- What anomalies are allowed?
