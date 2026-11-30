---
notion_page_id: 3f5db6aa-17a8-81ee-82b7-c2b2d1fa2553
---
# 163. Avg order amount per user (window)

## Query
`sql
SELECT o.*, AVG(total_amount) OVER (PARTITION BY user_id) AS avg_order FROM orders o;
`

## What This Does
Avg order per user window.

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
