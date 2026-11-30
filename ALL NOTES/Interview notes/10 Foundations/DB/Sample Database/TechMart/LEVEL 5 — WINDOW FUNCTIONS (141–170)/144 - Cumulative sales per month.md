---
notion_page_id: 3f5db6aa-17a8-81fa-80e3-f08f51e26de1
---
# 144. Cumulative sales per month

## Query
`sql
SELECT DATE_FORMAT(order_date, '%Y-%m') AS ym, SUM(total_amount) OVER (ORDER BY DATE_FORMAT(order_date, '%Y-%m')) AS cum_sales FROM orders;
`

## What This Does
Cumulative sales by month.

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
