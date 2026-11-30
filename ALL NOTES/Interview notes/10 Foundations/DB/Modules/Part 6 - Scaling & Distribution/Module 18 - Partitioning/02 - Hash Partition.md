---
notion_page_id: 3f5db6aa-17a8-814a-82b8-ec7e94eaf590
---
# Hash Partition

## Summary
Hash partitioning distributes rows using a hash of the partition key.

## Mermaid
```mermaid
flowchart LR
  A[Row Key] --> B[Hash Function]
  B --> C[Partition N]
```

## Interview Questions
- Why does hash partitioning reduce hotspots?
- Why is range query harder in hash partitioning?
