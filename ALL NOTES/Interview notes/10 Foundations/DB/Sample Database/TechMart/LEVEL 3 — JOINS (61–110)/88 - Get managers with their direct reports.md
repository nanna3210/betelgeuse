---
notion_page_id: 3f5db6aa-17a8-81ed-9f55-cf6e9f9699f5
---
# 88. Get managers with their direct reports

## Query
`sql
SELECT m.emp_name AS manager, COUNT(e.emp_id) AS reports FROM employees m LEFT JOIN employees e ON m.emp_id = e.manager_id GROUP BY m.emp_name;
`

## What This Does
Managers and report counts.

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
