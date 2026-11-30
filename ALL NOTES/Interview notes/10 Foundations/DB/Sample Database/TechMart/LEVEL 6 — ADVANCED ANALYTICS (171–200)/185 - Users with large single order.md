---
notion_page_id: 3f5db6aa-17a8-8151-aa57-d29172277311
---
# 185. Users with large single order

## Query
`sql
SELECT u.user_id, u.full_name FROM users u JOIN orders o ON u.user_id = o.user_id WHERE o.total_amount > (SELECT AVG(total_amount) + 2*STDDEV_POP(total_amount) FROM orders);
`

## What This Does
Users with unusually large order.

## Tables Used
- users

## Step-by-Step (Logical)
1. Prepare intermediate aggregates/joins.
2. Apply analytic/window logic if present.
3. Filter and return final results.

## Mermaid Flow
`mermaid
flowchart LR
  A[Base Tables] --> B[Join/Aggregate]
  B --> C[Window/Filter]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
