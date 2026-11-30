---
notion_page_id: 3f5db6aa-17a8-8170-98f8-eef5708b0053
---
# 77. Get orders with product count

## Query
`sql
SELECT o.order_id, COUNT(oi.order_item_id) AS item_count FROM orders o LEFT JOIN order_items oi ON o.order_id = oi.order_id GROUP BY o.order_id;
`

## What This Does
Item count per order.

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
