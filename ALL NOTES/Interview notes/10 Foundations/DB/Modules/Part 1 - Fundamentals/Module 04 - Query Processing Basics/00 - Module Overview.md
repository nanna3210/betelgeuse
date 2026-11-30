---
notion_page_id: 3f5db6aa-17a8-81d4-8e9d-e6d6c6654236
---
# MODULE 4 — Query Processing Basics

## Summary
This module explains how SQL queries are processed logically and how each stage maps to real execution plan operators. You will learn the logical order, how the optimizer rewrites queries, how execution plans are formed, and how to diagnose performance issues with EXPLAIN.

## The Logical Pipeline
```mermaid
flowchart LR
  A[Tables] --> B[FROM]
  B --> C[WHERE]
  C --> D[GROUP BY]
  D --> E[HAVING]
  E --> F[SELECT]
  F --> G[ORDER BY]
  G --> H[LIMIT]
```

## The Physical Reality
Logical order is not the same as physical execution. The optimizer may:
- Reorder joins
- Push predicates (WHERE) down
- Use indexes instead of full scans

```mermaid
flowchart TD
  Q[SQL Query] --> O[Optimizer]
  O --> P[Execution Plan]
  P --> S[Scans + Joins + Sorts]
```

## What You Will Be Able to Do
- Predict query results by logical order
- Read EXPLAIN and identify bottlenecks
- Recognize when sorts and hashes spill to disk
- Understand why join order matters

## Mini-Lab
1. Use the sample DB in `10 Foundations/DB/Sample Database/`.
2. Run:
```sql
EXPLAIN SELECT o.order_id, u.full_name
FROM orders o
JOIN users u ON o.user_id = u.user_id
WHERE o.order_status = 'PAID'
ORDER BY o.placed_at DESC
LIMIT 5;
```
3. Identify: scan type, join type, and whether a sort is used.

## Interview Questions
1. Why can the optimizer change join order but still preserve results?
2. When does ORDER BY require a filesort?
3. Why does LIMIT not always reduce work?

