---
notion_page_id: 3f5db6aa-17a8-81c1-9f95-d618a154b018
---
# 105. Get orders with total items and status

## Query
`sql
SELECT o.order_id, o.status, SUM(oi.quantity) AS total_items FROM orders o JOIN order_items oi ON o.order_id = oi.order_id GROUP BY o.order_id, o.status;
`

## What This Does
Order totals by status.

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
