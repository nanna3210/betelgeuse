---
notion_page_id: 3f5db6aa-17a8-8170-9d99-de89f5c04cd4
---
# 110. Get products with revenue and category

## Query
`sql
SELECT p.product_id, p.product_name, p.category, SUM(oi.quantity*oi.price) AS revenue FROM products p JOIN order_items oi ON p.product_id = oi.product_id GROUP BY p.product_id, p.product_name, p.category;
`

## What This Does
Revenue per product with category.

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
