---
notion_page_id: 3f5db6aa-17a8-8130-94df-f9db1e022ae6
---
# 162. Order count per user (window)

## Query
`sql
SELECT o.*, COUNT(*) OVER (PARTITION BY user_id) AS user_orders FROM orders o;
`

## What This Does
Orders per user as window.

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
