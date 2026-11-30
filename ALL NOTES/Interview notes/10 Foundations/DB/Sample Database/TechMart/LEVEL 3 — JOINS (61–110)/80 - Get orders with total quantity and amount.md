---
notion_page_id: 3f5db6aa-17a8-811b-921d-d03f43b3922a
---
# 80. Get orders with total quantity and amount

## Query
`sql
SELECT o.order_id, SUM(oi.quantity) AS qty, SUM(oi.quantity*oi.price) AS amount FROM orders o JOIN order_items oi ON o.order_id = oi.order_id GROUP BY o.order_id;
`

## What This Does
Totals per order.

## Tables Used
- orders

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
