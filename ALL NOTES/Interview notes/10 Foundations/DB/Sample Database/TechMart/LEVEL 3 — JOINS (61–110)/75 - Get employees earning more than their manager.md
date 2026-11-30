---
notion_page_id: 3f5db6aa-17a8-8117-91df-c631a4681ee8
---
# 75. Get employees earning more than their manager

## Query
`sql
SELECT e.emp_name, e.salary, m.emp_name AS manager, m.salary AS manager_salary FROM employees e JOIN employees m ON e.manager_id = m.emp_id WHERE e.salary > m.salary;
`

## What This Does
Employees paid more than managers.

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
