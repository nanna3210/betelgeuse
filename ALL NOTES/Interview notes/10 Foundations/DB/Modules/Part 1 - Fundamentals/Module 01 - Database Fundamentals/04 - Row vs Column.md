# Row vs Column

## Summary
A row represents a single record. A column represents a single attribute across all records.

## Visual
| user_id | full_name | city |
| --- | --- | --- |
| 1 | Asha Nair | Chennai |
| 2 | Rohan Iyer | Bengaluru |

- Row example: `1 | Asha Nair | Chennai`
- Column example: `city`

## Mermaid: Row vs Column
```mermaid
flowchart LR
  A[Table] --> B[Row = one record]
  A --> C[Column = one attribute]
```
