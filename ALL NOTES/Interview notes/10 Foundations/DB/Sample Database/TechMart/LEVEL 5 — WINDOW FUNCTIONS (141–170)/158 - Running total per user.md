---
notion_page_id: 3f5db6aa-17a8-8106-82f5-ca66ea462bb8
---
# 158. Running total per user

## Query
`sql
SELECT o.*, SUM(total_amount) OVER (PARTITION BY user_id ORDER BY order_date) AS running_total FROM orders o;
`

## What This Does
Running total by user.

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
