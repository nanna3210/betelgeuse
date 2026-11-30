---
notion_page_id: 3f5db6aa-17a8-811a-aacd-fff09917662d
---
# ACID (Deep)

## Summary
ACID guarantees correctness in transactional systems.

## Atomicity
All operations in a transaction succeed or none do.

## Consistency
A transaction moves the DB from one valid state to another.

## Isolation
Concurrent transactions do not see intermediate states.

## Durability
Committed changes persist even after crashes.

## Mermaid: ACID
```mermaid
flowchart TD
  A[Transaction] --> B[Atomicity]
  A --> C[Consistency]
  A --> D[Isolation]
  A --> E[Durability]
```

## Interview Questions
- What breaks if atomicity fails?
- How does durability work in practice?
