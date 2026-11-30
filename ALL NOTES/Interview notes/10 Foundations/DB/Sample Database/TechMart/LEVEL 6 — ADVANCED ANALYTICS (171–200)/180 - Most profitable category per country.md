---
notion_page_id: 3f5db6aa-17a8-8185-83c1-f02530e38a24
---
# 180. Most profitable category per country

## Query
`sql
SELECT * FROM (SELECT u.country, p.category, SUM(oi.quantity*oi.price) AS revenue, ROW_NUMBER() OVER (PARTITION BY u.country ORDER BY SUM(oi.quantity*oi.price) DESC) AS rn FROM users u JOIN orders o ON u.user_id = o.user_id JOIN order_items oi ON o.order_id = oi.order_id JOIN products p ON oi.product_id = p.product_id GROUP BY u.country, p.category) t WHERE rn = 1;
`

## What This Does
Top category by country.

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
