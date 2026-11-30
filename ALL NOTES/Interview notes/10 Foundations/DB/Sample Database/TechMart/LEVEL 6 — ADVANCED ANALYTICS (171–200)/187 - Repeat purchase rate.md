---
notion_page_id: 3f5db6aa-17a8-81cc-b93c-f33b91f4c096
---
# 187. Repeat purchase rate

## Query
`sql
SELECT (COUNT(CASE WHEN order_count > 1 THEN 1 END) / COUNT(*)) AS repeat_rate FROM (SELECT user_id, COUNT(*) AS order_count FROM orders GROUP BY user_id) t;
`

## What This Does
Repeat customer rate.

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
