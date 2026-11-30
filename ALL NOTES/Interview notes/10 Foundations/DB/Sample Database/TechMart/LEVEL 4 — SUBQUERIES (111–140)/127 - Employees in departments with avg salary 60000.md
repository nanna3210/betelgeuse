---
notion_page_id: 3f5db6aa-17a8-818c-b494-c31273e447ae
---
# 127. Employees in departments with avg salary > 60000

## Query
`sql
SELECT e.emp_id, e.emp_name FROM employees e WHERE e.department IN (SELECT department FROM employees GROUP BY department HAVING AVG(salary) > 60000);
`

## What This Does
Employees in high-salary depts.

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
