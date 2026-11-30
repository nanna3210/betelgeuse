---
notion_page_id: 3f5db6aa-17a8-8162-9df4-d79f184d9d0c
---
# 156. Last order per user

## Query
`sql
SELECT * FROM (SELECT o.*, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY order_date DESC) AS rn FROM orders o) t WHERE rn = 1;
`

## What This Does
Last order for each user.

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
