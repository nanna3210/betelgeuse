---
notion_page_id: 3f5db6aa-17a8-8174-9dab-ef89b49953d9
---
# 139. Employees with salary below department avg

## Query
`sql
SELECT e.emp_id, e.emp_name FROM employees e WHERE e.salary < (SELECT AVG(salary) FROM employees WHERE department = e.department);
`

## What This Does
Employees below dept avg.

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
