---
notion_page_id: 3f5db6aa-17a8-81e4-b64e-e6cfd44a8ecb
---
# 188. Top product by quantity per month

## Query
`sql
SELECT * FROM (SELECT ym, product_id, total_qty, ROW_NUMBER() OVER (PARTITION BY ym ORDER BY total_qty DESC) AS rn FROM (SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS ym, oi.product_id, SUM(oi.quantity) AS total_qty FROM orders o JOIN order_items oi ON o.order_id = oi.order_id GROUP BY ym, oi.product_id) t2) t WHERE rn = 1;
`

## What This Does
Top product per month.

## Tables Used
- orders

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
