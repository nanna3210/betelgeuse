---
notion_page_id: 3f5db6aa-17a8-81eb-af80-c58d8a58df62
---
# 200. Products with zero sales in last 6 months

## Query
`sql
SELECT p.product_id, p.product_name FROM products p WHERE NOT EXISTS (SELECT 1 FROM order_items oi JOIN orders o ON oi.order_id = o.order_id WHERE oi.product_id = p.product_id AND o.order_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH));
`

## What This Does
Products with no recent sales.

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
