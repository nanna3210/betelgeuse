---
notion_page_id: 3f5db6aa-17a8-8152-9296-c3fc5a36d982
---
# 90. Get top 3 products by revenue

## Query
`sql
SELECT p.product_id, p.product_name, SUM(oi.quantity*oi.price) AS revenue FROM products p JOIN order_items oi ON p.product_id = oi.product_id GROUP BY p.product_id, p.product_name ORDER BY revenue DESC LIMIT 3;
`

## What This Does
Top products by revenue.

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
