---
notion_page_id: 3f5db6aa-17a8-81cc-b502-ceb5c3a08428
---
# 167. Dept salary gap from max

## Query
`sql
SELECT emp_id, emp_name, department, salary, MAX(salary) OVER (PARTITION BY department) - salary AS gap_to_max FROM employees;
`

## What This Does
Gap from dept max.

## Tables Used
- employees

## Step-by-Step (Logical)
1. Read base rows.
2. Apply window partition and order.
3. Compute window function per row.
4. Return results.

## Mermaid Flow
`mermaid
flowchart LR
  A[Base Rows] --> B[Partition/Order]
  B --> C[Window Function]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
