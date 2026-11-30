---
notion_page_id: 3f5db6aa-17a8-816c-9867-db32526641ff
---
# Foreign Key

## Summary
A foreign key is a column that references a primary key in another table, enforcing referential integrity.

## Example
```sql
CREATE TABLE orders (
  order_id INT PRIMARY KEY,
  user_id INT,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);
```

## Mermaid: Relationship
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
