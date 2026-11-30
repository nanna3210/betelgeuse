---
notion_page_id: 3f5db6aa-17a8-8199-9e29-d28422abec72
---
# What is RDBMS?

## Summary
An RDBMS stores data in tables (relations), enforces constraints, and enables relationships between entities.

## Key Properties
- Tables with rows and columns
- Primary and foreign keys
- ACID transactions
- Schema and constraints

## Mermaid: Relational Model
```mermaid
erDiagram
  USERS ||--o{ ORDERS : places
  USERS {
    int user_id PK
    string full_name
  }
  ORDERS {
    int order_id PK
    int user_id FK
  }
```

## Interview Checks
- What makes RDBMS different from NoSQL
- Why normalization matters
