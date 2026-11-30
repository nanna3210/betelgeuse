---
notion_page_id: 3f5db6aa-17a8-81bf-b47d-c65baf5949ae
---
# Repeatable Read

## Summary
Ensures that if you read a row once, subsequent reads return the same row data.

## Prevents
- Dirty reads
- Non-repeatable reads

## Allows
- Phantom reads (in some systems)

## Mermaid
```mermaid
flowchart LR
  A[T1 reads row] --> B[T1 reads same row again]
  B --> C[Same value]
```

## Interview Questions
- Why can phantoms still happen?
- How does MVCC help here?
