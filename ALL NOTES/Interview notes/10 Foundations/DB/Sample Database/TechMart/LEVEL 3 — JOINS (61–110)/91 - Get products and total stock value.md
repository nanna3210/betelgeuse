---
notion_page_id: 3f5db6aa-17a8-817c-a151-cd22889caffa
---
# 91. Get products and total stock value

## Query
`sql
SELECT p.product_id, p.product_name, (p.price * p.stock) AS stock_value FROM products p;
`

## What This Does
Stock value per product.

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
