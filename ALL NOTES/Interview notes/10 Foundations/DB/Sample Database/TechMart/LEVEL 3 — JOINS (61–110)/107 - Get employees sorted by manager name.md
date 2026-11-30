---
notion_page_id: 3f5db6aa-17a8-81ca-b59b-cce0fd194053
---
# 107. Get employees sorted by manager name

## Query
`sql
SELECT e.emp_name, m.emp_name AS manager FROM employees e LEFT JOIN employees m ON e.manager_id = m.emp_id ORDER BY manager;
`

## What This Does
Employees ordered by manager name.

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
