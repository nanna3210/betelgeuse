---
notion_page_id: 3f5db6aa-17a8-817a-ba9e-f6dc3cc73c6e
---
# 186. Monthly active users

## Query
`sql
SELECT ym, COUNT(DISTINCT user_id) AS active_users FROM (SELECT DATE_FORMAT(order_date, '%Y-%m') AS ym, user_id FROM orders) t GROUP BY ym;
`

## What This Does
Active users per month.

## Tables Used
- orders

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
