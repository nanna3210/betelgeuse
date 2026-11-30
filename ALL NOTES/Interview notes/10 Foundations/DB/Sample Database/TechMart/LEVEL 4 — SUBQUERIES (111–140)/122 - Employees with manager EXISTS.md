---
notion_page_id: 3f5db6aa-17a8-814d-b579-f66b5194a7ad
---
# 122. Employees with manager (EXISTS)

## Query
`sql
SELECT e.emp_id, e.emp_name FROM employees e WHERE EXISTS (SELECT 1 FROM employees m WHERE m.emp_id = e.manager_id);
`

## What This Does
Employees who have managers.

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
