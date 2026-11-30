---
notion_page_id: 3f5db6aa-17a8-811c-be70-c69f8adab278
---
# 142. Dense rank employees per department

## Query
`sql
SELECT emp_id, emp_name, department, salary, DENSE_RANK() OVER (PARTITION BY department ORDER BY salary DESC) AS drnk FROM employees;
`

## What This Does
Dense rank by department.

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
