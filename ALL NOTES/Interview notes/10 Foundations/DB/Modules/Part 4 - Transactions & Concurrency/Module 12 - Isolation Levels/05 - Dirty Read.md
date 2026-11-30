---
notion_page_id: 3f5db6aa-17a8-81c7-ac7a-e8810cc9d0e9
---
# Dirty Read

## Summary
A transaction reads data written by another transaction that has not committed.

## Example
- T1 updates row but does not commit.
- T2 reads that updated row.
- T1 rolls back → T2 read invalid data.

## Mermaid
```mermaid
sequenceDiagram
  participant T1
  participant T2
  T1->>T1: UPDATE
  T2->>T1: READ (dirty)
  T1->>T1: ROLLBACK
```
