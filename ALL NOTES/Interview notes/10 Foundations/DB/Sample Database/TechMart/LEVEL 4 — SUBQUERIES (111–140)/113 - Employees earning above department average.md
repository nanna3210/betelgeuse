---
notion_page_id: 3f5db6aa-17a8-81f9-94a3-ec99840fe140
---
# 113. Employees earning above department average

## Query
`sql
SELECT e.emp_id, e.emp_name, e.department, e.salary FROM employees e WHERE e.salary > (SELECT AVG(salary) FROM employees WHERE department = e.department);
`

## What This Does
Employees paid above dept average.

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
