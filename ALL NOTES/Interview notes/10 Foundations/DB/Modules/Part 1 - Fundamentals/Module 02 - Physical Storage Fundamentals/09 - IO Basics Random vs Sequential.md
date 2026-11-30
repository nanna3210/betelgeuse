---
notion_page_id: 3f5db6aa-17a8-8196-b6b0-c8a5c75ccbb0
---
# I/O Basics (Random vs Sequential)

## Summary
Random I/O jumps between locations. Sequential I/O reads contiguous pages. Sequential is faster.

## Visual
```mermaid
flowchart LR
  A[Sequential] --> B[Page 1]
  B --> C[Page 2]
  C --> D[Page 3]
```

```mermaid
flowchart TD
  A[Random] --> B[Page 10]
  A --> C[Page 200]
  A --> D[Page 35]
  A --> E[Page 900]
```

## Why It Matters
- Full table scans are mostly sequential.
- Index lookups can be random.

## Dry Run Example
Query:
```sql
SELECT * FROM users ORDER BY created_at;
```
If table is clustered on created_at, reads are sequential.
If not, random reads increase latency.

## Interview Questions
- Why do indexes cause random I/O?
- When is sequential scan faster than index scan?
