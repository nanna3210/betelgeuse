---
notion_page_id: 3f5db6aa-17a8-8118-b383-f74ed603a052
---
# 102. Get employees with manager department

## Query
`sql
SELECT e.emp_name, e.department, m.department AS manager_department FROM employees e LEFT JOIN employees m ON e.manager_id = m.emp_id;
`

## What This Does
Employee with manager department.

## Tables Used
- employees

## Step-by-Step (Logical)
1. Read rows from the source table(s).
2. Join rows using the join keys.
3. Apply filters if present.
4. Return selected columns or aggregates.

## Mermaid Flow
`mermaid
flowchart LR
  A[Source Tables] --> B[Join]
  B --> C[Filter/Project]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
