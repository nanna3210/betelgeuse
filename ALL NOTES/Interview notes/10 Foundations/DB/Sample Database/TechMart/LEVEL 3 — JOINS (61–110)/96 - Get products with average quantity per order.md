# 96. Get products with average quantity per order

## Query
`sql
SELECT p.product_id, p.product_name, AVG(oi.quantity) AS avg_qty FROM products p JOIN order_items oi ON p.product_id = oi.product_id GROUP BY p.product_id, p.product_name;
`

## What This Does
Average quantity per product.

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
