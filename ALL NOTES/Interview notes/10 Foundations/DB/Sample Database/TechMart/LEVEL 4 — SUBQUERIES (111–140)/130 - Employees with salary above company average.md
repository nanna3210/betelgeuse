---
notion_page_id: 3f5db6aa-17a8-8185-894a-c445c152152f
---
# 130. Employees with salary above company average

## Query
`sql
SELECT emp_id, emp_name FROM employees WHERE salary > (SELECT AVG(salary) FROM employees);
`

## What This Does
Employees above company average.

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
