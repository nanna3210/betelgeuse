---
notion_page_id: 3f5db6aa-17a8-8164-bd51-fa8557ffe4cc
---
# 33. Lowest salary per department

## Query
`sql
SELECT department, MIN(salary) AS min_salary FROM employees GROUP BY department;
`

## What This Does
Finds lowest salary in each department.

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
