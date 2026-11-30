---
notion_page_id: 3f5db6aa-17a8-810b-9666-fcc839a3aeac
---
# Intent Locks

## Summary
Intent locks signal planned row-level locks so the database can coordinate table-level locks.

## Mermaid
```mermaid
flowchart LR
  A[Intent Lock] --> B[Plan Row Locks]
  B --> C[Compatible with others]
```

## Interview Questions
- Why are intent locks needed?
- How do intent locks prevent conflicts?
