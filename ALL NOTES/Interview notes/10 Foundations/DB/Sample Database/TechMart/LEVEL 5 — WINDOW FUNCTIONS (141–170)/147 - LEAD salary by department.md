---
notion_page_id: 3f5db6aa-17a8-81c5-b3f1-ca82a6df0cf7
---
# 147. LEAD salary by department

## Query
`sql
SELECT emp_id, emp_name, department, salary, LEAD(salary) OVER (PARTITION BY department ORDER BY salary DESC) AS next_salary FROM employees;
`

## What This Does
Next salary in dept order.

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
