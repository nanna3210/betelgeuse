---
notion_page_id: 3f5db6aa-17a8-810e-8b2c-d1b852758f6f
---
# 183. Orders contributing to 80% revenue

## Query
`sql
SELECT * FROM (SELECT order_id, total_amount, SUM(total_amount) OVER (ORDER BY total_amount DESC) AS running, SUM(total_amount) OVER () AS total FROM orders) t WHERE running <= total * 0.8;
`

## What This Does
Orders making up 80% revenue.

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
