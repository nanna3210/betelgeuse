---
notion_page_id: 3f5db6aa-17a8-81e6-b510-f05477f2a76d
---
# 166. Monthly revenue rank

## Query
`sql
SELECT ym, revenue, RANK() OVER (ORDER BY revenue DESC) AS rnk FROM (SELECT DATE_FORMAT(order_date, '%Y-%m') AS ym, SUM(total_amount) AS revenue FROM orders GROUP BY ym) t;
`

## What This Does
Rank months by revenue.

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
