---
notion_page_id: 3f5db6aa-17a8-81c0-b8ac-cbfd240178be
---
# 177. Find inactive users for 6 months

## Query
`sql
SELECT u.user_id, u.full_name FROM users u WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.user_id = u.user_id AND o.order_date >= DATE_SUB(CURDATE(), INTERVAL 6 MONTH));
`

## What This Does
Users with no orders in last 6 months.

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
