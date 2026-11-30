---
notion_page_id: 3f5db6aa-17a8-813c-a86c-d366f8e1cfd2
---
# 154. NTILE distribution of salaries

## Query
`sql
SELECT emp_id, emp_name, salary, NTILE(4) OVER (ORDER BY salary DESC) AS quartile FROM employees;
`

## What This Does
Quartiles of salary.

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
