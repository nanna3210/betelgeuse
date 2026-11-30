---
notion_page_id: 3f5db6aa-17a8-81de-bfbe-fcfb57fa18b9
---
# 78. Get users and total items bought

## Query
`sql
SELECT u.user_id, u.full_name, SUM(oi.quantity) AS total_items FROM users u JOIN orders o ON u.user_id = o.user_id JOIN order_items oi ON o.order_id = oi.order_id GROUP BY u.user_id, u.full_name;
`

## What This Does
Total items per user.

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
