---
notion_page_id: 3f5db6aa-17a8-81b0-a44a-ec7677613691
---
# Non-Repeatable Read

## Summary
A transaction reads the same row twice and gets different values because another transaction committed changes in between.

## Mermaid
```mermaid
sequenceDiagram
  participant T1
  participant T2
  T1->>T2: READ row
  T2->>T2: UPDATE + COMMIT
  T1->>T2: READ row again (different)
```
