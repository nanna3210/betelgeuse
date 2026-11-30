---
notion_page_id: 3f5db6aa-17a8-81d4-a552-da83da8b61f9
---
# 120. Users from countries with avg order > 200

## Query
`sql
SELECT DISTINCT u.user_id, u.full_name FROM users u JOIN orders o ON u.user_id = o.user_id WHERE u.country IN (SELECT u2.country FROM users u2 JOIN orders o2 ON u2.user_id = o2.user_id GROUP BY u2.country HAVING AVG(o2.total_amount) > 200);
`

## What This Does
Users from high avg order countries.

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
