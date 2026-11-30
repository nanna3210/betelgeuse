---
notion_page_id: 3f5db6aa-17a8-8181-8044-cac1cde8927d
---
# 182. Top 3 customers by lifetime value

## Query
`sql
SELECT * FROM (SELECT u.user_id, u.full_name, SUM(o.total_amount) AS lifetime_value, ROW_NUMBER() OVER (ORDER BY SUM(o.total_amount) DESC) AS rn FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name) t WHERE rn <= 3;
`

## What This Does
Top customers by lifetime value.

## Tables Used
- users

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
