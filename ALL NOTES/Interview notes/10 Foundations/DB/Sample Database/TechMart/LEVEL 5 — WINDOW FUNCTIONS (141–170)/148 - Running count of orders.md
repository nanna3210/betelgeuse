---
notion_page_id: 3f5db6aa-17a8-813a-b5f3-d51638f97a78
---
# 148. Running count of orders

## Query
`sql
SELECT order_date, COUNT(*) OVER (ORDER BY order_date) AS running_orders FROM orders;
`

## What This Does
Running order count.

## Tables Used
- orders

## Step-by-Step (Logical)
1. Read base rows.
2. Apply window partition and order.
3. Compute window function per row.
4. Return results.

## Mermaid Flow
`mermaid
flowchart LR
  A[Base Rows] --> B[Partition/Order]
  B --> C[Window Function]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
