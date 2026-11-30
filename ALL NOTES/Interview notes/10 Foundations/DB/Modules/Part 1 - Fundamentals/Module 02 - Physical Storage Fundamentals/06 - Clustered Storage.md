---
notion_page_id: 3f5db6aa-17a8-81c7-8a47-f5acd6cc5147
---
# Clustered Storage

## Summary
Clustered storage keeps rows physically ordered by a key, usually the primary key.

## Visual
```mermaid
flowchart LR
  A[Clustered by PK] --> B[Page: 1..100]
  A --> C[Page: 101..200]
  A --> D[Page: 201..300]
```

## Why It Matters
- Range queries on the clustered key are fast.
- Inserts can cause page splits when a page is full.

## Dry Run Example
```sql
SELECT * FROM orders WHERE order_id BETWEEN 100 AND 200;
```

Steps:
1. Find first page for order_id 100.
2. Read sequential pages until order_id 200.

```mermaid
flowchart LR
  A[Find Start Page] --> B[Read Page 1]
  B --> C[Read Page 2]
  C --> D[Stop at End Key]
```

## Lab Exercise
1. Insert rows with random primary keys.
2. Observe page splits in the storage engine status.

## Interview Questions
- Why are clustered indexes good for range queries?
- What is a page split?
