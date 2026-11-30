---
notion_page_id: 3f5db6aa-17a8-81ca-81e1-cd0c5f8784e7
---
# 176. Find gaps in order dates

## Query
`sql
SELECT order_id, order_date, DATEDIFF(order_date, LAG(order_date) OVER (ORDER BY order_date)) AS gap_days FROM orders;
`

## What This Does
Gaps between orders.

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
