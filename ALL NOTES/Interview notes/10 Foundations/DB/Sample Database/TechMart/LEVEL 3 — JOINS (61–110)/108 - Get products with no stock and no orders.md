---
notion_page_id: 3f5db6aa-17a8-8116-a1c7-e99283a49932
---
# 108. Get products with no stock and no orders

## Query
`sql
SELECT p.product_id, p.product_name FROM products p LEFT JOIN order_items oi ON p.product_id = oi.product_id WHERE p.stock = 0 AND oi.product_id IS NULL;
`

## What This Does
Out-of-stock products never ordered.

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
