---
notion_page_id: 3f5db6aa-17a8-81dd-ae00-cf1d3de59656
---
# 137. Orders with status count above avg per status

## Query
`sql
SELECT o.order_id FROM orders o WHERE (SELECT COUNT(*) FROM orders o2 WHERE o2.status = o.status) > (SELECT AVG(cnt) FROM (SELECT COUNT(*) AS cnt FROM orders GROUP BY status) t);
`

## What This Does
Orders in frequent statuses.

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
