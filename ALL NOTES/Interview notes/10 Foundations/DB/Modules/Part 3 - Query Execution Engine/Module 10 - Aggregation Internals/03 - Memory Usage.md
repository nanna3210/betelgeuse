---
notion_page_id: 3f5db6aa-17a8-8192-9b4b-e99f7b107b80
---
# Memory Usage

## Summary
Aggregation memory depends on number of groups and row size. Hash aggregation uses more memory than sort aggregation.

## Mermaid: Memory Growth
```mermaid
flowchart LR
  A[More Groups] --> B[More Hash Entries]
  B --> C[Higher Memory Usage]
```

## Key Points
- High cardinality group keys increase memory
- Memory limits can force spill to disk

## Interview Questions
- Why does high cardinality increase memory usage?
- How do databases control aggregation memory?
