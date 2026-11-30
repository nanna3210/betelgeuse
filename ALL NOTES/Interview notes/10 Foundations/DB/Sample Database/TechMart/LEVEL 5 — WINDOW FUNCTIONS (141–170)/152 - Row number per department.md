---
notion_page_id: 3f5db6aa-17a8-81f4-ac43-d72b6db11f2d
---
# 152. Row number per department

## Query
`sql
SELECT emp_id, emp_name, department, ROW_NUMBER() OVER (PARTITION BY department ORDER BY salary DESC) AS rn FROM employees;
`

## What This Does
Row number by dept.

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
