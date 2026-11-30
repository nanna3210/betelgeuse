---
notion_page_id: 3f5db6aa-17a8-816a-b367-c3b268c24afb
---
# 195. Average time between orders per user

## Query
`sql
SELECT user_id, AVG(gap_days) AS avg_gap FROM (SELECT user_id, DATEDIFF(order_date, LAG(order_date) OVER (PARTITION BY user_id ORDER BY order_date)) AS gap_days FROM orders) t GROUP BY user_id;
`

## What This Does
Avg gap between orders.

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
