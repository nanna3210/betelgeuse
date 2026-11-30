---
notion_page_id: 3f5db6aa-17a8-81d3-8b2b-e0ef71da3bd5
---
# 79. Get products with order count

## Query
`sql
SELECT p.product_id, p.product_name, COUNT(oi.order_id) AS order_count FROM products p LEFT JOIN order_items oi ON p.product_id = oi.product_id GROUP BY p.product_id, p.product_name;
`

## What This Does
Orders count per product.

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
