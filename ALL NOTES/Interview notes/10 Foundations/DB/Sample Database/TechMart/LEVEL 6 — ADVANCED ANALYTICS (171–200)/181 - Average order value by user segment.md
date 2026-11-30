---
notion_page_id: 3f5db6aa-17a8-816e-8e47-d334cb3d1c2b
---
# 181. Average order value by user segment

## Query
`sql
SELECT CASE WHEN SUM(o.total_amount) > 500 THEN 'High' ELSE 'Low' END AS segment, AVG(o.total_amount) AS avg_order FROM users u JOIN orders o ON u.user_id = o.user_id GROUP BY u.user_id, u.full_name;
`

## What This Does
Segment users and avg order.

## Tables Used
- users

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
