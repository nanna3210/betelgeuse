---
notion_page_id: 3f5db6aa-17a8-81c3-9afd-de883ecfb885
---
# 85. Get users and their total spend including zero

## Query
`sql
SELECT u.user_id, u.full_name, COALESCE(SUM(o.total_amount),0) AS spend FROM users u LEFT JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name;
`

## What This Does
All users with spend

## Tables Used
- including zero.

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
