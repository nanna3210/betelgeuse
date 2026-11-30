---
notion_page_id: 3f5db6aa-17a8-8134-b458-c0631ee0a120
---
# 146. LAG salary by department

## Query
`sql
SELECT emp_id, emp_name, department, salary, LAG(salary) OVER (PARTITION BY department ORDER BY salary DESC) AS prev_salary FROM employees;
`

## What This Does
Previous salary in dept order.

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
