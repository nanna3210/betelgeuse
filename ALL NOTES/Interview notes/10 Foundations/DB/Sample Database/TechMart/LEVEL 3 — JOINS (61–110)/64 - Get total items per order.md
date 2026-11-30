---
notion_page_id: 3f5db6aa-17a8-81d7-86c2-c91553f214a6
---
# 64. Get total items per order

## Query
`sql
SELECT o.order_id, SUM(oi.quantity) AS total_items FROM orders o JOIN order_items oi ON o.order_id = oi.order_id GROUP BY o.order_id;
`

## What This Does
Counts items per order.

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
