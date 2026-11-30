---
notion_page_id: 3f5db6aa-17a8-818b-b084-e500ef6fe8b8
---
# Primary Key

## Summary
A primary key uniquely identifies each row and cannot be NULL.

## Example
```sql
CREATE TABLE users (
  user_id INT PRIMARY KEY,
  full_name VARCHAR(100)
);
```

## Mermaid: Uniqueness
```mermaid
flowchart TD
  A[Row] --> B[Primary Key]
  B --> C[Unique]
  B --> D[Not NULL]
```
