---
notion_page_id: 3f5db6aa-17a8-8104-912e-db7fa30ddda0
---
# 116. Users with no orders (NOT EXISTS)

## Query
`sql
SELECT u.user_id, u.full_name FROM users u WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.user_id = u.user_id);
`

## What This Does
Users without orders.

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
