---
notion_page_id: 3f5db6aa-17a8-81b5-b455-e3b88437db0f
---
# 141. Rank employees by salary

## Query
`sql
SELECT emp_id, emp_name, salary, RANK() OVER (ORDER BY salary DESC) AS rnk FROM employees;
`

## What This Does
Ranks employees by salary.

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
