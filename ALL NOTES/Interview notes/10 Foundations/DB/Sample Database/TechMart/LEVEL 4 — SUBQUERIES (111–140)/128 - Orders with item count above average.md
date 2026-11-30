---
notion_page_id: 3f5db6aa-17a8-8165-8393-f20ebe418125
---
# 128. Orders with item count above average

## Query
`sql
SELECT o.order_id FROM orders o WHERE (SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.order_id) > (SELECT AVG(cnt) FROM (SELECT COUNT(*) AS cnt FROM order_items GROUP BY order_id) t);
`

## What This Does
Orders with above-average items.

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
