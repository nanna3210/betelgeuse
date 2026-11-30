---
notion_page_id: 3f5db6aa-17a8-8185-b18d-db55f797833f
---
# Read Committed

## Summary
Transactions see only committed data. Dirty reads are prevented.

## Allows
- Non-repeatable reads
- Phantom reads

## Mermaid
```mermaid
flowchart LR
  A[T1 commits] --> B[T2 reads committed data]
```

## Interview Questions
- Which anomalies remain in Read Committed?
- Why is it the default in many DBs?
