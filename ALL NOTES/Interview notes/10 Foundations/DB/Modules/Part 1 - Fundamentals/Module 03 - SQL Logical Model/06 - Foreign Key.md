---
notion_page_id: 3f5db6aa-17a8-8130-9981-f7ee6a5a40c1
---
# Foreign Key

## Summary
Foreign keys enforce relationships by referencing a primary key in another table.

## Example
```sql
CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  user_id INT,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);
```

## Mermaid: FK Relationship
```mermaid
erDiagram
  USERS ||--o{ ORDERS : places
  USERS {
    int user_id PK
  }
  ORDERS {
    int order_id PK
    int user_id FK
  }
```

## Dry Run Example
```sql
INSERT INTO orders VALUES (1, 999);
```
This fails if `user_id = 999` does not exist.

## Mini-Lab
1. Insert a valid user.
2. Insert an order for that user (success).
3. Insert an order for a missing user (fail).

## Common Mistake
Turning off foreign keys for performance and losing data integrity.

## Interview Questions
1. What happens on DELETE with foreign keys?
2. What is ON DELETE CASCADE?
