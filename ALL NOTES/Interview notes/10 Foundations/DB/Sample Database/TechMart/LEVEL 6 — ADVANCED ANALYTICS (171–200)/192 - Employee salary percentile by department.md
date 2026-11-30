---
notion_page_id: 3f5db6aa-17a8-8104-ad92-d9ed69a70a81
---
# 192. Employee salary percentile by department

## Query
`sql
SELECT emp_id, emp_name, department, PERCENT_RANK() OVER (PARTITION BY department ORDER BY salary) AS pr FROM employees;
`

## What This Does
Salary percentile per dept.

## Tables Used
- employees

## Step-by-Step (Logical)
1. Prepare intermediate aggregates/joins.
2. Apply analytic/window logic if present.
3. Filter and return final results.

## Mermaid Flow
`mermaid
flowchart LR
  A[Base Tables] --> B[Join/Aggregate]
  B --> C[Window/Filter]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
