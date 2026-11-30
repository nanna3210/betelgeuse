---
notion_page_id: 3f5db6aa-17a8-816e-a8d3-d4a1606c88c6
---
# 134. Employees who are managers

## Query
`sql
SELECT e.emp_id, e.emp_name FROM employees e WHERE EXISTS (SELECT 1 FROM employees s WHERE s.manager_id = e.emp_id);
`

## What This Does
Employees who manage others.

## Tables Used
- employees

## Step-by-Step (Logical)
1. Run the subquery to get comparison values.
2. Use subquery results to filter outer query.
3. Return matching rows.

## Mermaid Flow
`mermaid
flowchart LR
  A[Subquery] --> B[Filter Outer Query]
  B --> C[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
