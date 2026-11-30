---
notion_page_id: 3f5db6aa-17a8-8170-850c-f5e5cc5d574f
---
# 59. Months with revenue > 1000

## Query
`sql
SELECT DATE_FORMAT(order_date, '%Y-%m') AS ym, SUM(total_amount) AS revenue FROM orders GROUP BY ym HAVING SUM(total_amount) > 1000;
`

## What This Does
Filters months by revenue.

## Tables Used
- orders

## Step-by-Step (Logical)
1. Read rows from the source table(s).
2. Apply filters (WHERE) if present.
3. Group rows if GROUP BY exists.
4. Apply HAVING to filter groups.
5. Return selected columns or aggregates.

## Mermaid Flow
`mermaid
flowchart LR
  A[Source Tables] --> B[Filter]
  B --> C[Group/Aggregate]
  C --> D[Result]
`

## Example Output (Illustrative)
| ... |
| --- |
| ... |
