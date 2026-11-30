---
notion_page_id: 3f5db6aa-17a8-815d-a47a-defc1658ab9b
---
# 190. Orders with unusually low amount

## Query
`sql
SELECT order_id, total_amount FROM orders WHERE total_amount < (SELECT AVG(total_amount) - 2*STDDEV_POP(total_amount) FROM orders);
`

## What This Does
Unusually low orders.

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
