---
notion_page_id: 3f5db6aa-17a8-818c-9d95-fc5e9f96d953
---
# MODULE 3 — SQL Logical Model

## Summary
This module builds a strong logical model for SQL so beginners can reason about tables, rows, columns, types, and constraints. It also explains how NULL behavior depends on query writing, data modeling, joins, and normalization.

## Logical vs Physical (Mental Model)
```mermaid
flowchart LR
  A[Logical Model] --> B[Tables, Rows, Columns]
  A --> C[Constraints, Keys]
  D[Physical Model] --> E[Files, Pages]
```

## Why It Matters
- Correct modeling = simpler queries.
- Bad modeling = more NULLs + complex joins.
- Constraints push data quality into the database.

## What You Will Be Able to Explain
- Why SQL is set-based
- How keys define relationships
- Why NULL behaves differently in joins and aggregates
- How normalization reduces anomalies

## Module Map
```mermaid
flowchart TD
  A[Module 3] --> B[Table Structure]
  A --> C[Rows and Columns]
  A --> D[Data Types]
  A --> E[Constraints]
  A --> F[Primary Key]
  A --> G[Foreign Key]
  A --> H[NULL Behavior]
```

## Mini-Lab (Warmup)
1. Create `users` and `orders` tables.
2. Insert 3 users, 2 orders.
3. Run a LEFT JOIN and observe NULLs for users with no orders.

## Interview Questions
1. What is the difference between logical and physical model?
2. Why do constraints belong in the database?
3. How does normalization reduce NULLs?
