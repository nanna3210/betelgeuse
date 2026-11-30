---
notion_page_id: 3f5db6aa-17a8-8128-b615-dce7dfaf4fa1
---
# Constraints

## Summary
Constraints enforce data quality at the database level.

## Core Constraints
- NOT NULL
- UNIQUE
- CHECK
- FOREIGN KEY

## Mermaid: Constraint Gate
```mermaid
flowchart LR
  A[INSERT/UPDATE] --> B[Constraint Check]
  B -->|Pass| C[Write Row]
  B -->|Fail| D[Error]
```

## Example
```sql
CREATE TABLE users (
  user_id INT PRIMARY KEY,
  email VARCHAR(120) UNIQUE NOT NULL
);
```

## Dry Run Example
```sql
INSERT INTO users VALUES (1, NULL);
```
Rejected because `email` is NOT NULL.

## Mini-Lab
1. Add UNIQUE constraint to `email`.
2. Insert duplicate email.
3. Observe error.

## Common Mistake
Relying only on application validation instead of database constraints.

## Interview Questions
1. Why use constraints instead of app-side checks only?
2. What is the difference between UNIQUE and PRIMARY KEY?
