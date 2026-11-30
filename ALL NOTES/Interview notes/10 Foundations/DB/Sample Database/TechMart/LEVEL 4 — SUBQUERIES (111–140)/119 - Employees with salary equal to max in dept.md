---
notion_page_id: 3f5db6aa-17a8-81cf-b892-d576129ea4cc
---
# 119. Employees with salary equal to max in dept

## Query
`sql
SELECT e.emp_id, e.emp_name FROM employees e WHERE e.salary = (SELECT MAX(salary) FROM employees WHERE department = e.department);
`

## What This Does
Top earners per dept.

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
