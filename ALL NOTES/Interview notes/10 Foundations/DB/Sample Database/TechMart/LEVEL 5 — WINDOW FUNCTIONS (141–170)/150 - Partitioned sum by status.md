---
notion_page_id: 3f5db6aa-17a8-8125-beee-e8e8bcbd3530
---
# 150. Partitioned sum by status

## Query
`sql
SELECT order_id, status, SUM(total_amount) OVER (PARTITION BY status) AS status_total FROM orders;
`

## What This Does
Sum per status using window.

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
