---
notion_page_id: 3f5db6aa-17a8-8151-8661-f4e9e3588f99
---
# 159. Average salary per department with window

## Query
`sql
SELECT emp_id, emp_name, department, salary, AVG(salary) OVER (PARTITION BY department) AS dept_avg FROM employees;
`

## What This Does
Dept avg salary window.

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
