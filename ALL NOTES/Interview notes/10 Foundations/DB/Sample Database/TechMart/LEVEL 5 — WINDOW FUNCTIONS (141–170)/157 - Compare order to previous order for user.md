---
notion_page_id: 3f5db6aa-17a8-8111-87fb-feb58f36af27
---
# 157. Compare order to previous order for user

## Query
`sql
SELECT o.*, o.total_amount - LAG(o.total_amount) OVER (PARTITION BY user_id ORDER BY order_date) AS diff_prev FROM orders o;
`

## What This Does
Difference from previous order.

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
