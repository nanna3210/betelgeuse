---
notion_page_id: 3f5db6aa-17a8-81bd-9b7e-e01261c116bd
---
# Serializable

## Summary
Highest isolation. Transactions behave as if executed one after another.

## Prevents
- Dirty reads
- Non-repeatable reads
- Phantom reads

## Mermaid
```mermaid
flowchart LR
  A[T1] --> B[T2]
  B --> C[T3]
```

## Interview Questions
- Why is Serializable slow?
- How do databases enforce serializability?
