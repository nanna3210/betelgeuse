---
notion_page_id: 3f5db6aa-17a8-8146-8505-fc8ef2bcbdc8
---
# 153. Percent rank of salaries

## Query
`sql
SELECT emp_id, emp_name, salary, PERCENT_RANK() OVER (ORDER BY salary) AS pr FROM employees;
`

## What This Does
Percent rank of salary.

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
