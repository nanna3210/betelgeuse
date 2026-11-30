---
notion_page_id: 3f5db6aa-17a8-8104-b17b-c50f16d4ba42
---
# 132. Users with orders above avg order amount

## Query
`sql
SELECT DISTINCT u.user_id, u.full_name FROM users u JOIN orders o ON u.user_id = o.user_id WHERE o.total_amount > (SELECT AVG(total_amount) FROM orders);
`

## What This Does
Users who placed above-average orders.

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
