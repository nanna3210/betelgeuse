---
notion_page_id: 3f5db6aa-17a8-815e-a484-d07e698c085b
---
# 160. Top 2 salaries per department

## Query
`sql
SELECT * FROM (SELECT emp_id, emp_name, department, salary, DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS drnk FROM employees) t WHERE drnk <= 2;
`

## What This Does
Top 2 per department.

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
