---
notion_page_id: 3f5db6aa-17a8-81c9-bef3-c096a7cf6cf4
---
# 145. Get 2nd highest salary per department

## Query
`sql
SELECT * FROM (SELECT emp_id, emp_name, department, salary, DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS drnk FROM employees) t WHERE drnk = 2;
`

## What This Does
Second highest salary per department.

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
