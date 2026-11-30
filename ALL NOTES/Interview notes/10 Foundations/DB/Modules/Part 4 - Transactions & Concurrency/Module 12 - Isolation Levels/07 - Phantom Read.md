---
notion_page_id: 3f5db6aa-17a8-8162-956f-e4a7287a3077
---
# Phantom Read

## Summary
A transaction re-runs a query and sees new rows added by another transaction.

## Mermaid
```mermaid
sequenceDiagram
  participant T1
  participant T2
  T1->>T2: SELECT rows WHERE city = 'Delhi'
  T2->>T2: INSERT row city='Delhi' + COMMIT
  T1->>T2: SELECT rows again (phantom row)
```
