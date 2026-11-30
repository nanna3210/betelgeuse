---
notion_page_id: 3f5db6aa-17a8-8114-8341-f276427870a9
---
# How This Enables Optimizer, Plans, and Join Algorithms

## Summary
Logical processing rules allow the optimizer to reorder work without changing results.

## Optimizer Decisions
- Join order
- Join algorithm
- Index selection

## Join Algorithms
- Nested loop: good for small sets
- Hash join: good for large sets
- Merge join: good when inputs are sorted

## EXPLAIN Reading
- Scan type: ALL (full scan), range, ref
- Extra: Using temporary, Using filesort

## Mini-Lab
1. Run EXPLAIN on join query.
2. Add index to influence join order.
3. Observe plan change.

## Interview Questions
- When does optimizer choose hash join?
- How do join orders affect performance?

## Mermaid: Optimizer Flow
```mermaid
flowchart TD
  A[SQL Query] --> B[Logical Order]
  B --> C[Optimizer]
  C --> D[Execution Plan]
  D --> E[Join Algorithm]
```


