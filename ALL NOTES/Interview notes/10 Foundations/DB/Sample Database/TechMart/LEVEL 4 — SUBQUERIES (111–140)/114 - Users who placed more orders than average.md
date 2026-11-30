---
notion_page_id: 3f5db6aa-17a8-81cb-a867-cf9ab6eebf91
---
# 114. Users who placed more orders than average

## Query
`sql
SELECT u.user_id, u.full_name FROM users u WHERE (SELECT COUNT(*) FROM orders o WHERE o.user_id = u.user_id) > (SELECT AVG(order_count) FROM (SELECT COUNT(*) AS order_count FROM orders GROUP BY user_id) t);
`

## What This Does
Users with above-average order count.

## Tables Used
- users

## Step-by-Step (Logical)
1. Run the subquery to get comparison values.
2. Use subquery results to filter outer query.
3. Return matching rows.

## Mermaid Flow
`mermaid
flowchart LR
  A[Subquery] --> B[Filter Outer Query]
  B --> C[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
