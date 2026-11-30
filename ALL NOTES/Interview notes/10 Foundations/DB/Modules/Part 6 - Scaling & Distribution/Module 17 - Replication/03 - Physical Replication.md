---
notion_page_id: 3f5db6aa-17a8-810b-bcbf-f847b653373f
---
# Physical Replication

## Summary
Physical replication copies raw data pages or WAL records.

## Mermaid
```mermaid
flowchart LR
  A[WAL / Pages] --> B[Replica]
```

## Interview Questions
- Why is physical replication faster?
- Why is it less flexible than logical?
