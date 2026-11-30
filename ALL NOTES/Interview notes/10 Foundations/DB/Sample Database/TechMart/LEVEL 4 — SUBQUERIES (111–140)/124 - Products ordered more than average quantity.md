---
notion_page_id: 3f5db6aa-17a8-8190-87df-fa1248014a49
---
# 124. Products ordered more than average quantity

## Query
`sql
SELECT p.product_id, p.product_name FROM products p WHERE (SELECT SUM(oi.quantity) FROM order_items oi WHERE oi.product_id = p.product_id) > (SELECT AVG(total_qty) FROM (SELECT SUM(quantity) AS total_qty FROM order_items GROUP BY product_id) t);
`

## What This Does
Products above avg quantity.

## Tables Used
- products

## Step-by-Step (Logical)
1. Run the subquery to get comparison values.
2. Use subquery results to filter outer query.
3. Return matching rows.

## Mermaid Flow
`mermaid
flowchart LR
  A[Subquery] --> B[Filter Outer Query]
  B --> C[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
