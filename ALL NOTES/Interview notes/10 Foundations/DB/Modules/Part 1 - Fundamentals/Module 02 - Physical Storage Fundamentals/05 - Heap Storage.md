---
notion_page_id: 3f5db6aa-17a8-8133-81e7-cd2ec97f2191
---
# Heap Storage

## Summary
Heap storage places rows wherever free space exists. There is no physical ordering.

## Mental Model - Parking Lot
- Empty spots are filled first.
- No guaranteed order.

## Visual
```mermaid
flowchart LR
  A[Heap File] --> B[Page 1]
  A --> C[Page 2]
  A --> D[Page 3]
  B --> E[Row A]
  C --> F[Row B]
  D --> G[Row C]
```

## Why It Matters
- Inserts are fast.
- Lookups require indexes.
- Deletions create free space and fragmentation.

## Dry Run Example
```sql
INSERT INTO users (user_id, full_name) VALUES (11, 'New User');
```

Steps:
1. Find a page with free space.
2. Insert row into that page.
3. Update page metadata.

## Lab Exercise
1. Insert many rows.
2. Delete half the rows.
3. Insert new rows and observe how free space is reused.

## Interview Questions
- Why do heaps fragment?
- How do indexes locate rows in heaps?
