---
notion_page_id: 3f5db6aa-17a8-81fe-8622-de56940b9629
---
# 179. Customer churn detection

## Query
`sql
SELECT u.user_id, u.full_name FROM users u WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.user_id = u.user_id AND o.order_date >= DATE_SUB(CURDATE(), INTERVAL 12 MONTH));
`

## What This Does
Users with no orders in last year.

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
