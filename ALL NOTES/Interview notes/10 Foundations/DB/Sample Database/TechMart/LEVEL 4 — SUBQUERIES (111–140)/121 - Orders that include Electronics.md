---
notion_page_id: 3f5db6aa-17a8-816f-af0a-c1d7a9bcab32
---
# 121. Orders that include Electronics

## Query
`sql
SELECT DISTINCT o.order_id FROM orders o WHERE EXISTS (SELECT 1 FROM order_items oi JOIN products p ON oi.product_id = p.product_id WHERE oi.order_id = o.order_id AND p.category = 'Electronics');
`

## What This Does
Orders that include electronics.

## Tables Used
- orders

## Step-by-Step (Logical)
1. Run the subquery to get comparison values.
2. Use subquery results to filter outer query.
3. Return matching rows.

## Mermaid Flow
`mermaid
flowchart LR
  A[Subquery] --> B[Filter Outer Query]
  B --> C[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
