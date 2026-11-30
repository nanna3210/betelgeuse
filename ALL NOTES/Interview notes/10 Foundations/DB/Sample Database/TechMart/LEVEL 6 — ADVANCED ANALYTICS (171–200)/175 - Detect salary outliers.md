---
notion_page_id: 3f5db6aa-17a8-8183-bebf-f096ea3fe9ba
---
# 175. Detect salary outliers

## Query
`sql
SELECT emp_id, emp_name, salary FROM employees WHERE salary > (SELECT AVG(salary) + 2*STDDEV_POP(salary) FROM employees);
`

## What This Does
High salary outliers.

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
