---
notion_page_id: 3f5db6aa-17a8-81c7-980e-f20723d85de7
---
# 198. Orders contributing to top 20% revenue

## Query
`sql
SELECT * FROM (SELECT order_id, total_amount, SUM(total_amount) OVER (ORDER BY total_amount DESC) AS running, SUM(total_amount) OVER () AS total FROM orders) t WHERE running <= total * 0.2;
`

## What This Does
Orders in top 20% revenue.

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
