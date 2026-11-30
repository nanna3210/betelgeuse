---
notion_page_id: 3f5db6aa-17a8-8101-ab12-c5be97681c13
---
# 191. Country revenue share

## Query
`sql
SELECT country, SUM(total_amount) AS revenue, SUM(total_amount) / (SELECT SUM(total_amount) FROM orders) AS revenue_share FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY country;
`

## What This Does
Revenue share by country.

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
