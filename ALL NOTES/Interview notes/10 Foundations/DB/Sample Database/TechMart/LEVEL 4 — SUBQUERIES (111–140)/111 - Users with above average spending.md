---
notion_page_id: 3f5db6aa-17a8-8169-8aa8-e641c4da08cd
---
# 111. Users with above average spending

## Query
`sql
SELECT u.user_id, u.full_name FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name HAVING SUM(o.total_amount) > (SELECT AVG(total_amount) FROM orders);
`

## What This Does
Users whose total spend exceeds average order amount.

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
