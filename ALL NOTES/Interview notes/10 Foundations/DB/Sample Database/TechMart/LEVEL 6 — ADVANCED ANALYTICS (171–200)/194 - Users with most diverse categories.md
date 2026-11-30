---
notion_page_id: 3f5db6aa-17a8-812a-98a5-e76172e1871c
---
# 194. Users with most diverse categories

## Query
`sql
SELECT u.user_id, u.full_name, COUNT(DISTINCT p.category) AS category_count FROM users u JOIN orders o ON u.user_id = o.user_id JOIN order_items oi ON o.order_id = oi.order_id JOIN products p ON oi.product_id = p.product_id GROUP BY u.user_id, u.full_name ORDER BY category_count DESC;
`

## What This Does
Users with diverse categories.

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
