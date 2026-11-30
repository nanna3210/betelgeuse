---
notion_page_id: 3f5db6aa-17a8-8132-851e-ddec01a95750
---
# Execution Engine

## Summary
The execution engine runs the plan step by step and produces results.

## Key Tasks
- Executes scans, joins, sorts
- Streams rows between operators
- Applies filters and projections

## Mermaid: Execution Engine
```mermaid
flowchart LR
  A[Execution Plan] --> B[Execution Engine]
  B --> C[Result Rows]
```

## Mini-Lab
1. Run a query with ORDER BY.
2. Compare performance with and without index.

## Interview Questions
- What does the execution engine do?
- Why are sorts expensive?
