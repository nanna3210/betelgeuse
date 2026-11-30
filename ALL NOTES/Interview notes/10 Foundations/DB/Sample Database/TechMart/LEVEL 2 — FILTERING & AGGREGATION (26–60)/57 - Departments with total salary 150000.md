---
notion_page_id: 3f5db6aa-17a8-8123-b758-f40eb53cdd57
---
# 57. Departments with total salary > 150000

## Query
`sql
SELECT department, SUM(salary) AS total_salary FROM employees GROUP BY department HAVING SUM(salary) > 150000;
`

## What This Does
Filters departments by total salary.

## Tables Used
- employees

## Step-by-Step (Logical)
1. Read rows from the source table(s).
2. Apply filters (WHERE) if present.
3. Group rows if GROUP BY exists.
4. Apply HAVING to filter groups.
5. Return selected columns or aggregates.

## Mermaid Flow
`mermaid
flowchart LR
  A[Source Tables] --> B[Filter]
  B --> C[Group/Aggregate]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
