---
notion_page_id: 3f5db6aa-17a8-815d-ad3d-edbcb18a56a7
---
# 97. Get employees and department average salary

## Query
`sql
SELECT e.emp_name, e.department, e.salary, d.avg_salary FROM employees e JOIN (SELECT department, AVG(salary) AS avg_salary FROM employees GROUP BY department) d ON e.department = d.department;
`

## What This Does
Employee with dept avg salary.

## Tables Used
- employees

## Step-by-Step (Logical)
1. Read rows from the source table(s).
2. Join rows using the join keys.
3. Apply filters if present.
4. Return selected columns or aggregates.

## Mermaid Flow
`mermaid
flowchart LR
  A[Source Tables] --> B[Join]
  B --> C[Filter/Project]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
