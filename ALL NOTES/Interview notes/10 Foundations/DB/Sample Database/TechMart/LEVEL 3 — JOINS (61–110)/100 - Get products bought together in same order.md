---
notion_page_id: 3f5db6aa-17a8-8135-bec4-d0e7ec7f35c2
---
# 100. Get products bought together in same order

## Query
`sql
SELECT DISTINCT oi1.product_id AS product_a, oi2.product_id AS product_b FROM order_items oi1 JOIN order_items oi2 ON oi1.order_id = oi2.order_id AND oi1.product_id < oi2.product_id;
`

## What This Does
Pairs of products in same order.

## Tables Used
- order_items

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
