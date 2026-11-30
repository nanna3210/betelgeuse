---
notion_page_id: 3f5db6aa-17a8-8150-b314-f0e7723029c1
---
# 136. Users whose city has more than 2 users

## Query
`sql
SELECT u.user_id, u.full_name FROM users u WHERE u.city IN (SELECT city FROM users GROUP BY city HAVING COUNT(*) > 2);
`

## What This Does
Users in large cities.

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
