---
notion_page_id: 3f5db6aa-17a8-819a-9d14-da69406ba871
---
# 95. Get users and latest order date

## Query
`sql
SELECT u.user_id, u.full_name, MAX(o.order_date) AS last_order FROM users u LEFT JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name;
`

## What This Does
Latest order per user.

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
