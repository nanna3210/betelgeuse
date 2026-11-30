---
notion_page_id: 3f5db6aa-17a8-818b-abc9-e32abd1c4f98
---
# 123. Users with at least one cancelled order

## Query
`sql
SELECT u.user_id, u.full_name FROM users u WHERE EXISTS (SELECT 1 FROM orders o WHERE o.user_id = u.user_id AND o.status = 'Cancelled');
`

## What This Does
Users with cancelled orders.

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
