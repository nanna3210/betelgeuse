---
notion_page_id: 3f5db6aa-17a8-8169-ac84-c133d2302628
---
# Table Lock

## Summary
A table lock blocks access to the entire table.

## Mermaid
```mermaid
flowchart LR
  A[T1 locks table] --> B[Table Locked]
  B --> C[T2 blocked]
```

## Why It Matters
- Simple but reduces concurrency
- Often used for DDL

## Interview Questions
- Why do DDL operations take table locks?
- When is table lock acceptable?
