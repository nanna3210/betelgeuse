---
notion_page_id: 3f5db6aa-17a8-81f7-82e4-e839ec91fa1a
---
# 82. Get users with pending orders

## Query
`sql
SELECT DISTINCT u.user_id, u.full_name FROM users u JOIN orders o ON u.user_id = o.user_id WHERE o.status = 'Pending';
`

## What This Does
Users with pending orders.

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
