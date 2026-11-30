---
notion_page_id: 3f5db6aa-17a8-81a3-817b-ef2a941dc549
---
# 165. Lead order date per user

## Query
`sql
SELECT o.*, LEAD(order_date) OVER (PARTITION BY user_id ORDER BY order_date) AS next_order_date FROM orders o;
`

## What This Does
Next order date per user.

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
