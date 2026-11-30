---
notion_page_id: 3f5db6aa-17a8-81ad-9d43-d9a5e15b7305
---
# 32. Highest salary per department

## Query
`sql
SELECT department, MAX(salary) AS max_salary FROM employees GROUP BY department;
`

## What This Does
Finds highest salary in each department.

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
