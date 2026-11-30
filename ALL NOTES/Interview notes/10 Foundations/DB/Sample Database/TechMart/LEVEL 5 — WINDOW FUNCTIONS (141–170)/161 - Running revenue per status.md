---
notion_page_id: 3f5db6aa-17a8-8161-8a92-c0e181d04f41
---
# 161. Running revenue per status

## Query
`sql
SELECT order_id, status, SUM(total_amount) OVER (PARTITION BY status ORDER BY order_date) AS running_status_revenue FROM orders;
`

## What This Does
Running total per status.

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
