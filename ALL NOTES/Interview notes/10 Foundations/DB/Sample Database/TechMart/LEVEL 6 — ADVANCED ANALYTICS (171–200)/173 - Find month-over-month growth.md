---
notion_page_id: 3f5db6aa-17a8-81af-9f5c-c7fbfdf53c46
---
# 173. Find month-over-month growth

## Query
`sql
SELECT ym, revenue, revenue - LAG(revenue) OVER (ORDER BY ym) AS mom_growth FROM (SELECT DATE_FORMAT(order_date, '%Y-%m') AS ym, SUM(total_amount) AS revenue FROM orders GROUP BY ym) t;
`

## What This Does
MoM growth in revenue.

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
