---
notion_page_id: 3f5db6aa-17a8-81ed-b3df-e83a9620f341
---
# Primary Key

## Summary
A primary key uniquely identifies each row and cannot be NULL.

## Example
```sql
CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  user_id INT
);
```

## Mermaid: PK Rules
```mermaid
flowchart TD
  A[Primary Key] --> B[Unique]
  A --> C[Not NULL]
```

## Dry Run Example
```sql
INSERT INTO orders VALUES (1, 2);
INSERT INTO orders VALUES (1, 3);
```
Second insert fails because `order_id` must be unique.

## Mini-Lab
1. Create a table with a primary key.
2. Insert duplicate key.
3. Observe error.

## Common Mistake
Using a non-unique natural key that changes over time.

## Interview Questions
1. Can a table have multiple primary keys?
2. When do you choose surrogate keys vs natural keys?
