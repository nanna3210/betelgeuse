---
notion_page_id: 3f5db6aa-17a8-8191-80ef-ce01de501a48
---
# 140. Users with no orders using LEFT JOIN

## Query
`sql
SELECT u.user_id, u.full_name FROM users u LEFT JOIN orders o ON u.user_id = o.user_id WHERE o.order_id IS NULL;
`

## What This Does
Users without orders (LEFT JOIN).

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
