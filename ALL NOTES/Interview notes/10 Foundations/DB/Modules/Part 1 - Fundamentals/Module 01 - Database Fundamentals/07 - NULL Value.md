---
notion_page_id: 3f5db6aa-17a8-815f-8698-fef22ec877ef
---
# NULL Value

## Summary
NULL means “unknown / not applicable”. It is not equal to 0 or empty string.

## Example
```sql
SELECT * FROM users WHERE city IS NULL;
```

## Mermaid: NULL Handling
```mermaid
flowchart LR
  A[Column Value] --> B[Actual Value]
  A --> C[NULL Unknown]
```
