---
notion_page_id: 3f5db6aa-17a8-819c-abd7-ef03b1c66ed4
---
# 125. Users who ordered in 2024 (IN subquery)

## Query
`sql
SELECT * FROM users WHERE user_id IN (SELECT DISTINCT user_id FROM orders WHERE order_date >= '2024-01-01' AND order_date < '2025-01-01');
`

## What This Does
Users with 2024 orders.

## Tables Used
- users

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
