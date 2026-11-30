---
notion_page_id: 3f5db6aa-17a8-81f8-bb9b-d7d62abfa32c
---
# 98. Get users with no orders using NOT EXISTS

## Query
`sql
SELECT u.user_id, u.full_name FROM users u WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.user_id = u.user_id);
`

## What This Does
Users without orders.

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
