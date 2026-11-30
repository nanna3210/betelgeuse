---
notion_page_id: 3f5db6aa-17a8-813e-83a3-d6999e72d4f8
---
# 197. Top users by revenue share

## Query
`sql
SELECT * FROM (SELECT u.user_id, u.full_name, SUM(o.total_amount) AS revenue, SUM(o.total_amount) / (SELECT SUM(total_amount) FROM orders) AS share FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name) t ORDER BY share DESC LIMIT 5;
`

## What This Does
Top users by revenue share.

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
