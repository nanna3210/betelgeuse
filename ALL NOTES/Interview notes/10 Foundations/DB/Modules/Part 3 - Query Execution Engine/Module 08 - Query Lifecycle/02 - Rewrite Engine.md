---
notion_page_id: 3f5db6aa-17a8-8192-8234-c369b1d7ec8a
---
# Rewrite Engine

## Summary
Rewrite engine transforms the query into an equivalent but more efficient form.

## Examples of Rewrites
- Flatten subqueries
- Simplify expressions
- Expand views

## Mermaid: Rewrite Stage
```mermaid
flowchart LR
  A[Parse Tree] --> B[Rewrite Engine]
  B --> C[Rewritten Query]
```

## Mini-Lab
1. Use a view in a query.
2. Inspect execution plan to see expanded view.

## Interview Questions
- Why is query rewriting important?
- What does it mean to rewrite a query without changing results?
