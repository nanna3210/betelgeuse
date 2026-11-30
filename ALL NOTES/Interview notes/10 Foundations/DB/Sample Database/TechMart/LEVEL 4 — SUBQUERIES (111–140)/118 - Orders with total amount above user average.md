---
notion_page_id: 3f5db6aa-17a8-81c0-a2a8-edea8659fce8
---
# 118. Orders with total amount above user average

## Query
`sql
SELECT o.order_id, o.user_id FROM orders o WHERE o.total_amount > (SELECT AVG(o2.total_amount) FROM orders o2 WHERE o2.user_id = o.user_id);
`

## What This Does
Orders above user avg.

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
