---
notion_page_id: 3f5db6aa-17a8-812d-b10b-d62f5a2974da
---
# Hash Aggregation

## Summary
Hash aggregation builds a hash table of groups in memory and aggregates as rows stream in.

## Mermaid: Hash Aggregation
```mermaid
flowchart LR
  A[Rows] --> B[Hash by Group Key]
  B --> C[Update Aggregate]
  C --> D[Result]
```

## When It Is Used
- Unsorted input
- Enough memory to hold hash table

## Interview Questions
- Why is hash aggregation fast?
- What happens when hash table grows too large?
