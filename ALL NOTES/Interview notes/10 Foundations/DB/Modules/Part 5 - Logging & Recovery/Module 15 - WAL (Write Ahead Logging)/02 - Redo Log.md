---
notion_page_id: 3f5db6aa-17a8-8154-993e-d8caa9fb9741
---
# Redo Log

## Summary
Redo logs record changes needed to replay committed transactions.

## Mermaid
```mermaid
flowchart LR
  A[Committed Tx] --> B[Redo Log]
  B --> C[Replay After Crash]
```

## Interview Questions
- Why is redo log necessary for durability?
- What happens during redo recovery?
