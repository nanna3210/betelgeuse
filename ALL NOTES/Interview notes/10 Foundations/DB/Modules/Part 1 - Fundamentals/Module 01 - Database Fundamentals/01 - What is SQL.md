---
notion_page_id: 3f5db6aa-17a8-8149-9698-c689d4478d27
---
# What is SQL?

## Summary
SQL (Structured Query Language) is the standard language for defining, manipulating, and querying relational databases.

## Core Ideas
- Declarative: you describe *what* you want, not *how* to compute it.
- Portable: works across many RDBMS with small dialect differences.
- Set-oriented: operates on sets of rows.

## Mermaid: SQL Request Flow
```mermaid
flowchart LR
  A[SQL Query] --> B[Parser]
  B --> C[Optimizer]
  C --> D[Execution Plan]
  D --> E[Storage Engine]
  E --> F[Result Set]
```

## Example
```sql
SELECT full_name, email FROM users WHERE city = 'Bengaluru';
```

## Interview Checks
- Explain declarative vs procedural
- Why SQL is set-based
