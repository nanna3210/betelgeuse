---
notion_page_id: 3f5db6aa-17a8-81bc-b82e-f709f5931c86
---
# Log First, Data Later

## Summary
WAL writes changes to the log before applying them to data pages. This guarantees recovery after a crash.

## Mermaid
```mermaid
flowchart LR
  A[Change] --> B[Write to WAL]
  B --> C[Apply to Data Page]
```

## Interview Questions
- Why must log be written first?
- What happens if data page is written before log?
