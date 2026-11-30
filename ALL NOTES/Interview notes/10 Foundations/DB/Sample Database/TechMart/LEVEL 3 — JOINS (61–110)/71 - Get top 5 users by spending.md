---
notion_page_id: 3f5db6aa-17a8-81ac-bed7-c5049d445b93
---
# 71. Get top 5 users by spending

## Query
`sql
SELECT u.user_id, u.full_name, SUM(o.total_amount) AS spend FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name ORDER BY spend DESC LIMIT 5;
`

## What This Does
Top spenders.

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
