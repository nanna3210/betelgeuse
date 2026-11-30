---
notion_page_id: 3f5db6aa-17a8-8122-91d6-f03c41c5c49e
---
# 151. Rank users by total spend

## Query
`sql
SELECT u.user_id, u.full_name, SUM(o.total_amount) AS spend, RANK() OVER (ORDER BY SUM(o.total_amount) DESC) AS rnk FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name;
`

## What This Does
Rank users by spend.

## Tables Used
- users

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
