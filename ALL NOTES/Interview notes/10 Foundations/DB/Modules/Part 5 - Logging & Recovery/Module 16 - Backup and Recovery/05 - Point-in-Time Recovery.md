---
notion_page_id: 3f5db6aa-17a8-812c-9481-df003dcc9929
---
# Point-in-Time Recovery (PITR)

## Summary
PITR restores the database to a specific moment using backups + WAL logs.

## Mermaid
```mermaid
flowchart LR
  A[Full Backup] --> B[Apply WAL Logs]
  B --> C[Restore to Time T]
```

## Interview Questions
- How does WAL enable PITR?
- Why is PITR important for production systems?
