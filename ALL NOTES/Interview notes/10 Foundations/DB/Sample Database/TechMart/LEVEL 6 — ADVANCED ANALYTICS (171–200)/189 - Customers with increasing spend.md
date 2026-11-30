---
notion_page_id: 3f5db6aa-17a8-8116-b7c2-d680e1c548fc
---
# 189. Customers with increasing spend

## Query
`sql
SELECT user_id FROM (SELECT user_id, order_date, total_amount, total_amount - LAG(total_amount) OVER (PARTITION BY user_id ORDER BY order_date) AS diff FROM orders) t WHERE diff > 0;
`

## What This Does
Users with increasing spend.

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
