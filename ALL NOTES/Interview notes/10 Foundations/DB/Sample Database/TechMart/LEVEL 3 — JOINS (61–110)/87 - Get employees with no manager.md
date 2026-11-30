---
notion_page_id: 3f5db6aa-17a8-81aa-95a7-e4e89ee10332
---
# 87. Get employees with no manager

## Query
`sql
SELECT e.emp_id, e.emp_name FROM employees e WHERE e.manager_id IS NULL;
`

## What This Does
Employees without managers.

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
