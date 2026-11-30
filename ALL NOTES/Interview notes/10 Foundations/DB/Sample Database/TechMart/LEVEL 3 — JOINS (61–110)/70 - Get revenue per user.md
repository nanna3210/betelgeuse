---
notion_page_id: 3f5db6aa-17a8-8139-8d92-c1757c02d15a
---
# 70. Get revenue per user

## Query
`sql
SELECT u.user_id, u.full_name, SUM(o.total_amount) AS revenue FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name;
`

## What This Does
Sums revenue per user.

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
