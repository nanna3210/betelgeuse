---
notion_page_id: 3f5db6aa-17a8-8177-b505-d1247cafb091
---
# 103. Get products with order count and total qty

## Query
`sql
SELECT p.product_id, p.product_name, COUNT(oi.order_id) AS order_count, SUM(oi.quantity) AS total_qty FROM products p LEFT JOIN order_items oi ON p.product_id = oi.product_id GROUP BY p.product_id, p.product_name;
`

## What This Does
Order count and qty per product.

## Tables Used
- products

## Step-by-Step (Logical)
1. Read rows from the source table(s).
2. Join rows using the join keys.
3. Apply filters if present.
4. Return selected columns or aggregates.

## Mermaid Flow
`mermaid
flowchart LR
  A[Source Tables] --> B[Join]
  B --> C[Filter/Project]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
