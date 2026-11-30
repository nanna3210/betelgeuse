---
notion_page_id: 3f5db6aa-17a8-8145-bee7-d1ce653e36d4
---
# 184. Products with declining sales

## Query
`sql
SELECT product_id, total_qty, total_qty - LAG(total_qty) OVER (ORDER BY product_id) AS diff FROM (SELECT product_id, SUM(quantity) AS total_qty FROM order_items GROUP BY product_id) t;
`

## What This Does
Sales change per product.

## Tables Used
- order_items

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
