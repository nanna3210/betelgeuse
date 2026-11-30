---
notion_page_id: 3f5db6aa-17a8-81d0-a6c5-f8ef9f34dc14
---
# Why It Is Critical

## Summary
Storage layout explains performance behavior across indexing, WAL, MVCC, vacuum, and fragmentation.

## Dependency Map
```mermaid
flowchart TD
  Storage --> Indexes
  Storage --> WAL
  Storage --> MVCC
  Storage --> Vacuum
  Storage --> Performance
```

## Short Explanations
Indexes:
- Point to pages and row offsets.

WAL:
- Logs page changes for recovery.

MVCC:
- Multiple row versions live in pages.

Vacuum:
- Cleans dead rows and free space in pages.

Fragmentation:
- Breaks sequential layout and hurts cache usage.

## Lab Exercise
1. Insert many rows, delete many rows.
2. Observe table size and fragmentation.
3. Run vacuum or optimize to reclaim space.

## Interview Questions
- Why does fragmentation hurt performance?
- How does WAL use pages?
- Why does MVCC increase storage?
