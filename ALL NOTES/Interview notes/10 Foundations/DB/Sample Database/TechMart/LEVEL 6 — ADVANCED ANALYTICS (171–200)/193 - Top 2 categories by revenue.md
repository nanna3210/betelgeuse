---
notion_page_id: 3f5db6aa-17a8-81f7-9aa6-eca303096ab6
---
# 193. Top 2 categories by revenue

## Query
`sql
SELECT * FROM (SELECT p.category, SUM(oi.quantity*oi.price) AS revenue, ROW_NUMBER() OVER (ORDER BY SUM(oi.quantity*oi.price) DESC) AS rn FROM products p JOIN order_items oi ON p.product_id = oi.product_id GROUP BY p.category) t WHERE rn <= 2;
`

## What This Does
Top categories by revenue.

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
