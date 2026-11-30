---
notion_page_id: 3f5db6aa-17a8-810d-a80f-c488aed60c78
---
# Pruning

## Summary
Partition pruning skips partitions that cannot match the query predicate.

## Mermaid
```mermaid
flowchart LR
  A[Query predicate] --> B[Select partitions]
  B --> C[Scan only relevant]
```

## Interview Questions
- How does pruning improve performance?
- What happens if the predicate doesn’t match the partition key?
