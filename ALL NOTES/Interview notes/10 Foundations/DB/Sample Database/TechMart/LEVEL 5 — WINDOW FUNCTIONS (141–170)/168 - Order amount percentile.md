---
notion_page_id: 3f5db6aa-17a8-814a-9a51-e25d3579e689
---
# 168. Order amount percentile

## Query
`sql
SELECT order_id, total_amount, PERCENT_RANK() OVER (ORDER BY total_amount) AS pr FROM orders;
`

## What This Does
Percentile of order amount.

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
