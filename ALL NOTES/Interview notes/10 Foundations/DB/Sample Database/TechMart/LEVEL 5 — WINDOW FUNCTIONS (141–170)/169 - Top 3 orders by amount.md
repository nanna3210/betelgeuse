---
notion_page_id: 3f5db6aa-17a8-8120-99d7-f309e75c91a4
---
# 169. Top 3 orders by amount

## Query
`sql
SELECT * FROM (SELECT order_id, total_amount, ROW_NUMBER() OVER (ORDER BY total_amount DESC) AS rn FROM orders) t WHERE rn <= 3;
`

## What This Does
Top 3 orders by amount.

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
