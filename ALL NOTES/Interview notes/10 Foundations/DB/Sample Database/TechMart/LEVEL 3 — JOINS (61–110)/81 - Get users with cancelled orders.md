---
notion_page_id: 3f5db6aa-17a8-8102-a0e3-f541c125a1c6
---
# 81. Get users with cancelled orders

## Query
`sql
SELECT DISTINCT u.user_id, u.full_name FROM users u JOIN orders o ON u.user_id = o.user_id WHERE o.status = 'Cancelled';
`

## What This Does
Users with cancelled orders.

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
