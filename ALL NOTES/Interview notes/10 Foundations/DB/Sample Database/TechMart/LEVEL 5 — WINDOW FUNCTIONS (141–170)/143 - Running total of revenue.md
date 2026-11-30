---
notion_page_id: 3f5db6aa-17a8-81c7-b220-f10fa6dc54e2
---
# 143. Running total of revenue

## Query
`sql
SELECT order_date, SUM(total_amount) OVER (ORDER BY order_date) AS running_revenue FROM orders;
`

## What This Does
Running total of revenue by date.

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
