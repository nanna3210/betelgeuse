---
notion_page_id: 3f5db6aa-17a8-8144-9a1b-c05fa2b1bcc8
---
# 149. Moving average of order amount (3 rows)

## Query
`sql
SELECT order_id, total_amount, AVG(total_amount) OVER (ORDER BY order_date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS mov_avg FROM orders;
`

## What This Does
3-row moving average.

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
