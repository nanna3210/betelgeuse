---
notion_page_id: 3f5db6aa-17a8-81ca-8be4-defb277a7147
---
# 129. Users whose total spend is above 500

## Query
`sql
SELECT u.user_id, u.full_name FROM users u WHERE (SELECT SUM(o.total_amount) FROM orders o WHERE o.user_id = u.user_id) > 500;
`

## What This Does
Users with spend > 500.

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
