---
notion_page_id: 3f5db6aa-17a8-8183-9a80-d65455c286ff
---
# 174. Find top product per category

## Query
`sql
SELECT * FROM (SELECT p.category, p.product_id, p.product_name, SUM(oi.quantity*oi.price) AS revenue, ROW_NUMBER() OVER (PARTITION BY p.category ORDER BY SUM(oi.quantity*oi.price) DESC) AS rn FROM products p JOIN order_items oi ON p.product_id = oi.product_id GROUP BY p.category, p.product_id, p.product_name) t WHERE rn = 1;
`

## What This Does
Top product per category by revenue.

## Tables Used
- products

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
