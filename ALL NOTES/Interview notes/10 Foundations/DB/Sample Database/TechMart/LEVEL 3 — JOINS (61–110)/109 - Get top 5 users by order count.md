---
notion_page_id: 3f5db6aa-17a8-819f-b186-ffbc7596015b
---
# 109. Get top 5 users by order count

## Query
`sql
SELECT u.user_id, u.full_name, COUNT(o.order_id) AS order_count FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name ORDER BY order_count DESC LIMIT 5;
`

## What This Does
Top users by orders.

## Tables Used
- users

## Step-by-Step (Logical)
1. Read rows from the source table(s).
2. Join rows using the join keys.
3. Apply filters if present.
4. Return selected columns or aggregates.

## Mermaid Flow
`mermaid
flowchart LR
  A[Source Tables] --> B[Join]
  B --> C[Filter/Project]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
