---
notion_page_id: 3f5db6aa-17a8-8136-a488-c0cb74cf9bb1
---
# Snapshot

## Summary
A snapshot represents the database view a transaction uses. It defines which row versions are visible.

## Mermaid: Snapshot View
```mermaid
flowchart LR
  A[Transaction Start] --> B[Snapshot Created]
  B --> C[Visible Versions]
```

## Interview Questions
- Why does snapshot matter for repeatable reads?
- How does snapshot isolation work?
