---
notion_page_id: 3f5db6aa-17a8-8118-a945-e8202a4ef461
---
# 54. Revenue per user > 500

## Query
`sql
SELECT user_id, SUM(total_amount) AS revenue FROM orders GROUP BY user_id HAVING SUM(total_amount) > 500;
`

## What This Does
Filters users by revenue.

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
